import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'src/tools/app_info.dart';
import 'applister_platform_interface.dart';
import 'src/tools/applister_isolate.dart';

/// An implementation of [ApplisterPlatform] that uses method channels.
class MethodChannelApplister extends ApplisterPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('applister');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>(
      'getPlatformVersion',
    );
    return version;
  }

  @override
  Future<List<AppInfo>> getInstalledApps({
    bool includeSystemApps = false,
  }) async {
    try {
      // Use isolate to prevent UI freezing when loading many apps
      return await ApplisterIsolate.getInstalledAppsInIsolate(
        includeSystemApps: includeSystemApps,
      );
    } catch (e) {
      // Fallback to main thread if isolate fails
      try {
        final result = await methodChannel.invokeMethod<List<dynamic>>(
          'getInstalledApps',
          {'includeSystemApps': includeSystemApps},
        );

        if (result == null) return [];

        return result
            .cast<Map<dynamic, dynamic>>()
            .map((app) => AppInfo.fromJson(Map<String, dynamic>.from(app)))
            .toList();
      } on PlatformException catch (e) {
        throw Exception('Failed to get installed apps: ${e.message}');
      }
    }
  }
}
