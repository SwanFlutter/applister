# App Lister Plugin

A Flutter plugin that provides detailed information about installed applications on Android and iOS devices.

## Features

- 📱 Get list of all installed applications
- 📊 Detailed app information including:
  - App name and package name/bundle ID
  - Version name and code
  - App icon (as base64 encoded image)
  - App size in bytes
  - Installation and last update dates (Android only)
  - System app detection
  - App enabled/disabled status
  - App category (Android only)
  - SDK version information (Android only)
- 🔍 Filter system apps
- 🎨 Beautiful example app with Material Design 3
- ✅ Comprehensive test coverage

## Platform Support

| Platform | Support | Notes |
|----------|---------|-------|
| Android  | ✅ Full | Complete app information available |
| iOS      | ⚠️ Limited | Due to iOS privacy restrictions, only current app info is available |

## Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  applister: ^0.0.2
```

Then run:

```bash
flutter pub get
```

## Android Setup

Add the following permission to your `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.QUERY_ALL_PACKAGES" />

<!-- For Android 11+ (API 30+) -->
<queries>
  <intent>
    <action android:name="android.intent.action.MAIN" />
  </intent>
</queries>
```

## Usage

### Basic Usage

```dart
import 'package:applister/applister.dart';

final applister = Applister();

// Get all user apps (excluding system apps)
List<AppInfo> apps = await applister.getInstalledApps();

// Get all apps including system apps
List<AppInfo> allApps = await applister.getInstalledApps(includeSystemApps: true);
```

### AppInfo Properties

```dart
class AppInfo {
  final String appName;           // Display name
  final String packageName;       // Package name (Android) or Bundle ID (iOS)
  final String versionName;       // Version string
  final String versionCode;       // Version code
  final String? iconBase64;       // App icon as base64 string
  final int? sizeInBytes;         // App size in bytes
  final int? installTime;         // Installation timestamp
  final int? lastUpdateTime;      // Last update timestamp
  final bool isSystemApp;         // Is system app
  final bool isEnabled;           // Is app enabled
  final String? category;         // App category (Android only)
  final int? minSdkVersion;       // Minimum SDK (Android only)
  final int? targetSdkVersion;    // Target SDK (Android only)

  // Convenience getters
  String get formattedSize;       // Human readable size
  String get formattedInstallDate;
  String get formattedLastUpdateDate;
}
```

### Complete Example

```dart
import 'package:flutter/material.dart';
import 'package:applister/applister.dart';
import 'package:applister/app_info.dart';
import 'dart:convert';

class AppListScreen extends StatefulWidget {
  @override
  _AppListScreenState createState() => _AppListScreenState();
}

class _AppListScreenState extends State<AppListScreen> {
  List<AppInfo> _apps = [];
  bool _isLoading = false;
  final _applister = Applister();

  @override
  void initState() {
    super.initState();
    _loadApps();
  }

  Future<void> _loadApps() async {
    setState(() => _isLoading = true);

    try {
      final apps = await _applister.getInstalledApps();
      setState(() {
        _apps = apps;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      // Handle error
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Installed Apps')),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _apps.length,
              itemBuilder: (context, index) {
                final app = _apps[index];
                return ListTile(
                  leading: app.iconBase64 != null
                      ? Image.memory(
                          base64.decode(app.iconBase64!),
                          width: 48,
                          height: 48,
                        )
                      : Icon(Icons.android),
                  title: Text(app.appName),
                  subtitle: Text('${app.packageName}\nv${app.versionName}'),
                  trailing: app.isSystemApp
                      ? Chip(label: Text('System'))
                      : null,
                  isThreeLine: true,
                );
              },
            ),
    );
  }
}
```

## iOS Limitations

Due to iOS privacy and security restrictions, this plugin has limited functionality on iOS:

- ⚠️ **Cannot list all installed apps**: iOS doesn't allow apps to query other installed applications
- ✅ **Can get current app info**: The plugin can retrieve information about the app it's running in
- 📝 **Informational notice**: The plugin shows a notice about these limitations when running on iOS

This is a platform limitation, not a plugin limitation. Apple restricts access to installed app information for privacy reasons.

## Example App

The plugin includes a comprehensive example app that demonstrates:

- 📱 Listing all installed applications
- 🔍 Filtering system apps
- 📊 Displaying detailed app information
- 🎨 Material Design 3 UI
- 📱 Responsive design

To run the example:

```bash
cd example
flutter run
```

## API Reference

### Applister Class

#### Methods

- `Future<String?> getPlatformVersion()` - Get platform version
- `Future<List<AppInfo>> getInstalledApps({bool includeSystemApps = false})` - Get installed apps

#### Parameters

- `includeSystemApps`: Whether to include system applications (default: false)

### AppInfo Class

Complete model class for application information with all properties and convenience methods.

## Testing

Run tests with:

```bash
flutter test
```

The plugin includes comprehensive unit tests covering:
- ✅ Platform interface implementation
- ✅ Method channel communication
- ✅ AppInfo model serialization
- ✅ Error handling

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for a detailed list of changes.

## Support

If you encounter any issues or have questions, please file an issue on the GitHub repository.

