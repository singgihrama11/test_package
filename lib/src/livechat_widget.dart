import 'package:flutter/material.dart';
import 'livechat_model.dart';
import 'livechat_webview.dart';

/// A full-screen transparent overlay that hosts the live chat WebView.
///
/// The chat FAB and panel UI are rendered by the webpage itself.
/// Place this inside a [Stack] so it floats over your app content:
/// ```dart
/// Stack(
///   children: [
///     YourPage(),
///     LiveChatWidget(config: LivechatModel(id: 'your-id')),
///   ],
/// )
/// ```
class LiveChatWidget extends StatelessWidget {
  final LivechatModel config;

  const LiveChatWidget({super.key, required this.config});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: LiveChatWebView(
        config: config,
        onFullscreenChanged: (_) {},
      ),
    );
  }
}
