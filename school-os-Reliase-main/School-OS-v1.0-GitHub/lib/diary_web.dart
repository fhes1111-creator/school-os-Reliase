import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Shows Dnevnik.ru, but never asks for or reads credentials.
/// Authentication is handed off to the system browser.
class DiaryWebPage extends StatefulWidget {
  const DiaryWebPage({super.key});

  @override
  State<DiaryWebPage> createState() => _DiaryWebPageState();
}

class _DiaryWebPageState extends State<DiaryWebPage> {
  static final Uri diaryUri = Uri.parse('https://dnevnik.ru/');
  late final WebViewController controller;
  int progress = 0;
  bool failed = false;

  bool _isAuthenticationUrl(Uri uri) {
    final host = uri.host.toLowerCase();
    // ESIA / Gosuslugi authentication must not happen inside an embedded WebView.
    return host == 'gosuslugi.ru' || host.endsWith('.gosuslugi.ru') ||
        host == 'esia.gosuslugi.ru' || host == 'esia-portal1.test.gosuslugi.ru';
  }

  Future<void> _openBrowser(Uri uri) async {
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && mounted) _showBrowserError();
    } catch (_) {
      if (mounted) _showBrowserError();
    }
  }

  void _showBrowserError() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Не удалось открыть браузер. Откройте https://dnevnik.ru/ вручную.'),
    ));
  }

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (value) {
          if (mounted) setState(() => progress = value);
        },
        onWebResourceError: (error) {
          if (error.isForMainFrame == true && mounted) {
            setState(() => failed = true);
          }
        },
        onPageStarted: (_) {
          if (mounted) setState(() => failed = false);
        },
        onNavigationRequest: (request) {
          final uri = Uri.tryParse(request.url);
          if (uri == null) return NavigationDecision.prevent;
          if (_isAuthenticationUrl(uri)) {
            // Start the login flow at the official site in the system browser.
            _openBrowser(diaryUri);
            return NavigationDecision.prevent;
          }
          if (uri.scheme != 'https' && uri.scheme != 'http') {
            _openBrowser(uri);
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
      ))
      ..loadRequest(diaryUri);
  }

  @override
  Widget build(BuildContext context) => Column(children: [
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(children: [
        IconButton(
          tooltip: 'Назад',
          icon: const Icon(Icons.arrow_back),
          onPressed: () async {
            if (await controller.canGoBack()) await controller.goBack();
          },
        ),
        IconButton(
          tooltip: 'Обновить',
          icon: const Icon(Icons.refresh),
          onPressed: () => controller.reload(),
        ),
        const Spacer(),
        TextButton.icon(
          onPressed: () => _openBrowser(diaryUri),
          icon: const Icon(Icons.lock_open, size: 18),
          label: const Text('Войти через Госуслуги'),
        ),
      ]),
    ),
    if (progress < 100) LinearProgressIndicator(value: progress / 100),
    Expanded(child: failed
      ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Не удалось открыть Дневник.ру'),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => _openBrowser(diaryUri),
            child: const Text('Открыть в браузере'),
          ),
        ]))
      : WebViewWidget(controller: controller)),
    const Padding(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Text(
        'Вход через Госуслуги открывается в браузере. Вход в браузере не всегда переносится во встроенный дневник.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 11, color: Colors.white70),
      ),
    ),
  ]);
}
