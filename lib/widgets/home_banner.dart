import 'dart:async';

import 'package:flutter/material.dart';
import '../core/app_enums.dart';
import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import 'animated_pulse_icon.dart';
import 'glass_chip.dart';

/// Home recommend banner carousel — sports-live style.
class HomeBannerCarousel extends StatefulWidget {
  const HomeBannerCarousel({
    super.key,
    required this.banners,
    this.onTap,
    this.height = 148,
  });

  final List<HomeBanner> banners;
  final ValueChanged<HomeBanner>? onTap;
  final double height;

  @override
  State<HomeBannerCarousel> createState() => _HomeBannerCarouselState();
}

class _HomeBannerCarouselState extends State<HomeBannerCarousel>
    with SingleTickerProviderStateMixin {
  static const _autoInterval = Duration(seconds: 4);
  static const _animDuration = Duration(milliseconds: 480);

  late final PageController _controller;
  late final AnimationController _progressCtrl;
  int _index = 0;
  Timer? _timer;
  bool _userDragging = false;

  List<HomeBanner> get _banners => widget.banners;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 1.0);
    _progressCtrl = AnimationController(vsync: this, duration: _autoInterval);
    _startAutoPlay();
  }

  @override
  void didUpdateWidget(covariant HomeBannerCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.banners.length != widget.banners.length) {
      _index = 0;
      _restartAutoPlay();
    }
  }

  void _startAutoPlay() {
    _timer?.cancel();
    _progressCtrl
      ..stop()
      ..forward(from: 0);
    if (_banners.length <= 1) return;
    _timer = Timer.periodic(_autoInterval, (_) => _goNext());
  }

  void _restartAutoPlay() {
    if (!mounted) return;
    _startAutoPlay();
  }

  void _goNext() {
    if (!mounted || _banners.isEmpty || _userDragging) return;
    final next = (_index + 1) % _banners.length;
    _controller.animateToPage(
      next,
      duration: _animDuration,
      curve: Curves.easeOutCubic,
    );
    _progressCtrl.forward(from: 0);
  }

  void _onPageChanged(int i) {
    setState(() => _index = i);
    if (!_userDragging) {
      _progressCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _progressCtrl.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_banners.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            NotificationListener<ScrollNotification>(
              onNotification: (n) {
                if (n is ScrollStartNotification && n.dragDetails != null) {
                  _userDragging = true;
                  _timer?.cancel();
                  _progressCtrl.stop();
                } else if (n is ScrollEndNotification) {
                  if (_userDragging) {
                    _userDragging = false;
                    _restartAutoPlay();
                  }
                }
                return false;
              },
              child: PageView.builder(
                controller: _controller,
                itemCount: _banners.length,
                padEnds: true,
                onPageChanged: _onPageChanged,
                physics: const BouncingScrollPhysics(
                  parent: PageScrollPhysics(),
                ),
                itemBuilder: (context, i) {
                  return AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      double page = _index.toDouble();
                      if (_controller.hasClients &&
                          _controller.position.haveDimensions) {
                        page = _controller.page ?? page;
                      }
                      final delta = (page - i).abs().clamp(0.0, 1.0);
                      final scale = 1 - (delta * 0.06);
                      final opacity = 1 - (delta * 0.28);
                      final translateY = delta * 6;

                      return Transform.translate(
                        offset: Offset(0, translateY),
                        child: Transform.scale(
                          scale: scale,
                          alignment: Alignment.center,
                          child: ColorFiltered(
                            colorFilter: ColorFilter.matrix([
                              1,
                              0,
                              0,
                              0,
                              0,
                              0,
                              1,
                              0,
                              0,
                              0,
                              0,
                              0,
                              1,
                              0,
                              0,
                              0,
                              0,
                              0,
                              opacity,
                              0,
                            ]),
                            child: RepaintBoundary(child: child!),
                          ),
                        ),
                      );
                    },
                    child: GestureDetector(
                      onTap: () => widget.onTap?.call(_banners[i]),
                      child: _BannerCard(
                        banner: _banners[i],
                        active: i == _index,
                        progress: i == _index ? _progressCtrl : null,
                        pageCount: _banners.length,
                        pageIndex: i,
                        currentIndex: _index,
                        onDotTap: (dot) {
                          _controller.animateToPage(
                            dot,
                            duration: _animDuration,
                            curve: Curves.easeOutCubic,
                          );
                          _restartAutoPlay();
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({
    required this.banner,
    required this.active,
    required this.pageCount,
    required this.pageIndex,
    required this.currentIndex,
    required this.onDotTap,
    this.progress,
  });

  final HomeBanner banner;
  final bool active;
  final int pageCount;
  final int pageIndex;
  final int currentIndex;
  final ValueChanged<int> onDotTap;
  final Animation<double>? progress;

  List<Color> get _colors {
    if (banner.colors.length >= 2) return banner.colors;
    if (banner.colors.isNotEmpty) {
      return [banner.colors.first, AppColors.primaryDeep];
    }
    return [AppColors.primaryPurple, AppColors.primaryDeep];
  }

  @override
  Widget build(BuildContext context) {
    final colors = _colors;
    final c0 = colors.first;
    final c1 = colors.length > 1 ? colors[1] : AppColors.primaryDeep;

    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: c0.withValues(alpha: active ? 0.35 : 0.18),
            blurRadius: active ? 18 : 10,
            offset: const Offset(0, 6),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Base gradient
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [c0, Color.lerp(c0, c1, 0.55)!, c1],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          ),

          // Soft mesh orbs
          Positioned(
            right: -28,
            top: -40,
            child: _GlowOrb(
              size: 140,
              color: Colors.white.withValues(alpha: 0.14),
            ),
          ),
          Positioned(
            right: 48,
            bottom: -48,
            child: _GlowOrb(
              size: 110,
              color: AppColors.accentLime.withValues(alpha: 0.16),
            ),
          ),
          Positioned(
            left: -20,
            bottom: -30,
            child: _GlowOrb(
              size: 90,
              color: Colors.black.withValues(alpha: 0.12),
            ),
          ),

          // Diagonal glass sheen
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _SheenPainter(
                  color: Colors.white.withValues(alpha: 0.07),
                ),
              ),
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: badge + CTA chip
                Row(
                  children: [
                    GlassChip(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          banner.badgeType == BadgeType.live
                              ? const AnimatedPulseIcon(
                                  icon: Icons.sensors_rounded,
                                  size: 13,
                                  color: Colors.white,
                                )
                              : Icon(
                                  banner.badgeType.icon,
                                  size: 13,
                                  color: Colors.white,
                                ),
                          const SizedBox(width: 4),
                          Text(
                            banner.badge,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    GlassChip(
                      dense: true,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            banner.badgeType.cta,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.95),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 10,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Title
                Text(
                  banner.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    height: 1.15,
                    shadows: [
                      Shadow(
                        color: Color(0x40000000),
                        blurRadius: 8,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 5),

                // Body
                Expanded(
                  child: Text(
                    banner.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 12,
                      height: 1.35,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                // Footer line + indicators
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            banner.domains,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFFEF08A),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.1,
                            ),
                          ),
                          if (banner.footer.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              banner.footer,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.65),
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Only draw page dots on the active (visual center) card
                    // to avoid stacked indicators; always show for single-page.
                    if (pageIndex == currentIndex || pageCount == 1)
                      _PageIndicators(
                        count: pageCount,
                        index: currentIndex,
                        progress: progress,
                        onDotTap: onDotTap,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
      ),
    );
  }
}

class _SheenPainter extends CustomPainter {
  _SheenPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.35, 0)
      ..lineTo(size.width * 0.62, 0)
      ..lineTo(size.width * 0.38, size.height)
      ..lineTo(size.width * 0.12, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SheenPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _PageIndicators extends StatelessWidget {
  const _PageIndicators({
    required this.count,
    required this.index,
    required this.onDotTap,
    this.progress,
  });

  final int count;
  final int index;
  final ValueChanged<int> onDotTap;
  final Animation<double>? progress;

  @override
  Widget build(BuildContext context) {
    if (count <= 1) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(count, (i) {
          final active = i == index;
          return GestureDetector(
            onTap: () => onDotTap(i),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.5),
              child: active && progress != null
                  ? AnimatedBuilder(
                      animation: progress!,
                      builder: (context, _) {
                        return _ProgressDot(value: progress!.value);
                      },
                    )
                  : AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      width: active ? 14 : 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: active
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
            ),
          );
        }),
      ),
    );
  }
}

class _ProgressDot extends StatelessWidget {
  const _ProgressDot({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    const w = 16.0;
    const h = 5.0;
    return SizedBox(
      width: w,
      height: h,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: Colors.white.withValues(alpha: 0.28)),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: value.clamp(0.0, 1.0),
              child: const ColoredBox(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
