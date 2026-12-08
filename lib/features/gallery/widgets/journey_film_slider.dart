import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../data/models/wedding_config_model.dart';

class JourneyFilmSlider extends StatefulWidget {
  final List<GalleryItem> items;
  final bool isTamil;

  const JourneyFilmSlider({
    super.key,
    required this.items,
    this.isTamil = false,
  });

  @override
  State<JourneyFilmSlider> createState() => _JourneyFilmSliderState();
}

class _JourneyFilmSliderState extends State<JourneyFilmSlider>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _kenBurnsController;
  Timer? _autoPlayTimer;
  double _currentPage = 1000.0;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    final initialPage = widget.items.isEmpty ? 0 : widget.items.length * 100;
    _currentPage = initialPage.toDouble();
    _pageController = PageController(
      initialPage: initialPage,
      viewportFraction: 0.42,
    )..addListener(() {
        if (mounted && _pageController.hasClients) {
          setState(() {
            _currentPage = _pageController.page ?? _currentPage;
          });
        }
      });

    _kenBurnsController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startAutoPlay();
    });
  }

  void _startAutoPlay() {
    _autoPlayTimer?.cancel();
    _autoPlayTimer = Timer.periodic(const Duration(milliseconds: 2400), (_) {
      if (!mounted || _isPaused || !_pageController.hasClients) return;
      if (widget.items.isEmpty) return;
      _pageController.nextPage(
        duration: const Duration(milliseconds: 1100),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.dispose();
    _kenBurnsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();

    final isMobile = ResponsiveLayout.isMobile(context);
    final carouselHeight = isMobile ? 270.0 : 340.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 56),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.backgroundIvory,
            AppColors.surfaceCream,
            AppColors.backgroundIvory,
          ],
        ),
      ),
      child: Column(
        children: [
          // Romantic 3D Film Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.auto_awesome_rounded,
                        color: AppColors.antiqueGold, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      widget.isTamil
                          ? '3D அன்பின் பயணத் திரைப்படம்'
                          : 'OUR 3D JOURNEY FILM',
                      style: GoogleFonts.cinzel(
                        fontSize: isMobile ? 14 : 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2.5,
                        color: AppColors.primaryMaroon,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.favorite_rounded,
                        color: AppColors.primaryMaroon, size: 18),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  widget.isTamil
                      ? 'உண்மையான அன்பும் மகிழ்ச்சியான தருணங்களும் — 3D நினைவுச் சுருள்'
                      : 'True Love & Happy Moments — 3D Continuous Memory Reel',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: isMobile ? 14 : 17,
                    fontStyle: FontStyle.italic,
                    color: AppColors.textMutedBrown,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // 3D Perspective Coverflow Carousel
          MouseRegion(
            onEnter: (_) => _isPaused = true,
            onExit: (_) => _isPaused = false,
            child: GestureDetector(
              onTapDown: (_) => _isPaused = true,
              onTapUp: (_) => _isPaused = false,
              onTapCancel: () => _isPaused = false,
              child: SizedBox(
                height: carouselHeight,
                width: double.infinity,
                child: PageView.builder(
                  controller: _pageController,
                  itemBuilder: (context, index) {
                    final item = widget.items[index % widget.items.length];
                    final diff = (index - _currentPage);
                    final absDiff = diff.abs().clamp(0.0, 2.0);

                    // 3D Coverflow math: center card pops forward, side cards tilt in 3D
                    final scale = (1.0 - (absDiff * 0.18)).clamp(0.72, 1.0);
                    final rotateY = (diff * 0.42).clamp(-0.65, 0.65);
                    final opacity = (1.0 - (absDiff * 0.25)).clamp(0.45, 1.0);
                    final isCenter = absDiff < 0.35;

                    return Center(
                      child: Opacity(
                        opacity: opacity,
                        child: Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.0014)
                            ..rotateY(rotateY)
                            ..scaleByDouble(scale, scale, 1.0, 1.0),
                          child: _build3DCard(
                            item: item,
                            isCenter: isCenter,
                            isMobile: isMobile,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _build3DCard({
    required GalleryItem item,
    required bool isCenter,
    required bool isMobile,
  }) {
    final cardWidth = isMobile ? 220.0 : 300.0;
    final cardHeight = isMobile ? 235.0 : 295.0;

    return Container(
      width: cardWidth,
      height: cardHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCenter
              ? AppColors.antiqueGold
              : AppColors.antiqueGold.withValues(alpha: 0.45),
          width: isCenter ? 2.5 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isCenter
                ? AppColors.primaryMaroon.withValues(alpha: 0.32)
                : Colors.black.withValues(alpha: 0.18),
            blurRadius: isCenter ? 24 : 12,
            offset: Offset(0, isCenter ? 12 : 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _kenBurnsController,
            builder: (context, child) {
              final zoom = isCenter ? (1.0 + _kenBurnsController.value * 0.06) : 1.0;
              return Transform.scale(scale: zoom, child: child);
            },
            child: Image.asset(
              item.assetPath ?? 'assets/images/couple.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (context, error, stackTrace) => Container(
                color: AppColors.surfaceCream,
                child: Icon(Icons.favorite, color: AppColors.antiqueGold),
              ),
            ),
          ),
          // Warm romantic gradient overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: isCenter ? 0.65 : 0.45),
                ],
                stops: const [0.55, 1.0],
              ),
            ),
          ),
          // Heart badge
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.35),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.favorite_rounded,
                color: isCenter ? AppColors.antiqueGoldLight : Colors.white70,
                size: 16,
              ),
            ),
          ),
          // Caption
          Positioned(
            left: 14,
            right: 14,
            bottom: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.cinzel(
                    fontSize: isMobile ? 13 : 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: isMobile ? 12 : 13,
                    fontStyle: FontStyle.italic,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
