import 'dart:async';

import 'package:flutter/material.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../theme/app_theme.dart';
import 'live_marquee.dart';
import 'live_player_engine.dart';
import 'live_source.dart';

/// Live video surface: FLV + encrypted m3u8 + **danmaku (弹幕) playback**.
class LivePlayerView extends StatefulWidget {
  const LivePlayerView({
    super.key,
    required this.source,
    this.autoPlay = true,
    this.showControls = true,
    this.fit = BoxFit.contain,
    this.overlay,
    this.marquee,
    this.enableDanmaku = true,
    this.showTicker = false,
    this.initialTickerMessages = const [],
    this.onError,
    this.onPlayingChanged,
  });

  final LiveSource source;
  final bool autoPlay;
  final bool showControls;
  final BoxFit fit;
  final Widget? overlay;

  /// Shared controller; if null and [enableDanmaku], one is created.
  final LiveMarqueeController? marquee;

  /// Enable built-in **弹幕** layer on the video.
  final bool enableDanmaku;

  /// Optional announcement ticker (off by default).
  final bool showTicker;
  final List<String> initialTickerMessages;

  final ValueChanged<String>? onError;
  final ValueChanged<bool>? onPlayingChanged;

  @override
  State<LivePlayerView> createState() => LivePlayerViewState();
}

class LivePlayerViewState extends State<LivePlayerView> {
  late final LivePlayerEngine _engine;
  late final LiveMarqueeController _marquee;
  late final bool _ownsMarquee;

  StreamSubscription<bool>? _playingSub;
  StreamSubscription<bool>? _bufferingSub;
  StreamSubscription<String?>? _errorSub;

  bool _playing = false;
  bool _buffering = true;
  bool _controlsVisible = true;
  String? _error;
  Timer? _hideControls;

  LivePlayerEngine get engine => _engine;
  LiveMarqueeController get marquee => _marquee;

  @override
  void initState() {
    super.initState();
    _ownsMarquee = widget.marquee == null && widget.enableDanmaku;
    _marquee = widget.marquee ?? LiveMarqueeController();
    _marquee.danmakuEnabled = widget.enableDanmaku;
    _marquee.tickerEnabled = widget.showTicker;
    for (final t in widget.initialTickerMessages) {
      _marquee.pushTicker(t);
    }
    _engine = LivePlayerEngine();
    _bind();
    _open(widget.source);
  }

  @override
  void didUpdateWidget(covariant LivePlayerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.source.url != widget.source.url ||
        oldWidget.source.headers != widget.source.headers) {
      _open(widget.source);
    }
    if (oldWidget.enableDanmaku != widget.enableDanmaku) {
      _marquee.setDanmakuEnabled(widget.enableDanmaku);
    }
  }

  void _bind() {
    _playingSub = _engine.player.stream.playing.listen((v) {
      if (!mounted) return;
      setState(() => _playing = v);
      widget.onPlayingChanged?.call(v);
      if (v) _scheduleHideControls();
    });
    _bufferingSub = _engine.player.stream.buffering.listen((v) {
      if (!mounted) return;
      setState(() => _buffering = v);
    });
    _errorSub = _engine.errors.listen((e) {
      if (!mounted || e == null) return;
      setState(() => _error = e);
      widget.onError?.call(e);
    });
  }

  Future<void> _open(LiveSource source) async {
    setState(() {
      _error = null;
      _buffering = true;
    });
    try {
      await LivePlayerSuite.ensureInitialized();
      await _engine.open(source, play: widget.autoPlay);
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString();
      setState(() {
        _error = msg;
        _buffering = false;
      });
      widget.onError?.call(msg);
    }
  }

  void _scheduleHideControls() {
    _hideControls?.cancel();
    if (!_playing) return;
    _hideControls = Timer(const Duration(seconds: 3), () {
      if (mounted && _playing) {
        setState(() => _controlsVisible = false);
      }
    });
  }

  void togglePlay() {
    _engine.playOrPause();
    setState(() => _controlsVisible = true);
    _scheduleHideControls();
  }

  Future<void> setMuted(bool muted) => _engine.setMuted(muted);

  Future<void> switchSource(LiveSource source) => _open(source);

  /// Play a **弹幕** over the video.
  void pushDanmaku(
    String text, {
    Color? color,
    bool highlight = false,
  }) {
    if (!_marquee.danmakuEnabled || !_marquee.enabled) return;
    _marquee.pushDanmaku(text, color: color, highlight: highlight);
  }

  void pushTicker(String text) => _marquee.pushTicker(text);

  void setDanmakuEnabled(bool enabled) => _marquee.setDanmakuEnabled(enabled);

  void setMarqueeEnabled(bool enabled) => _marquee.setEnabled(enabled);

  void setTickerEnabled(bool enabled) => _marquee.setTickerEnabled(enabled);

  @override
  void dispose() {
    _hideControls?.cancel();
    _playingSub?.cancel();
    _bufferingSub?.cancel();
    _errorSub?.cancel();
    if (_ownsMarquee) {
      _marquee.dispose();
    }
    _engine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showDm = widget.enableDanmaku || widget.marquee != null;

    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Video(
            controller: _engine.controller,
            fit: widget.fit,
            controls: NoVideoControls,
          ),

          // 弹幕层（套件核心能力）
          if (showDm)
            Positioned.fill(
              child: LiveMarqueeOverlay(
                controller: _marquee,
                showTicker: widget.showTicker,
                topInset: 8,
              ),
            ),

          if (_buffering && _error == null)
            const Center(
              child: SizedBox(
                width: 36,
                height: 36,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              ),
            ),

          if (_error != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.white70, size: 40),
                    const SizedBox(height: 10),
                    const Text(
                      '播放失败',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => _open(widget.source),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.hotPink,
                      ),
                      child: const Text('重试'),
                    ),
                  ],
                ),
              ),
            ),

          if (widget.overlay != null) Positioned.fill(child: widget.overlay!),

          if (widget.showControls)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () {
                  setState(() => _controlsVisible = !_controlsVisible);
                  if (_controlsVisible) _scheduleHideControls();
                },
                onDoubleTap: togglePlay,
              ),
            ),

          if (widget.showControls &&
              _controlsVisible &&
              !_playing &&
              _error == null)
            Center(
              child: GestureDetector(
                onTap: togglePlay,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withValues(alpha: 0.45),
                    border: Border.all(color: Colors.white54, width: 2),
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
              ),
            ),

          Positioned(
            left: 10,
            bottom: 10,
            child: _ProtocolBadge(source: widget.source),
          ),
        ],
      ),
    );
  }
}

class _ProtocolBadge extends StatelessWidget {
  const _ProtocolBadge({required this.source});

  final LiveSource source;

  @override
  Widget build(BuildContext context) {
    final p = source.resolvedProtocol;
    final label = switch (p) {
      LiveProtocol.flv => 'FLV',
      LiveProtocol.hls => source.encryption == HlsEncryption.aes128
          ? 'HLS·AES'
          : 'HLS',
      LiveProtocol.progressive => 'MP4',
      LiveProtocol.auto => 'AUTO',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
