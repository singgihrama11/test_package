/// Configuration model for [LiveChatWidget].
class LivechatModel {
  /// The unique live chat identifier appended to the widget URL.
  final String id;

  /// Creates a [LivechatModel] with the given [id].
  const LivechatModel({required this.id});

  String get fullUrl => 'https://kouventa-widget.helios.id/?id=$id';
}
