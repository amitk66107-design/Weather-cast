import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:permission_handler/permission_handler.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MausamApp());
}

class MausamApp extends StatelessWidget {
  const MausamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mausam',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: const Color(0xff1d6fe0)),
      home: const WeatherHome(),
    );
  }
}

class WeatherHome extends StatefulWidget {
  const WeatherHome({super.key});

  @override
  State<WeatherHome> createState() => _WeatherHomeState();
}

class _WeatherHomeState extends State<WeatherHome> {
  InAppWebViewController? _controller;
  bool _loading = true;
  String? _error;

  Future<bool> _ensureLocationPermission() async {
    var status = await Permission.locationWhenInUse.status;
    if (!status.isGranted) status = await Permission.locationWhenInUse.request();
    return status.isGranted;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff1d6fe0),
      body: SafeArea(
        child: Stack(
          children: [
            InAppWebView(
              initialFile: 'assets/mausam.html',
              initialSettings: InAppWebViewSettings(
                javaScriptEnabled: true,
                domStorageEnabled: true,
                databaseEnabled: true,
                geolocationEnabled: true,
                supportZoom: false,
                transparentBackground: true,
                allowsBackForwardNavigationGestures: true,
                useShouldOverrideUrlLoading: true,
              ),
              onWebViewCreated: (controller) => _controller = controller,
              onLoadStop: (controller, url) {
                if (mounted) setState(() { _loading = false; _error = null; });
              },
              onReceivedError: (controller, request, error) {
                if (request.isForMainFrame == true && mounted) {
                  setState(() { _loading = false; _error = 'App page load nahi ho paaya.'; });
                }
              },
              onGeolocationPermissionsShowPrompt: (controller, origin) async {
                final allowed = await _ensureLocationPermission();
                return GeolocationPermissionShowPromptResponse(
                  origin: origin,
                  allow: allowed,
                  retain: allowed,
                );
              },
              shouldOverrideUrlLoading: (controller, navigationAction) async {
                final uri = navigationAction.request.url;
                if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) {
                  // Keep weather API requests and the WMO information link available in the WebView.
                  return NavigationActionPolicy.ALLOW;
                }
                return NavigationActionPolicy.ALLOW;
              },
            ),
            if (_loading)
              const Center(child: CircularProgressIndicator(color: Colors.white)),
            if (_error != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_error!, style: const TextStyle(color: Colors.white), textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(onPressed: () { setState(() { _loading = true; _error = null; }); _controller?.reload(); }, child: const Text('Dobara koshish karein')),
                  ]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
