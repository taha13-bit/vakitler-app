import Foundation
import UIKit
import Capacitor
import WidgetKit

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

/// Bridge view controller that registers the app's own (local) plugins.
class MainViewController: CAPBridgeViewController {
    override func capacitorDidLoad() {
        bridge?.registerPluginInstance(WidgetBridgePlugin())
        bridge?.registerPluginInstance(CloudBackupPlugin())
    }
}
