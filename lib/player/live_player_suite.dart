/// Live player suite: FLV + encrypted m3u8 (HLS AES) + **danmaku (弹幕)**.
///
/// ```dart
/// await LivePlayerSuite.ensureInitialized();
///
/// final flv = LiveSource.flvLive(flvUrl: 'https://cdn.example.com/live.flv');
/// final hls = LiveSource.encryptedHls(
///   m3u8Url: 'https://cdn.example.com/live/index.m3u8',
///   headers: {'Authorization': 'Bearer <token>'},
/// );
///
/// // Danmaku on video
/// final key = GlobalKey<LivePlayerViewState>();
/// LivePlayerView(key: key, source: flv, enableDanmaku: true);
/// key.currentState?.pushDanmaku('冲冲冲', highlight: true);
/// ```
library;

export 'live_marquee.dart';
export 'live_player_engine.dart';
export 'live_player_view.dart';
export 'live_source.dart';
export 'stream_url_resolver.dart';
