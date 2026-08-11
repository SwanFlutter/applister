import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'applister_method_channel.dart';
import 'src/tools/app_info.dart';

abstract class ApplisterPlatform extends PlatformInterface {
  /// Constructs a ApplisterPlatform.
  ApplisterPlatform() : super(token: _token);

  static final Object _token = Object();

  static ApplisterPlatform _instance = MethodChannelApplister();

  /// The default instance of [ApplisterPlatform] to use.
  ///
  /// Defaults to [MethodChannelApplister].
  static ApplisterPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [ApplisterPlatform] when
  /// they register themselves.
  static set instance(ApplisterPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }

  /// Get list of all installed applications
  Future<List<AppInfo>> getInstalledApps({bool includeSystemApps = false}) {
    throw UnimplementedError('getInstalledApps() has not been implemented.');
  }
}
