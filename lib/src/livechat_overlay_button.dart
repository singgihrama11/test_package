import 'package:flutter/material.dart';
import 'livechat_model.dart';
import 'livechat_webview.dart';

const double _kButtonSize = 60.0;
const double _kHideThreshold = 40.0;
const Color _kButtonColor = Color(0xFF363434);
const Duration _kFadeDuration = Duration(milliseconds: 150);
const Duration _kAnimDuration = Duration(milliseconds: 120);

/// A floating, draggable live-chat trigger rendered via [Overlay].
///
/// Drop this anywhere in your widget tree — it floats above all content.
/// Drag toward any horizontal edge to hide it; a slim restore tab appears
/// on the same side. Tap the button to open the chat panel.
///
/// ```dart
/// Stack(
///   children: [
///     YourPage(),
///     LiveChatOverlayButton(config: LivechatModel(id: 'your-id')),
///   ],
/// )
/// ```
class LiveChatOverlayButton extends StatefulWidget {
  final LivechatModel config;

  const LiveChatOverlayButton({super.key, required this.config});

  @override
  State<LiveChatOverlayButton> createState() => _LiveChatOverlayButtonState();
}

class _LiveChatOverlayButtonState extends State<LiveChatOverlayButton>
    with WidgetsBindingObserver {
  OverlayEntry? _entry;
  bool _inserted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Schedule after first frame so Overlay is guaranteed to be mounted.
    WidgetsBinding.instance.addPostFrameCallback((_) => _insertEntry());
  }

  void _insertEntry() {
    if (!mounted || _inserted) return;
    _entry ??= OverlayEntry(
      maintainState: true,
      builder: (_) => _DraggableChatButton(config: widget.config),
    );
    Overlay.of(context).insert(_entry!);
    _inserted = true;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        // Re-insert if entry was lost (e.g. engine reattach after background).
        if (_inserted) {
          _entry?.markNeedsBuild();
        } else {
          _insertEntry();
        }
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _entry?.remove();
    _entry = null;
    _inserted = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

// ─────────────────────────────────────────────────────────────────────────────

class _DraggableChatButton extends StatefulWidget {
  final LivechatModel config;
  const _DraggableChatButton({required this.config});

  @override
  State<_DraggableChatButton> createState() => _DraggableChatButtonState();
}

class _DraggableChatButtonState extends State<_DraggableChatButton> {
  Offset _pos = const Offset(-_kButtonSize * 4, 0); // off-screen until ready
  bool _isHidden = false;
  bool _isDragging = false;
  bool _isChatOpen = false;
  bool _hiddenOnRight = true;
  double _hideCenterY = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initPosition());
  }

  // Retries each frame until MediaQuery reports a valid screen size.
  void _initPosition() {
    if (!mounted) return;
    final s = MediaQuery.of(context).size;
    if (s.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _initPosition());
      return;
    }
    setState(() => _pos = Offset(s.width - _kButtonSize - 16, s.height / 2));
  }

  // ── computed helpers ───────────────────────────────────────────────────────

  Size get _screen => MediaQuery.of(context).size;

  Offset get _center => _pos + const Offset(_kButtonSize / 2, _kButtonSize / 2);

  bool get _nearEdge {
    final c = _center;
    return c.dx < _kHideThreshold || c.dx > _screen.width - _kHideThreshold;
  }

  // ── actions ───────────────────────────────────────────────────────────────

  void _clamp() {
    final s = _screen;
    _pos = Offset(
      _pos.dx.clamp(0.0, s.width - _kButtonSize),
      _pos.dy.clamp(0.0, s.height - _kButtonSize),
    );
  }

  void _openChat() {
    setState(() => _isChatOpen = true);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ChatPanel(config: widget.config),
    ).whenComplete(() {
      if (mounted) setState(() => _isChatOpen = false);
    });
  }

  // ── build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (_isChatOpen) return const SizedBox.shrink();

    if (_isHidden) {
      return _RestoreTab(
        onRight: _hiddenOnRight,
        centerY: _hideCenterY,
        onRestore: () => setState(() => _isHidden = false),
      );
    }

    return Positioned(
      left: _pos.dx,
      top: _pos.dy,
      child: GestureDetector(
        onTap: _openChat,
        onPanStart: (_) => setState(() => _isDragging = true),
        onPanUpdate: (d) => setState(() {
          _pos += d.delta;
          _clamp();
        }),
        onPanEnd: (_) => setState(() {
          if (_nearEdge) {
            _hiddenOnRight = _center.dx >= _screen.width / 2;
            _hideCenterY = _center.dy;
            _isHidden = true;
          }
          _isDragging = false;
        }),
        child: AnimatedOpacity(
          duration: _kFadeDuration,
          opacity: (_isDragging && _nearEdge) ? 0.35 : 1.0,
          child: AnimatedContainer(
            duration: _kAnimDuration,
            width: _kButtonSize,
            height: _kButtonSize,
            decoration: BoxDecoration(
              color: _kButtonColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: _isDragging ? 0.4 : 0.22),
                  blurRadius: _isDragging ? 20 : 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipOval(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Image.asset(
                  'assets/images/logo.png',
                  package: 'singgih_counter_widget',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _RestoreTab extends StatelessWidget {
  final bool onRight;
  final double centerY;
  final VoidCallback onRestore;

  const _RestoreTab({
    required this.onRight,
    required this.centerY,
    required this.onRestore,
  });

  @override
  Widget build(BuildContext context) {
    final s = MediaQuery.of(context).size;
    final tabWidth = s.width * 0.075;
    final tabHeight = s.height * 0.075;
    final radius = Radius.circular(tabWidth * 0.4);

    return Positioned(
      right: onRight ? 0 : null,
      left: onRight ? null : 0,
      top: centerY - tabHeight / 2,
      child: GestureDetector(
        onTap: onRestore,
        // Swipe toward center to restore: left swipe on right tab, right swipe on left tab.
        onHorizontalDragEnd: (d) {
          final v = d.primaryVelocity ?? 0;
          if (onRight && v < -200) onRestore();
          if (!onRight && v > 200) onRestore();
        },
        child: Container(
          width: tabWidth,
          height: tabHeight,
          decoration: BoxDecoration(
            color: _kButtonColor,
            borderRadius: BorderRadius.horizontal(
              left: onRight ? radius : Radius.zero,
              right: onRight ? Radius.zero : radius,
            ),
          ),
          child: Center(
            child: Icon(
              onRight ? Icons.arrow_left : Icons.arrow_right,
              color: Colors.white,
              size: tabWidth * 0.9,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _ChatPanel extends StatelessWidget {
  final LivechatModel config;
  const _ChatPanel({required this.config});

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: 0.9,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: LiveChatWebView(
          config: config,
          onFullscreenChanged: (_) {},
        ),
      ),
    );
  }
}
