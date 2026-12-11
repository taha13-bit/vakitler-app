import Foundation
import UIKit
import Capacitor
import CloudKit
import WidgetKit
import AVFoundation

/// Shares the upcoming prayer times with the home-screen widget through the App Group.
@objc(WidgetBridgePlugin)
public class WidgetBridgePlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "WidgetBridgePlugin"
    public let jsName = "WidgetBridge"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "setData", returnType: CAPPluginReturnPromise)
    ]

    static let appGroup = "group.com.vakitler.app"

    @objc func setData(_ call: CAPPluginCall) {
        guard let json = call.getString("json") else {
            call.reject("json is required")
            return
        }
        let defaults = UserDefaults(suiteName: WidgetBridgePlugin.appGroup)
        defaults?.set(json, forKey: "widgetData")
        WidgetCenter.shared.reloadAllTimelines()
        call.resolve()
    }
}

/// Mirrors the app's own saved data to the user's iCloud key-value store, so a reinstall
/// (same Apple Account) can bring bookmarks, reading progress, prayer log and settings back.
@objc(CloudBackupPlugin)
public class CloudBackupPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "CloudBackupPlugin"
    public let jsName = "CloudBackup"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "save", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "load", returnType: CAPPluginReturnPromise)
    ]

    static let key = "noorday_backup_v1"

    @objc func save(_ call: CAPPluginCall) {
        guard let json = call.getString("json") else {
            call.reject("json is required")
            return
        }
        let store = NSUbiquitousKeyValueStore.default
        store.set(json, forKey: CloudBackupPlugin.key)
        store.synchronize()
        call.resolve()
    }

    /// Returns the saved backup. On a fresh install iCloud may still be downloading it, so when
    /// nothing is there yet this waits up to `wait` seconds for the first iCloud update.
    @objc func load(_ call: CAPPluginCall) {
        let store = NSUbiquitousKeyValueStore.default
        store.synchronize()
        if let json = store.string(forKey: CloudBackupPlugin.key), !json.isEmpty {
            call.resolve(["json": json])
            return
        }
        let wait = call.getDouble("wait") ?? 0
        if wait <= 0 {
            call.resolve(["json": ""])
            return
        }
        DispatchQueue.main.async {
            var finished = false
            var token: NSObjectProtocol?
            let finish = {
                if finished { return }
                finished = true
                if let t = token { NotificationCenter.default.removeObserver(t) }
                call.resolve(["json": store.string(forKey: CloudBackupPlugin.key) ?? ""])
            }
            token = NotificationCenter.default.addObserver(
                forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
                object: store, queue: .main) { _ in finish() }
            DispatchQueue.main.asyncAfter(deadline: .now() + wait) { finish() }
        }
    }
}

/// A link the app was opened with (noorday://halka/CODE). Kept until the web layer asks for it,
/// so a link that cold-starts the app is not lost before JavaScript is ready.
enum PendingLink {
    static var url: String?
}
extension Notification.Name {
    static let noordayOpenURL = Notification.Name("noordayOpenURL")
}

/// "Halka": reading together. Stored in the app's iCloud public database, so no server is needed.
///  - Halka record "h_CODE": title, kind, total, owner (name), ownerUid
///  - HalkaPart record "p_CODE_N": one per taken part (juz / Yasin / count), created by the person who takes it.
///    Records are found by their names, so no query index is needed. Only the creator of a record can change it.
public class HalkaPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "HalkaPlugin"
    public let jsName = "Halka"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "status", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "create", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "get", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "claim", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "setDone", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "release", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "remove", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "takeLink", returnType: CAPPluginReturnPromise)
    ]
    private lazy var db: CKDatabase = CKContainer(identifier: "iCloud.com.vakitler.app").publicCloudDatabase
    private var linkObserver: NSObjectProtocol?

    override public func load() {
        linkObserver = NotificationCenter.default.addObserver(forName: .noordayOpenURL, object: nil, queue: .main) { [weak self] n in
            guard let url = n.userInfo?["url"] as? String else { return }
            self?.notifyListeners("link", data: ["url": url], retainUntilConsumed: true)
        }
    }

    private func errCode(_ e: Error) -> String {
        guard let ck = e as? CKError else { return "error" }
        switch ck.code {
        case .notAuthenticated: return "noAccount"
        case .networkUnavailable, .networkFailure, .serviceUnavailable, .requestRateLimited, .zoneBusy: return "network"
        case .unknownItem: return "notFound"
        case .serverRecordChanged: return "taken"
        case .permissionFailure: return "permission"
        default: return "error"
        }
    }
    private func fail(_ call: CAPPluginCall, _ e: Error) {
        call.reject(errCode(e), errCode(e), e)
    }

    @objc func takeLink(_ call: CAPPluginCall) {
        let u = PendingLink.url ?? ""
        PendingLink.url = nil
        call.resolve(["url": u])
    }

    @objc func status(_ call: CAPPluginCall) {
        CKContainer(identifier: "iCloud.com.vakitler.app").accountStatus { st, _ in
            call.resolve(["available": st == .available])
        }
    }

    @objc func create(_ call: CAPPluginCall) {
        guard let code = call.getString("code"), let title = call.getString("title"),
              let kind = call.getString("kind"), let total = call.getInt("total") else { call.reject("args"); return }
        let rec = CKRecord(recordType: "Halka", recordID: CKRecord.ID(recordName: "h_" + code))
        rec["title"] = title as CKRecordValue
        rec["kind"] = kind as CKRecordValue
        rec["total"] = NSNumber(value: total)
        rec["owner"] = (call.getString("owner") ?? "") as CKRecordValue
        rec["ownerUid"] = (call.getString("uid") ?? "") as CKRecordValue
        db.save(rec) { _, err in
            if let e = err { self.fail(call, e) } else { call.resolve(["code": code]) }
        }
    }

    @objc func get(_ call: CAPPluginCall) {
        guard let code = call.getString("code") else { call.reject("args"); return }
        db.fetch(withRecordID: CKRecord.ID(recordName: "h_" + code)) { rec, err in
            if let e = err { self.fail(call, e); return }
            guard let h = rec else { call.reject("notFound", "notFound"); return }
            let total = (h["total"] as? NSNumber)?.intValue ?? 0
            let head: [String: Any] = [
                "title": h["title"] as? String ?? "", "kind": h["kind"] as? String ?? "",
                "total": total, "owner": h["owner"] as? String ?? "", "ownerUid": h["ownerUid"] as? String ?? ""
            ]
            if total <= 0 { call.resolve(["halka": head, "parts": []]); return }
            let ids = (1...min(total, 400)).map { CKRecord.ID(recordName: "p_\(code)_\($0)") }
            let op = CKFetchRecordsOperation(recordIDs: ids)
            op.desiredKeys = ["part", "name", "uid", "done"]
            var parts: [[String: Any]] = []
            let lock = NSLock()
            op.perRecordResultBlock = { _, result in
                if case .success(let r) = result {
                    lock.lock()
                    parts.append([
                        "part": (r["part"] as? NSNumber)?.intValue ?? 0,
                        "name": r["name"] as? String ?? "",
                        "uid": r["uid"] as? String ?? "",
                        "done": ((r["done"] as? NSNumber)?.intValue ?? 0) == 1
                    ])
                    lock.unlock()
                }
            }
            op.fetchRecordsResultBlock = { result in
                if case .failure(let e) = result, let ck = e as? CKError, ck.code != .partialFailure {
                    self.fail(call, e); return
                }
                call.resolve(["halka": head, "parts": parts])
            }
            op.qualityOfService = .userInitiated
            self.db.add(op)
        }
    }

    @objc func claim(_ call: CAPPluginCall) {
        guard let code = call.getString("code"), let part = call.getInt("part") else { call.reject("args"); return }
        let rec = CKRecord(recordType: "HalkaPart", recordID: CKRecord.ID(recordName: "p_\(code)_\(part)"))
        rec["halka"] = code as CKRecordValue
        rec["part"] = NSNumber(value: part)
        rec["name"] = (call.getString("name") ?? "") as CKRecordValue
        rec["uid"] = (call.getString("uid") ?? "") as CKRecordValue
        rec["done"] = NSNumber(value: 0)
        // saving a record whose name already exists fails: the part was taken by someone else first
        let op = CKModifyRecordsOperation(recordsToSave: [rec], recordIDsToDelete: nil)
        op.savePolicy = .ifServerRecordUnchanged
        op.modifyRecordsResultBlock = { result in
            switch result {
            case .success: call.resolve()
            case .failure(let e):
                if let ck = e as? CKError, ck.code == .partialFailure,
                   let inner = ck.partialErrorsByItemID?.values.first as? CKError {
                    call.reject(self.errCode(inner), self.errCode(inner), inner)
                } else { self.fail(call, e) }
            }
        }
        op.qualityOfService = .userInitiated
        db.add(op)
    }

    @objc func setDone(_ call: CAPPluginCall) {
        guard let code = call.getString("code"), let part = call.getInt("part") else { call.reject("args"); return }
        let done = call.getBool("done") ?? true
        db.fetch(withRecordID: CKRecord.ID(recordName: "p_\(code)_\(part)")) { rec, err in
            if let e = err { self.fail(call, e); return }
            guard let r = rec else { call.reject("notFound", "notFound"); return }
            r["done"] = NSNumber(value: done ? 1 : 0)
            self.db.save(r) { _, e2 in if let e = e2 { self.fail(call, e) } else { call.resolve() } }
        }
    }

    @objc func release(_ call: CAPPluginCall) {
        guard let code = call.getString("code"), let part = call.getInt("part") else { call.reject("args"); return }
        db.delete(withRecordID: CKRecord.ID(recordName: "p_\(code)_\(part)")) { _, err in
            if let e = err, self.errCode(e) != "notFound" { self.fail(call, e) } else { call.resolve() }
        }
    }

    @objc func remove(_ call: CAPPluginCall) {
        guard let code = call.getString("code") else { call.reject("args"); return }
        db.delete(withRecordID: CKRecord.ID(recordName: "h_" + code)) { _, err in
            if let e = err, self.errCode(e) != "notFound" { self.fail(call, e) } else { call.resolve() }
        }
    }
}

/// Bridge view controller that registers the app's own (local) plugins.
class MainViewController: CAPBridgeViewController {
    override func capacitorDidLoad() {
        bridge?.registerPluginInstance(WidgetBridgePlugin())
        bridge?.registerPluginInstance(CloudBackupPlugin())
        bridge?.registerPluginInstance(HalkaPlugin())
        bridge?.registerPluginInstance(AudioModePlugin())
    }
}


/// While the Qur'an is being recited the app holds the audio session for itself, so iOS keeps it playing
/// with the screen locked and shows it on the lock screen and in Control Centre (with previous / next).
/// When the recitation stops, the session mixes with other apps again, as before.

public class AudioModePlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "AudioModePlugin"
    public let jsName = "AudioMode"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "set", returnType: CAPPluginReturnPromise)
    ]

    @objc func set(_ call: CAPPluginCall) {
        let exclusive = call.getBool("exclusive") ?? false
        DispatchQueue.main.async {
            let session = AVAudioSession.sharedInstance()
            do {
                if exclusive {
                    try session.setCategory(.playback, mode: .spokenAudio, options: [])
                    try session.setActive(true)
                } else {
                    try session.setCategory(.playback, mode: .spokenAudio, options: [.mixWithOthers])
                }
                call.resolve()
            } catch {
                call.reject(error.localizedDescription)
            }
        }
    }
}
