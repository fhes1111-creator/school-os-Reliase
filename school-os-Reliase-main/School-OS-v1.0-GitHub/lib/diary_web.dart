import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// The official service is displayed without reading passwords, cookies or page data.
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

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (value) { if (mounted) setState(() => progress = value); },
        onWebResourceError: (error) {
          if (error.isForMainFrame == true && mounted) setState(() => failed = true);
        },
        onPageStarted: (_) { if (mounted) setState(() => failed = false); },
        onNavigationRequest: (request) {
          final uri = Uri.tryParse(request.url);
          if (uri == null) return NavigationDecision.prevent;
          if (uri.scheme != 'https' && uri.scheme != 'http') {
            launchUrl(uri, mode: LaunchMode.externalApplication);
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
      ))
      ..loadRequest(diaryUri);
  }

  Future<void> openInBrowser() async {
    await launchUrl(diaryUri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) => Column(children: [
    Row(children: [
      IconButton(tooltip: 'Назад', icon: const Icon(Icons.arrow_back),
        onPressed: () async { if (await controller.canGoBack()) await controller.goBack(); }),
      IconButton(tooltip: 'Обновить', icon: const Icon(Icons.refresh),
        onPressed: () => controller.reload()),
      const Spacer(),
      TextButton.icon(onPressed: openInBrowser,
        icon: const Icon(Icons.open_in_browser, size: 18),
        label: const Text('В браузере')),
    ]),
    if (progress < 100) LinearProgressIndicator(value: progress / 100),
    Expanded(child: failed
      ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Не удалось открыть Дневник.ру'),
          const SizedBox(height: 12),
          FilledButton(onPressed: openInBrowser,
            child: const Text('Открыть в браузере')),
        ]))
      : WebViewWidget(controller: controller)),
    const Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: Text('Если Госуслуги не разрешают вход здесь — открой в браузере.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 10, color: Colors.white54)),
    ),
  ]);
}
