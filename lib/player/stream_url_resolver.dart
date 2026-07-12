import '../models/live_stream.dart';
import 'live_source.dart';

/// Maps app [LiveStream] cards to playable [LiveSource] URLs.
///
/// Production: fill [LiveStream.hlsUrl] / [LiveStream.flvUrl] from your API.
class StreamUrlResolver {
  StreamUrlResolver._();

  /// Public demo HLS for offline-dev when no CDN URL is configured.
  static const String demoHls =
      'https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_fmp4/master.m3u8';

  /// Build ordered playable sources (primary first).
  ///
  /// Order preference:
  /// 1. Explicit encrypted/clear HLS from model
  /// 2. Explicit FLV from model
  /// 3. Demo HLS fallback (development only)
  static List<LiveSource> resolve(LiveStream stream) {
    final title = stream.title;
    final headers = Map<String, String>.from(stream.playHeaders);
    final sources = <LiveSource>[];

    final hls = stream.hlsUrl?.trim();
    if (hls != null && hls.isNotEmpty) {
      final encrypted = hls.toLowerCase().contains('encrypt') ||
          headers.containsKey('X-Encrypt-Key') ||
          headers.containsKey('Authorization');
      sources.add(
        LiveSource(
          url: hls,
          protocol: LiveProtocol.hls,
          encryption:
              encrypted ? HlsEncryption.aes128 : HlsEncryption.none,
          headers: headers,
          title: '$title · HLS',
          isLive: stream.isLive,
        ),
      );
    }

    final flv = stream.flvUrl?.trim();
    if (flv != null && flv.isNotEmpty) {
      sources.add(
        LiveSource.flvLive(
          flvUrl: flv,
          headers: headers,
          title: '$title · FLV',
        ),
      );
    }

    if (sources.isEmpty) {
      // Development fallback so the room always has a playable surface.
      sources.add(
        LiveSource(
          url: demoHls,
          protocol: LiveProtocol.hls,
          title: '$title · Demo HLS',
          isLive: false,
          headers: headers,
        ),
      );
      // Documented FLV entry (same demo if no flv) — replace with real FLV.
      // When backend only gives FLV, set LiveStream.flvUrl.
    }

    // Always expose a second "HLS AES template" slot when only demo is present,
    // so QA can switch protocol UI; real AES URL comes from stream.hlsUrl.
    if (sources.length == 1 &&
        (stream.hlsUrl == null || stream.hlsUrl!.isEmpty)) {
      sources.add(
        LiveSource(
          url: demoHls,
          protocol: LiveProtocol.hls,
          encryption: HlsEncryption.aes128,
          title: '$title · HLS (AES ready)',
          isLive: stream.isLive,
          headers: {
            ...headers,
            // Example for encrypted live CDN token:
            // 'Authorization': 'Bearer <token>',
          },
        ),
      );
    }

    return sources;
  }

  static LiveSource fromFlv(
    String url, {
    Map<String, String> headers = const {},
    String? title,
  }) =>
      LiveSource.flvLive(flvUrl: url, headers: headers, title: title);

  static LiveSource fromEncryptedM3u8(
    String url, {
    Map<String, String> headers = const {},
    String? title,
  }) =>
      LiveSource.encryptedHls(m3u8Url: url, headers: headers, title: title);
}
