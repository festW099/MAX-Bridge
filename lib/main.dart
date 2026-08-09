import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.edgeToEdge,
  );

  runApp(const MaxApp());
}

class MaxApp extends StatelessWidget {
  const MaxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MAX',
      themeMode: ThemeMode.system,
      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: const MaxWebView(),
    );
  }
}

class MaxWebView extends StatefulWidget {
  const MaxWebView({super.key});

  @override
  State<MaxWebView> createState() => _MaxWebViewState();
}

class _MaxWebViewState extends State<MaxWebView> {
  late final WebViewController controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (url) {
            setState(() {
              _isLoading = false;
            });
            _optimizeWebView(controller);
            _blockPermissions(controller);
          },
          onWebResourceError: (error) {
            setState(() {
              _isLoading = false;
            });
          },
        ),
      )
      ..loadRequest(
        Uri.parse('https://web.max.ru/'),
      );
  }

  Future<void> _blockPermissions(WebViewController webController) async {
    try {
      await webController.runJavaScript('''
        (function() {
          if (navigator.geolocation) {
            navigator.geolocation.getCurrentPosition = function(success, error) {
              if (error) error({ code: 1, message: "Permission denied" });
            };
            navigator.geolocation.watchPosition = function(success, error) {
              if (error) error({ code: 1, message: "Permission denied" });
            };
            navigator.geolocation.clearWatch = function() {};
          }
          
          if (navigator.mediaDevices) {
            navigator.mediaDevices.getUserMedia = function() {
              return Promise.reject(new Error("Permission denied"));
            };
            navigator.mediaDevices.enumerateDevices = function() {
              return Promise.resolve([]);
            };
          }
          
          if (navigator.contacts) {
            navigator.contacts = undefined;
          }
          
          if (window.showOpenFilePicker) {
            window.showOpenFilePicker = function() {
              return Promise.reject(new Error("Permission denied"));
            };
          }
          if (window.showDirectoryPicker) {
            window.showDirectoryPicker = function() {
              return Promise.reject(new Error("Permission denied"));
            };
          }
          
          if (navigator.clipboard) {
            navigator.clipboard.read = function() {
              return Promise.reject(new Error("Permission denied"));
            };
            navigator.clipboard.readText = function() {
              return Promise.reject(new Error("Permission denied"));
            };
          }
          
          if (window.DeviceOrientationEvent) {
            window.DeviceOrientationEvent = undefined;
          }
          if (window.DeviceMotionEvent) {
            window.DeviceMotionEvent = undefined;
          }
          
          if (window.Notification) {
            window.Notification.requestPermission = function() {
              return Promise.resolve('denied');
            };
          }
          
          if (navigator.bluetooth) {
            navigator.bluetooth.requestDevice = function() {
              return Promise.reject(new Error("Permission denied"));
            };
          }
          
          if (navigator.usb) {
            navigator.usb.requestDevice = function() {
              return Promise.reject(new Error("Permission denied"));
            };
          }
          
          if (window.navigator.permissions) {
            window.navigator.permissions.query = function() {
              return Promise.resolve({ state: 'denied' });
            };
          }
          
          console.log('All permissions blocked');
        })();
      ''');
    } catch (e) {
      // Игнорируем
    }
  }

  Future<void> _optimizeWebView(WebViewController webController) async {
    try {
      await webController.runJavaScript('''
        (function() {
          var style = document.createElement('style');
          style.textContent = \`
            *, *::before, *::after {
              animation-duration: 0.001s !important;
              animation-iteration-count: 1 !important;
              transition-duration: 0.001s !important;
              transition-delay: 0s !important;
            }
            * {
              will-change: auto !important;
              -webkit-transform: translateZ(0) !important;
              transform: translateZ(0) !important;
            }
            body {
              scroll-behavior: auto !important;
            }
          \`;
          document.head.appendChild(style);
        })();
      ''');
    } catch (e) {
      // Игнорируем
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(top: topPadding),
            child: SizedBox.expand(
              child: WebViewWidget(
                controller: controller,
              ),
            ),
          ),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.clearCache();
    super.dispose();
  }
}