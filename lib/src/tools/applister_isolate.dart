import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'app_info.dart';

/// A class to handle app listing operations using compute to prevent UI freezing
class ApplisterIsolate {
  /// Get installed apps using compute function to prevent UI blocking
  static Future<List<AppInfo>> getInstalledAppsInIsolate({
    bool includeSystemApps = false,
  }) async {
    try {
      // Use compute to run the heavy processing in a separate isolate
      final rawApps = await _getInstalledAppsRaw(includeSystemApps: includeSystemApps);
      
      // Process the data in compute to avoid blocking UI
      return await compute(_processAppsData, rawApps);
    } catch (e) {
      throw Exception('Failed to get installed apps in isolate: $e');
    }
  }

  /// Get raw app data from native platform (must run on main isolate)
  static Future<List<Map<String, dynamic>>> _getInstalledAppsRaw({
    required bool includeSystemApps,
  }) async {
    const methodChannel = MethodChannel('applister');
    
    try {
      final result = await methodChannel.invokeMethod<List<dynamic>>(
        'getInstalledApps',
        {'includeSystemApps': includeSystemApps},
      );

      if (result == null) return [];

      return result
          .cast<Map<dynamic, dynamic>>()
          .map((app) => Map<String, dynamic>.from(app))
          .toList();
    } on PlatformException catch (e) {
      throw Exception('Platform error: ${e.message}');
    }
  }

  /// Process apps data in compute isolate (static top-level function)
  static List<AppInfo> _processAppsData(List<Map<String, dynamic>> rawApps) {
    return rawApps
        .map((app) => AppInfo.fromJson(app))
        .toList();
  }
}