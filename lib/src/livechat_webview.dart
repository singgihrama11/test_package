import 'package:flutter/material.dart';

import 'livechat_model.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

class LiveChatWebView extends StatefulWidget {
  final LivechatModel config;
  final ValueChanged<bool> onFullscreenChanged;

  const LiveChatWebView({super.key, required this.config, required this.onFullscreenChanged});

  @override
  State<LiveChatWebView> createState() => _LiveChatWebViewState();
}

class _LiveChatWebViewState extends State<LiveChatWebView> {
  late final WebViewController _controller;
  Widget? _customWidget; // Fullscreen view dari web (e.g. video player)

  @override
  void initState() {
    super.initState();

    // Platform-specific creation params (Android vs iOS)
    final params = WebViewPlatform.instance is AndroidWebViewPlatform
        ? AndroidWebViewControllerCreationParams()
        : const PlatformWebViewControllerCreationParams();

    _controller = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) {
            debugPrint('LiveChat: page finished $url');
            _controller.runJavaScript(
              // CSS: hide scrollbars + kill overscroll glow
              "var s=document.createElement('style');"
              "s.textContent='"
                "html,body{overflow:hidden!important;overscroll-behavior:none!important;}"
                "::-webkit-scrollbar{display:none!important;width:0!important;height:0!important;}"
              "';"
              "document.head.appendChild(s);"
              // JS: block touchmove so the page can't be dragged
              "document.addEventListener('touchmove',function(e){e.preventDefault();},{passive:false});",
            );
          },
        ),
      )
      ..setOnConsoleMessage((msg) => debugPrint('LiveChat JS: ${msg.message}'));

    final platform = _controller.platform;
    if (platform is AndroidWebViewController) {
      platform
        ..setMediaPlaybackRequiresUserGesture(false)
        ..setCustomWidgetCallbacks(
          onShowCustomWidget: (customView, _) {
            debugPrint('LiveChat: fullscreen enter');
            setState(() => _customWidget = customView);
            widget.onFullscreenChanged(true);
          },
          onHideCustomWidget: () {
            debugPrint('LiveChat: fullscreen exit');
            setState(() => _customWidget = null);
            widget.onFullscreenChanged(false);
          },
        );

      _controller.getUserAgent().then((ua) {
        if (ua != null && mounted) {
          platform.setUserAgent(ua.replaceAll('; wv', ''));
        }
      });

      AndroidWebViewCookieManager(
        const PlatformWebViewCookieManagerCreationParams(),
      ).setAcceptThirdPartyCookies(platform, true);
    }

    debugPrint('LiveChat: loading ${widget.config.fullUrl}');
    _controller.loadRequest(Uri.parse(widget.config.fullUrl));
  }

  @override
  Widget build(BuildContext context) {
    // Setara FrameLayout yang menampung WebView + fullscreen view.
    // Saat fullscreen aktif, WebView di-Offstage (seperti View.GONE di Android).
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: _customWidget != null,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onVerticalDragUpdate: (_) {},
            onHorizontalDragUpdate: (_) {},
            child: WebViewWidget(controller: _controller),
          ),
        ),
        if (_customWidget != null) Positioned.fill(child: _customWidget!),
      ],
    );
  }
}
