import 'dart:async';
import 'dart:convert';

import 'package:applister/applister.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App Lister Demo',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const AppListScreen(),
    );
  }
}

class AppListScreen extends StatefulWidget {
  const AppListScreen({super.key});

  @override
  State<AppListScreen> createState() => _AppListScreenState();
}

class _AppListScreenState extends State<AppListScreen>
    with TickerProviderStateMixin {
  List<AppInfo> _installedApps = [];
  bool _isLoading = false;
  final bool _includeSystemApps = false;
  String _platformVersion = 'Unknown';
  final _applisterPlugin = Applister();
  late AnimationController _animationController;
  Timer? _uiTestTimer;
  int _counterValue = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
    _initPlatformState();
    _loadInstalledApps();
    _startUITest();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _uiTestTimer?.cancel();
    super.dispose();
  }

  void _startUITest() {
    // Start a timer to test UI responsiveness during app loading
    _uiTestTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (mounted) {
        setState(() {
          _counterValue++;
        });
      }
    });
  }

  Future<void> _initPlatformState() async {
    String platformVersion;
    try {
      platformVersion =
          await _applisterPlugin.getPlatformVersion() ??
          'Unknown platform version';
    } on PlatformException {
      platformVersion = 'Failed to get platform version.';
    }

    if (!mounted) return;

    setState(() {
      _platformVersion = platformVersion;
    });
  }

  Future<void> _loadInstalledApps() async {
    setState(() {
      _isLoading = true;
      _counterValue = 0; // Reset counter
    });

    final stopwatch = Stopwatch()..start();

    try {
      final apps = await _applisterPlugin.getInstalledApps(
        includeSystemApps: _includeSystemApps,
      );

      stopwatch.stop();

      if (!mounted) return;

      setState(() {
        _installedApps = apps;
        _isLoading = false;
      });

      // Stop the UI test timer
      _uiTestTimer?.cancel();

      // Show success message with timing
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Loaded ${apps.length} apps in ${stopwatch.elapsedMilliseconds}ms\n'
            'UI remained responsive (counter reached $_counterValue)',
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      stopwatch.stop();
      _uiTestTimer?.cancel();

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading apps: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Installed Apps'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadInstalledApps,
          ),
        ],
      ),
      body: Column(
        children: [
          // Platform info and isolate status card
          Card(
            margin: const EdgeInsets.all(8.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info_outline),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Platform: $_platformVersion',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.speed, color: Colors.green, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Using Isolate for non-blocking UI',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.green,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  if (_isLoading) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        RotationTransition(
                          turns: _animationController,
                          child: const Icon(
                            Icons.refresh,
                            size: 16,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'UI Counter: $_counterValue (UI is responsive!)',
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(color: Colors.blue),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Apps count
          if (!_isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  Text(
                    'Found ${_installedApps.length} apps',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const Spacer(),
                  Text(
                    _includeSystemApps
                        ? 'Including system apps'
                        : 'User apps only',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),

          const SizedBox(height: 8),

          // Apps list
          Expanded(
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Loading installed apps...'),
                      ],
                    ),
                  )
                : _installedApps.isEmpty
                ? const Center(child: Text('No apps found'))
                : ListView.builder(
                    itemCount: _installedApps.length,
                    itemBuilder: (context, index) {
                      final app = _installedApps[index];
                      return AppListTile(app: app);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class AppListTile extends StatelessWidget {
  final AppInfo app;

  const AppListTile({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: ListTile(
        leading: _buildAppIcon(),
        title: Text(
          app.appName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(app.packageName),
            const SizedBox(height: 4),
            Row(
              children: [
                Text('v${app.versionName}'),
                const SizedBox(width: 8),
                if (app.sizeInBytes != null) Text('• ${app.formattedSize}'),
                const Spacer(),
                if (app.isSystemApp)
                  const Chip(
                    label: Text('System', style: TextStyle(fontSize: 10)),
                    backgroundColor: Colors.orange,
                    labelPadding: EdgeInsets.symmetric(horizontal: 4),
                  ),
              ],
            ),
          ],
        ),
        onTap: () => _showAppDetails(context),
        isThreeLine: true,
      ),
    );
  }

  Widget _buildAppIcon() {
    if (app.iconBase64 != null && app.iconBase64!.isNotEmpty) {
      try {
        final bytes = base64.decode(app.iconBase64!);
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.memory(
            bytes,
            width: 48,
            height: 48,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _defaultIcon(),
          ),
        );
      } catch (e) {
        return _defaultIcon();
      }
    }
    return _defaultIcon();
  }

  Widget _defaultIcon() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.android, color: Colors.grey),
    );
  }

  void _showAppDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(app.appName),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Package Name', app.packageName),
              _buildDetailRow(
                'Version',
                '${app.versionName} (${app.versionCode})',
              ),
              if (app.sizeInBytes != null)
                _buildDetailRow('Size', app.formattedSize),
              if (app.installTime != null)
                _buildDetailRow('Install Date', app.formattedInstallDate),
              if (app.lastUpdateTime != null)
                _buildDetailRow('Last Update', app.formattedLastUpdateDate),
              _buildDetailRow('System App', app.isSystemApp ? 'Yes' : 'No'),
              _buildDetailRow('Enabled', app.isEnabled ? 'Yes' : 'No'),
              if (app.category != null)
                _buildDetailRow('Category', app.category!),
              if (app.targetSdkVersion != null)
                _buildDetailRow('Target SDK', app.targetSdkVersion.toString()),
              if (app.minSdkVersion != null)
                _buildDetailRow('Min SDK', app.minSdkVersion.toString()),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
