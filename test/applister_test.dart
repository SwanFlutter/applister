import 'package:applister/applister.dart';
import 'package:applister/applister_method_channel.dart';
import 'package:applister/applister_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockApplisterPlatform
    with MockPlatformInterfaceMixin
    implements ApplisterPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');

  @override
  Future<List<AppInfo>> getInstalledApps({bool includeSystemApps = false}) {
    return Future.value([
      const AppInfo(
        appName: 'Test App',
        packageName: 'com.test.app',
        versionName: '1.0.0',
        versionCode: '1',
        isSystemApp: false,
        isEnabled: true,
      ),
    ]);
  }
}

void main() {
  final ApplisterPlatform initialPlatform = ApplisterPlatform.instance;

  test('$MethodChannelApplister is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelApplister>());
  });

  test('getPlatformVersion', () async {
    Applister applisterPlugin = Applister();
    MockApplisterPlatform fakePlatform = MockApplisterPlatform();
    ApplisterPlatform.instance = fakePlatform;

    expect(await applisterPlugin.getPlatformVersion(), '42');
  });

  test('getInstalledApps', () async {
    Applister applisterPlugin = Applister();
    MockApplisterPlatform fakePlatform = MockApplisterPlatform();
    ApplisterPlatform.instance = fakePlatform;

    final apps = await applisterPlugin.getInstalledApps();
    expect(apps.length, 1);
    expect(apps.first.appName, 'Test App');
    expect(apps.first.packageName, 'com.test.app');
    expect(apps.first.versionName, '1.0.0');
    expect(apps.first.isSystemApp, false);
  });

  test('getInstalledApps with system apps', () async {
    Applister applisterPlugin = Applister();
    MockApplisterPlatform fakePlatform = MockApplisterPlatform();
    ApplisterPlatform.instance = fakePlatform;

    final apps = await applisterPlugin.getInstalledApps(
      includeSystemApps: true,
    );
    expect(apps.length, 1);
    expect(apps.first.appName, 'Test App');
  });
}
