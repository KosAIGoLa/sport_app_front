import 'dart:math';

import 'package:flutter/material.dart';

/// One bullet comment (弹幕) on the live player.
class LiveDanmakuItem {
  LiveDanmakuItem({
    required this.id,
    required this.text,
    this.color = Colors.white,
    this.isHighlight = false,
    this.lane,
  });

  final int id;
  final String text;
  final Color color;
  final bool isHighlight;
  final int? lane;
}

/// Controller for **danmaku playback** on the player surface.
///
/// (Optional ticker API kept for announcements; primary use is [pushDanmaku].)
class LiveMarqueeController extends ChangeNotifier {
  LiveMarqueeController({this.maxDanmaku = 48});

  final int maxDanmaku;

  final List<String> _tickerQueue = [];
  final List<LiveDanmakuItem> _pending = [];
  int _seq = 0;

  bool enabled = true;
  bool danmakuEnabled = true;
  bool tickerEnabled = false; // default off — suite is for 弹幕

  List<String> get tickerMessages => List.unmodifiable(_tickerQueue);
  List<LiveDanmakuItem> get pendingDanmaku => List.unmodifiable(_pending);

  String get currentTicker {
    if (_tickerQueue.isEmpty) return '';
    return _tickerQueue.join('    ·    ');
  }

  void pushTicker(String text) {
    final t = text.trim();
    if (t.isEmpty) return;
    _tickerQueue.add(t);
    if (_tickerQueue.length > 12) {
      _tickerQueue.removeRange(0, _tickerQueue.length - 12);
    }
    notifyListeners();
  }

  void clearTicker() {
    _tickerQueue.clear();
    notifyListeners();
  }

  /// Play a danmaku across the video (弹幕).
  LiveDanmakuItem pushDanmaku(
    String text, {
    Color? color,
    bool highlight = false,
    int? lane,
  }) {
    final item = LiveDanmakuItem(
      id: ++_seq,
      text: text.trim(),
      color: color ?? Colors.white,
      isHighlight: highlight,
      lane: lane,
    );
    if (item.text.isEmpty) return item;
    _pending.add(item);
    while (_pending.length > maxDanmaku) {
      _pending.removeAt(0);
    }
    notifyListeners();
    return item;
  }

  /// Called by the layer when a bullet finishes animating.
  void ackDanmaku(int id) {
    _pending.removeWhere((e) => e.id == id);
    // no notify — layer already owns completion UI
  }

  void clearDanmaku() {
    _pending.clear();
    notifyListeners();
  }

  void setEnabled(bool value) {
    enabled = value;
    notifyListeners();
  }

  void setDanmakuEnabled(bool value) {
    danmakuEnabled = value;
    if (!value) _pending.clear();
    notifyListeners();
  }

  void setTickerEnabled(bool value) {
    tickerEnabled = value;
    notifyListeners();
  }
}

/// Flying danmaku layer — primary overlay of the player suite.
class LiveDanmakuLayer extends StatefulWidget {
  const LiveDanmakuLayer({
    super.key,
    required this.controller,
    this.topInset = 12,
    this.bottomInset = 40,
    this.lanes = 7,
    this.duration = const Duration(milliseconds: 8000),
  });

  final LiveMarqueeController controller;
  final double topInset;
  final double bottomInset;
  final int lanes;
  final Duration duration;

  @override
  State<LiveDanmakuLayer> createState() => _LiveDanmakuLayerState();
}

class _LiveDanmakuLayerState extends State<LiveDanmakuLayer> {
  final _random = Random();
  final Map<int, _ActiveDanmaku> _active = {};

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onCtrl);
    _ingest();
  }

  @override
  void didUpdateWidget(covariant LiveDanmakuLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onCtrl);
      widget.controller.addListener(_onCtrl);
      _active.clear();
      _ingest();
    }
  }

  void _onCtrl() {
    if (!widget.controller.enabled || !widget.controller.danmakuEnabled) {
      if (_active.isNotEmpty) {
        _active.clear();
        if (mounted) setState(() {});
      }
      return;
    }
    _ingest();
  }

  void _ingest() {
    for (final item in widget.controller.pendingDanmaku) {
      if (_active.containsKey(item.id)) continue;
      final lane = item.lane ?? _random.nextInt(widget.lanes);
      _active[item.id] = _ActiveDanmaku(item: item, lane: lane);
    }
    if (mounted) setState(() {});
  }

  void _onDanmakuComplete(int id) {
    if (!mounted) return;
    _active.remove(id);
    widget.controller.ackDanmaku(id);
    setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onCtrl);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.controller.enabled || !widget.controller.danmakuEnabled) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight;
        final usable = (h - widget.topInset - widget.bottomInset).clamp(
          48.0,
          h,
        );
        final laneH = usable / widget.lanes;

        return IgnorePointer(
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              for (final f in _active.values)
                Positioned(
                  top: widget.topInset + f.lane * laneH,
                  left: 0,
                  right: 0,
                  height: laneH,
                  child: _DanmakuFly(
                    key: ValueKey('dm_${f.item.id}'),
                    text: f.item.text,
                    color: f.item.color,
                    highlight: f.item.isHighlight,
                    duration: widget.duration,
                    onComplete: () => _onDanmakuComplete(f.item.id),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ActiveDanmaku {
  _ActiveDanmaku({required this.item, required this.lane});
  final LiveDanmakuItem item;
  final int lane;
}

class _DanmakuFly extends StatefulWidget {
  const _DanmakuFly({
    super.key,
    required this.text,
    required this.color,
    required this.highlight,
    required this.duration,
    this.onComplete,
  });

  final String text;
  final Color color;
  final bool highlight;
  final Duration duration;
  final VoidCallback? onComplete;

  @override
  State<_DanmakuFly> createState() => _DanmakuFlyState();
}

class _DanmakuFlyState extends State<_DanmakuFly>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  double _textWidth = 280;

  @override
  void initState() {
    super.initState();
    _measureText();
    _ctrl = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener(_onStatus)
      ..forward();
  }

  void _measureText() {
    final painter = TextPainter(
      text: TextSpan(
        text: widget.text,
        style: TextStyle(
          color: widget.color,
          fontSize: widget.highlight ? 15 : 14,
          fontWeight: widget.highlight ? FontWeight.w800 : FontWeight.w700,
          height: 1.1,
          shadows: const [
            Shadow(blurRadius: 6, color: Colors.black87),
            Shadow(offset: Offset(1, 1), blurRadius: 2, color: Colors.black54),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    painter.layout();
    _textWidth = painter.size.width;
    if (_textWidth < 40) _textWidth = 40;
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      widget.onComplete?.call();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    // Right -> left full pass; travel far enough for the whole text to exit.
    final travel = w + _textWidth;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final dx = w - _ctrl.value * travel;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: widget.highlight
              ? const EdgeInsets.symmetric(horizontal: 8, vertical: 2)
              : const EdgeInsets.symmetric(horizontal: 2),
          decoration: widget.highlight
              ? BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: widget.color.withValues(alpha: 0.55),
                  ),
                )
              : null,
          child: Text(
            widget.text,
            maxLines: 1,
            style: TextStyle(
              color: widget.color,
              fontSize: widget.highlight ? 15 : 14,
              fontWeight: widget.highlight ? FontWeight.w800 : FontWeight.w700,
              height: 1.1,
              shadows: const [
                Shadow(blurRadius: 6, color: Colors.black87),
                Shadow(
                  offset: Offset(1, 1),
                  blurRadius: 2,
                  color: Colors.black54,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Optional horizontal announcement bar (not default for live suite).
class LiveMarqueeTicker extends StatefulWidget {
  const LiveMarqueeTicker({
    super.key,
    required this.text,
    this.height = 28,
    this.speed = 48,
    this.backgroundColor,
    this.textStyle,
    this.icon,
    this.padding = const EdgeInsets.symmetric(horizontal: 8),
  });

  final String text;
  final double height;
  final double speed;
  final Color? backgroundColor;
  final TextStyle? textStyle;
  final Widget? icon;
  final EdgeInsets padding;

  @override
  State<LiveMarqueeTicker> createState() => _LiveMarqueeTickerState();
}

class _LiveMarqueeTickerState extends State<LiveMarqueeTicker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  double _textWidth = 200;
  double _viewWidth = 300;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureAndRun());
  }

  @override
  void didUpdateWidget(covariant LiveMarqueeTicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _measureAndRun());
    }
  }

  void _measureAndRun() {
    if (!mounted || widget.text.isEmpty) return;
    final box = context.findRenderObject() as RenderBox?;
    _viewWidth = box?.size.width ?? MediaQuery.sizeOf(context).width;
    final painter = TextPainter(
      text: TextSpan(
        text: widget.text,
        style:
            widget.textStyle ??
            const TextStyle(color: Color(0xFFFFD54F), fontSize: 12),
      ),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();
    _textWidth = painter.width;
    final distance = _viewWidth + _textWidth + 40;
    final seconds = (distance / widget.speed).clamp(5.0, 36.0);
    _ctrl
      ..duration = Duration(milliseconds: (seconds * 1000).round())
      ..repeat();
    setState(() {});
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.text.isEmpty) return SizedBox(height: widget.height);
    final style =
        widget.textStyle ??
        const TextStyle(
          color: Color(0xFFFFD54F),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        );
    return Container(
      height: widget.height,
      color: widget.backgroundColor ?? const Color(0xFF1A1A1A),
      padding: widget.padding,
      child: Row(
        children: [
          if (widget.icon != null) ...[widget.icon!, const SizedBox(width: 6)],
          Expanded(
            child: ClipRect(
              child: AnimatedBuilder(
                animation: _ctrl,
                builder: (context, child) {
                  final dx =
                      _viewWidth - _ctrl.value * (_viewWidth + _textWidth + 24);
                  return Transform.translate(
                    offset: Offset(dx, 0),
                    child: child,
                  );
                },
                child: Text(
                  widget.text,
                  maxLines: 1,
                  softWrap: false,
                  style: style,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Player overlay: **danmaku first**; optional ticker if enabled.
class LiveMarqueeOverlay extends StatelessWidget {
  const LiveMarqueeOverlay({
    super.key,
    required this.controller,
    this.showTicker = false,
    this.topInset = 8,
  });

  final LiveMarqueeController controller;
  final bool showTicker;
  final double topInset;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (!controller.enabled) return const SizedBox.shrink();
        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: LiveDanmakuLayer(
                controller: controller,
                topInset:
                    topInset +
                    (showTicker && controller.tickerEnabled ? 28 : 8),
                bottomInset: 36,
              ),
            ),
            if (showTicker &&
                controller.tickerEnabled &&
                controller.currentTicker.isNotEmpty)
              Positioned(
                left: 0,
                right: 0,
                top: topInset,
                child: LiveMarqueeTicker(
                  text: controller.currentTicker,
                  height: 26,
                  backgroundColor: Colors.black.withValues(alpha: 0.4),
                ),
              ),
          ],
        );
      },
    );
  }
}
