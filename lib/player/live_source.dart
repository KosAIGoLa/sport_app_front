/// Playable live source: HTTP-FLV, HLS (m3u8), including AES-encrypted HLS.
enum LiveProtocol {
  /// Auto-detect from URL extension / path.
  auto,

  /// HTTP-FLV / RTMP-like flv over HTTP.
  flv,

  /// HLS playlist (.m3u8), including AES-128 encrypted live.
  hls,

  /// Progressive MP4 / other progressive formats.
  progressive,
}

/// How HLS media segments are encrypted (standard EXT-X-KEY).
enum HlsEncryption {
  /// No encryption, or player will read #EXT-X-KEY from playlist.
  none,

  /// AES-128 (most common for “加密直播” m3u8).
  aes128,

  /// SAMPLE-AES (handled by engine if present in playlist).
  sampleAes,
}

/// Immutable description of a live stream URL for the player suite.
class LiveSource {
  const LiveSource({
    required this.url,
    this.protocol = LiveProtocol.auto,
    this.headers = const {},
    this.encryption = HlsEncryption.none,
    this.customKeyUrl,
    this.title,
    this.isLive = true,
  });

  /// Primary play URL (`.flv`, `.m3u8`, or progressive).
  final String url;

  final LiveProtocol protocol;

  /// HTTP headers (Referer, User-Agent, Authorization / token).
  final Map<String, String> headers;

  /// Declared encryption hint; AES key URI usually comes from the m3u8 itself.
  final HlsEncryption encryption;

  /// Optional override when key is served from a different host (tokenized).
  /// Engine still relies on playlist EXT-X-KEY for standard AES-128.
  final String? customKeyUrl;

  final String? title;
  final bool isLive;

  LiveProtocol get resolvedProtocol {
    if (protocol != LiveProtocol.auto) return protocol;
    final u = url.toLowerCase();
    if (u.contains('.m3u8') || u.contains('/hls') || u.contains('format=m3u8')) {
      return LiveProtocol.hls;
    }
    if (u.contains('.flv') || u.contains('format=flv') || u.contains('/flv')) {
      return LiveProtocol.flv;
    }
    return LiveProtocol.progressive;
  }

  bool get isHls => resolvedProtocol == LiveProtocol.hls;
  bool get isFlv => resolvedProtocol == LiveProtocol.flv;

  LiveSource copyWith({
    String? url,
    LiveProtocol? protocol,
    Map<String, String>? headers,
    HlsEncryption? encryption,
    String? customKeyUrl,
    String? title,
    bool? isLive,
  }) {
    return LiveSource(
      url: url ?? this.url,
      protocol: protocol ?? this.protocol,
      headers: headers ?? this.headers,
      encryption: encryption ?? this.encryption,
      customKeyUrl: customKeyUrl ?? this.customKeyUrl,
      title: title ?? this.title,
      isLive: isLive ?? this.isLive,
    );
  }

  /// Demo / fallback public streams for development.
  /// - HLS: Apple bipbop (clear) — replace with your AES m3u8 in production.
  /// - FLV: optional demo endpoint; empty string means “no demo, wait for real URL”.
  static const demoHlsClear = LiveSource(
    url:
        'https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_fmp4/master.m3u8',
    protocol: LiveProtocol.hls,
    title: 'Demo HLS',
    isLive: false,
  );

  /// Example shape for encrypted live m3u8 (replace with real CDN URL).
  /// Player reads AES-128 keys from `#EXT-X-KEY` in the playlist.
  static LiveSource encryptedHls({
    required String m3u8Url,
    Map<String, String> headers = const {},
    String? title,
  }) {
    return LiveSource(
      url: m3u8Url,
      protocol: LiveProtocol.hls,
      encryption: HlsEncryption.aes128,
      headers: headers,
      title: title ?? 'Encrypted HLS Live',
      isLive: true,
    );
  }

  /// HTTP-FLV live source.
  static LiveSource flvLive({
    required String flvUrl,
    Map<String, String> headers = const {},
    String? title,
  }) {
    return LiveSource(
      url: flvUrl,
      protocol: LiveProtocol.flv,
      headers: headers,
      title: title ?? 'FLV Live',
      isLive: true,
    );
  }
}
