/// Model class for storing application information
class AppInfo {
  /// Application display name
  final String appName;
  
  /// Package name (Android) or Bundle ID (iOS)
  final String packageName;
  
  /// Application version name
  final String versionName;
  
  /// Application version code
  final String versionCode;
  
  /// Application icon as base64 encoded string
  final String? iconBase64;
  
  /// Application size in bytes
  final int? sizeInBytes;
  
  /// Installation date timestamp
  final int? installTime;
  
  /// Last update time timestamp
  final int? lastUpdateTime;
  
  /// Whether the app is a system app
  final bool isSystemApp;
  
  /// Whether the app is enabled
  final bool isEnabled;
  
  /// Application category (Android only)
  final String? category;
  
  /// Minimum SDK version (Android only)
  final int? minSdkVersion;
  
  /// Target SDK version (Android only)
  final int? targetSdkVersion;

  const AppInfo({
    required this.appName,
    required this.packageName,
    required this.versionName,
    required this.versionCode,
    this.iconBase64,
    this.sizeInBytes,
    this.installTime,
    this.lastUpdateTime,
    required this.isSystemApp,
    required this.isEnabled,
    this.category,
    this.minSdkVersion,
    this.targetSdkVersion,
  });

  /// Create AppInfo from JSON map
  factory AppInfo.fromJson(Map<String, dynamic> json) {
    return AppInfo(
      appName: json['appName'] as String,
      packageName: json['packageName'] as String,
      versionName: json['versionName'] as String,
      versionCode: json['versionCode'] as String,
      iconBase64: json['iconBase64'] as String?,
      sizeInBytes: json['sizeInBytes'] as int?,
      installTime: json['installTime'] as int?,
      lastUpdateTime: json['lastUpdateTime'] as int?,
      isSystemApp: json['isSystemApp'] as bool,
      isEnabled: json['isEnabled'] as bool,
      category: json['category'] as String?,
      minSdkVersion: json['minSdkVersion'] as int?,
      targetSdkVersion: json['targetSdkVersion'] as int?,
    );
  }

  /// Convert AppInfo to JSON map
  Map<String, dynamic> toJson() {
    return {
      'appName': appName,
      'packageName': packageName,
      'versionName': versionName,
      'versionCode': versionCode,
      'iconBase64': iconBase64,
      'sizeInBytes': sizeInBytes,
      'installTime': installTime,
      'lastUpdateTime': lastUpdateTime,
      'isSystemApp': isSystemApp,
      'isEnabled': isEnabled,
      'category': category,
      'minSdkVersion': minSdkVersion,
      'targetSdkVersion': targetSdkVersion,
    };
  }

  /// Get formatted size string
  String get formattedSize {
    if (sizeInBytes == null) return 'Unknown';
    
    final bytes = sizeInBytes!;
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  /// Get formatted install date
  String get formattedInstallDate {
    if (installTime == null) return 'Unknown';
    final date = DateTime.fromMillisecondsSinceEpoch(installTime!);
    return '${date.day}/${date.month}/${date.year}';
  }

  /// Get formatted last update date
  String get formattedLastUpdateDate {
    if (lastUpdateTime == null) return 'Unknown';
    final date = DateTime.fromMillisecondsSinceEpoch(lastUpdateTime!);
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  String toString() {
    return 'AppInfo(appName: $appName, packageName: $packageName, versionName: $versionName)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppInfo && other.packageName == packageName;
  }

  @override
  int get hashCode => packageName.hashCode;
}
