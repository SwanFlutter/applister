import Flutter
import UIKit

public class ApplisterPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "applister", binaryMessenger: registrar.messenger())
    let instance = ApplisterPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getPlatformVersion":
      result("iOS " + UIDevice.current.systemVersion)
    case "getInstalledApps":
      do {
        let args = call.arguments as? [String: Any]
        let includeSystemApps = args?["includeSystemApps"] as? Bool ?? false
        let apps = try getInstalledApplications(includeSystemApps: includeSystemApps)
        result(apps)
      } catch {
        result(FlutterError(code: "ERROR", message: "Failed to get installed apps: \(error.localizedDescription)", details: nil))
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func getInstalledApplications(includeSystemApps: Bool) throws -> [[String: Any?]] {
    var appsList: [[String: Any?]] = []

    // Note: iOS doesn't allow listing all installed apps due to privacy restrictions
    // We can only get information about the current app
    // This is a limitation of iOS security model

    // Get current app information
    if let bundle = Bundle.main {
      var appInfo: [String: Any?] = [:]

      // Basic information
      appInfo["appName"] = bundle.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ??
                          bundle.object(forInfoDictionaryKey: "CFBundleName") as? String ??
                          "Unknown"

      appInfo["packageName"] = bundle.bundleIdentifier ?? "Unknown"

      appInfo["versionName"] = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "Unknown"

      appInfo["versionCode"] = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "Unknown"

      // App icon
      if let iconFiles = bundle.object(forInfoDictionaryKey: "CFBundleIconFiles") as? [String],
         let iconName = iconFiles.first,
         let iconImage = UIImage(named: iconName) {
        appInfo["iconBase64"] = imageToBase64(image: iconImage)
      } else if let iconName = bundle.object(forInfoDictionaryKey: "CFBundleIconFile") as? String,
                let iconImage = UIImage(named: iconName) {
        appInfo["iconBase64"] = imageToBase64(image: iconImage)
      } else {
        appInfo["iconBase64"] = nil
      }

      // App size (approximate)
      if let bundlePath = bundle.bundlePath {
        appInfo["sizeInBytes"] = try? getDirectorySize(path: bundlePath)
      } else {
        appInfo["sizeInBytes"] = nil
      }

      // Installation and update times (not available on iOS)
      appInfo["installTime"] = nil
      appInfo["lastUpdateTime"] = nil

      // System app flag (current app is never a system app)
      appInfo["isSystemApp"] = false

      // Enabled flag (current app is always enabled)
      appInfo["isEnabled"] = true

      // Category (not easily available on iOS)
      appInfo["category"] = nil

      // SDK versions (not available on iOS)
      appInfo["minSdkVersion"] = nil
      appInfo["targetSdkVersion"] = nil

      appsList.append(appInfo)
    }

    // Add a note about iOS limitations
    var limitationInfo: [String: Any?] = [:]
    limitationInfo["appName"] = "⚠️ iOS Limitation Notice"
    limitationInfo["packageName"] = "com.ios.limitation.notice"
    limitationInfo["versionName"] = "1.0"
    limitationInfo["versionCode"] = "1"
    limitationInfo["iconBase64"] = nil
    limitationInfo["sizeInBytes"] = nil
    limitationInfo["installTime"] = nil
    limitationInfo["lastUpdateTime"] = nil
    limitationInfo["isSystemApp"] = true
    limitationInfo["isEnabled"] = true
    limitationInfo["category"] = "System"
    limitationInfo["minSdkVersion"] = nil
    limitationInfo["targetSdkVersion"] = nil

    if !includeSystemApps {
      // Only show the limitation notice when system apps are excluded
      appsList.append(limitationInfo)
    }

    return appsList
  }

  private func imageToBase64(image: UIImage) -> String? {
    guard let imageData = image.jpegData(compressionQuality: 0.8) else { return nil }
    return imageData.base64EncodedString()
  }

  private func getDirectorySize(path: String) throws -> Int64 {
    let fileManager = FileManager.default
    var totalSize: Int64 = 0

    let enumerator = fileManager.enumerator(atPath: path)
    while let fileName = enumerator?.nextObject() as? String {
      let filePath = path + "/" + fileName
      do {
        let attributes = try fileManager.attributesOfItem(atPath: filePath)
        if let fileSize = attributes[.size] as? Int64 {
          totalSize += fileSize
        }
      } catch {
        // Skip files that can't be accessed
        continue
      }
    }

    return totalSize
  }
}
