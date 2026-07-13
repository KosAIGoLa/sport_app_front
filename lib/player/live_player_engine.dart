import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../core/app_strings.dart';
import 'live_source.dart';

/// Engine around ByteDance **西瓜播放器 (xgplayer)** hosted in a WebView.
///
/// Capabilities:
/// - HTTP-FLV live / VOD (`xgplayer-flv`)
/// - HLS / m3u8 live / VOD (`xgplayer-hls`, AES via playlist when supported)
/// - Progressive MP4
/// - Custom HTTP headers for FLV/HLS fetch
class LivePlayerEngine {
  LivePlayerEngine() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..addJavaScriptChannel(
        'XgBridge',
        onMessageReceived: _onBridgeMessage,
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onWebResourceError: (err) {
            if (_disposed) return;
            // Ignore subresource noise; surface only main-frame issues.
            if (err.isForMainFrame ?? false) {
              _errorController.add(err.description);
              _emitPlaying(false);
              _emitBuffering(false);
            }
          },
        ),
      );
    _configurePlatform();
  }

  void _configurePlatform() {
    final platform = _controller.platform;
    if (platform is AndroidWebViewController) {
      platform.setMediaPlaybackRequiresUserGesture(false);
    } else if (platform is WebKitWebViewController) {
      platform.setAllowsBackForwardNavigationGestures(false);
    }
  }

  late final WebViewController _controller;
  WebViewController get webViewController => _controller;

  LiveSource? _source;
  LiveSource? get source => _source;

  final _errorController = StreamController<String?>.broadcast();
  Stream<String?> get errors => _errorController.stream;

  final _playingController = StreamController<bool>.broadcast();
  Stream<bool> get playing => _playingController.stream;

  final _bufferingController = StreamController<bool>.broadcast();
  Stream<bool> get buffering => _bufferingController.stream;

  final _readyCompleter = Completer<void>();
  bool _hostLoaded = false;
  bool _disposed = false;
  bool _lastPlaying = false;
  bool _lastBuffering = true;
  double _volume = 1;
  bool _muted = false;

  /// Load xgplayer host page (once). Safe to call multiple times.
  Future<void> ensureHost() async {
    if (_disposed) return;
    if (_hostLoaded) {
      await _readyCompleter.future;
      return;
    }
    _hostLoaded = true;
    await _controller.loadFlutterAsset('assets/player/xg_host.html');
    await _readyCompleter.future.timeout(
      const Duration(seconds: 20),
      onTimeout: () {
        throw TimeoutException(AppStrings.xiguaHostTimeout);
      },
    );
  }

  void _onBridgeMessage(JavaScriptMessage message) {
    if (_disposed) return;
    try {
      final map = jsonDecode(message.message) as Map<String, dynamic>;
      final type = map['type'] as String? ?? '';
      switch (type) {
        case 'ready':
          if (!_readyCompleter.isCompleted) _readyCompleter.complete();
        case 'playing':
          _emitPlaying(map['playing'] == true);
        case 'buffering':
          _emitBuffering(map['buffering'] == true);
        case 'error':
          final msg = map['message'];
          if (msg == null || (msg is String && msg.isEmpty)) {
            _errorController.add(null);
          } else {
            _errorController.add(msg.toString());
            _emitPlaying(false);
            _emitBuffering(false);
          }
        case 'opened':
          _errorController.add(null);
        default:
          break;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('XgBridge parse error: $e / ${message.message}');
      }
    }
  }

  void _emitPlaying(bool v) {
    if (_lastPlaying == v) return;
    _lastPlaying = v;
    if (!_playingController.isClosed) _playingController.add(v);
  }

  void _emitBuffering(bool v) {
    if (_lastBuffering == v) return;
    _lastBuffering = v;
    if (!_bufferingController.isClosed) _bufferingController.add(v);
  }

  String _protocolLabel(LiveSource source) {
    switch (source.resolvedProtocol) {
      case LiveProtocol.flv:
        return 'flv';
      case LiveProtocol.hls:
        return 'hls';
      case LiveProtocol.progressive:
        return 'progressive';
      case LiveProtocol.auto:
        return 'auto';
    }
  }

  /// Open and play a [LiveSource].
  Future<void> open(
    LiveSource source, {
    bool play = true,
  }) async {
    if (_disposed) return;
    _source = source;
    _errorController.add(null);
    _emitBuffering(true);

    await ensureHost();
    if (_disposed) return;

    final payload = <String, dynamic>{
      'url': source.url,
      'isLive': source.isLive,
      'autoplay': play,
      'protocol': _protocolLabel(source),
      'headers': source.headers,
      'volume': _muted ? 0.0 : _volume,
    };

    final js =
        'window.XgApi && window.XgApi.open(${jsonEncode(payload)});';
    await _controller.runJavaScript(js);

    if (_muted) {
      await _controller.runJavaScript(
        'window.XgApi && window.XgApi.setMuted(true);',
      );
    }
  }

  Future<void> play() async {
    await _controller.runJavaScript('window.XgApi && window.XgApi.play();');
  }

  Future<void> pause() async {
    await _controller.runJavaScript('window.XgApi && window.XgApi.pause();');
  }

  Future<void> playOrPause() async {
    await _controller.runJavaScript(
      'window.XgApi && window.XgApi.playOrPause();',
    );
  }

  /// Volume 0–100.
  Future<void> setVolume(double volume) async {
    _volume = (volume.clamp(0, 100) / 100).toDouble();
    if (_muted) return;
    await _controller.runJavaScript(
      'window.XgApi && window.XgApi.setVolume($_volume);',
    );
  }

  Future<void> setMuted(bool muted) async {
    _muted = muted;
    await _controller.runJavaScript(
      'window.XgApi && window.XgApi.setMuted(${muted ? 'true' : 'false'});',
    );
  }

  Future<void> stop() async {
    await pause();
  }

  Future<void> switchUrl(
    String url, {
    Map<String, String>? headers,
  }) async {
    final base = _source;
    if (base == null) {
      await open(LiveSource(url: url, headers: headers ?? const {}));
      return;
    }
    await open(
      base.copyWith(
        url: url,
        headers: headers ?? base.headers,
      ),
    );
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    try {
      await _controller.runJavaScript(
        'window.XgApi && window.XgApi.destroy && window.XgApi.destroy();',
      );
    } catch (_) {}
    if (!_readyCompleter.isCompleted) {
      _readyCompleter.complete();
    }
    await _errorController.close();
    await _playingController.close();
    await _bufferingController.close();
  }
}

/// Global one-time init for the player suite.
class LivePlayerSuite {
  static bool _ready = false;

  static Future<void> ensureInitialized() async {
    if (_ready) return;
    // WebView + xgplayer host load on first open.
    _ready = true;
  }

  static LiveSource sourceFromUrl(
    String url, {
    Map<String, String> headers = const {},
    HlsEncryption encryption = HlsEncryption.none,
    String? title,
    bool isLive = true,
  }) {
    return LiveSource(
      url: url,
      headers: headers,
      encryption: encryption,
      title: title,
      isLive: isLive,
    );
  }
}
