import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import 'live_source.dart';

/// Thin engine around [media_kit] for FLV + HLS (incl. AES encrypted m3u8).
///
/// Capabilities:
/// - HTTP-FLV live
/// - HLS / m3u8 live & VOD
/// - Standard AES-128 / SAMPLE-AES when declared in playlist (`#EXT-X-KEY`)
/// - Custom HTTP headers (token, Referer, UA)
class LivePlayerEngine {
  LivePlayerEngine({
    PlayerConfiguration? configuration,
  }) : player = Player(
          configuration: configuration ??
              const PlayerConfiguration(
                // Prefer low latency for live; engine still buffers as needed.
                bufferSize: 32 * 1024 * 1024,
                logLevel: kDebugMode ? MPVLogLevel.warn : MPVLogLevel.error,
              ),
        ) {
    controller = VideoController(
      player,
      configuration: const VideoControllerConfiguration(
        enableHardwareAcceleration: true,
      ),
    );
  }

  final Player player;
  late final VideoController controller;

  LiveSource? _source;
  LiveSource? get source => _source;

  final _errorController = StreamController<String?>.broadcast();
  Stream<String?> get errors => _errorController.stream;

  StreamSubscription<String>? _errorSub;

  bool _disposed = false;

  /// Open and play a [LiveSource].
  Future<void> open(
    LiveSource source, {
    bool play = true,
  }) async {
    if (_disposed) return;
    _source = source;
    _errorController.add(null);

    await _errorSub?.cancel();
    _errorSub = player.stream.error.listen((e) {
      if (e.isNotEmpty) {
        _errorController.add(e);
      }
    });

    // media_kit / libmpv handles FLV + HLS; headers help auth / anti-leech.
    final media = Media(
      source.url,
      httpHeaders: {
        'User-Agent':
            'SportLivePlayer/1.0 (Flutter; media_kit; FLV+HLS)',
        ...source.headers,
      },
    );

    // Live-ish: avoid huge cache; keep reconnect friendly.
    if (source.isLive) {
      try {
        await player.setPlaylistMode(PlaylistMode.none);
      } catch (_) {}
    }

    await player.open(media, play: play);
  }

  Future<void> play() => player.play();
  Future<void> pause() => player.pause();
  Future<void> playOrPause() => player.playOrPause();

  Future<void> setVolume(double volume) => player.setVolume(volume.clamp(0, 100));

  Future<void> setMuted(bool muted) async {
    await player.setVolume(muted ? 0 : 100);
  }

  Future<void> stop() => player.stop();

  /// Switch quality / CDN by opening another URL while keeping headers/options.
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
    await _errorSub?.cancel();
    await _errorController.close();
    await player.dispose();
  }
}

/// Global one-time init for media_kit native libs.
class LivePlayerSuite {
  static bool _ready = false;

  static Future<void> ensureInitialized() async {
    if (_ready) return;
    MediaKit.ensureInitialized();
    _ready = true;
  }

  /// Build a source from raw URL with auto protocol detection.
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
