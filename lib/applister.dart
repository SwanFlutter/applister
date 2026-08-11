import 'applister_platform_interface.dart';
import 'src/tools/app_info.dart';

export 'src/tools/app_info.dart';

class Applister {
  Future<String?> getPlatformVersion() {
    return ApplisterPlatform.instance.getPlatformVersion();
  }

  /// Get list of all installed applications
  ///
  /// [includeSystemApps] - Whether to include system applications in the result
  /// Returns a list of [AppInfo] objects containing detailed information about each app
  Future<List<AppInfo>> getInstalledApps({bool includeSystemApps = false}) {
    return ApplisterPlatform.instance.getInstalledApps(
      includeSystemApps: includeSystemApps,
    );
  }
}
