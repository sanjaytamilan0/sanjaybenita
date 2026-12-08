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
  late final ScrollController _scrollController;
  Timer? _scrollTimer;
  late final AnimationController _kenBurnsController;
  bool _isPaused = false;

  // Duplicate list for seamless infinite film loop
  List<GalleryItem> get _loopItems =>
      widget.items.isEmpty ? [] : [...widget.items, ...widget.items];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _kenBurnsController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startAutoScroll();
    });
  }

  void _startAutoScroll() {
    _scrollTimer?.cancel();
    _scrollTimer = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (!mounted || _isPaused || !_scrollController.hasClients) return;
      final maxScroll = _scrollController.position.maxScrollExtent;
      if (maxScroll <= 0) return;

      final halfScroll = maxScroll / 2;
      final nextOffset = _scrollController.offset + 1.1;

      if (nextOffset >= halfScroll) {
        // Seamlessly jump back to start of duplicated strip
        _scrollController.jumpTo(nextOffset - halfScroll);
      } else {
        _scrollController.jumpTo(nextOffset);
      }
    });
  }

  @override
  void dispose() {
    _scrollTimer?.cancel();
    _scrollController.dispose();
    _kenBurnsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();

    final isMobile = ResponsiveLayout.isMobile(context);
    final frameWidth = isMobile ? 220.0 : 280.0;
    final frameHeight = isMobile ? 165.0 : 210.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 48),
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
          // Romantic Film Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.movie_filter_rounded,
                        color: AppColors.antiqueGold, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      widget.isTamil
                          ? 'அன்பின் பயணத் திரைப்படம்'
                          : 'OUR JOURNEY FILM',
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
                      ? 'உண்மையான அன்பும் மகிழ்ச்சியான தருணங்களும் — தானாக ஓடும் நினைவுச் சுருள்'
                      : 'True Love & Happy Moments — Continuous Memory Reel',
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
          const SizedBox(height: 24),

          // Cinema Film Strip Container
          MouseRegion(
            onEnter: (_) => _isPaused = true,
            onExit: (_) => _isPaused = false,
            child: GestureDetector(
              onTapDown: (_) => _isPaused = true,
              onTapUp: (_) => _isPaused = false,
              onTapCancel: () => _isPaused = false,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF1A0F12),
                  border: Border.symmetric(
                    horizontal: BorderSide(
                      color: AppColors.antiqueGold,
                      width: 2.0,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Top Film Sprocket Holes
                    _buildSprocketRow(),
                    const SizedBox(height: 6),

                    // Auto-scrolling Film Frames
                    SizedBox(
                      height: frameHeight + 34,
                      child: ListView.builder(
                        controller: _scrollController,
                        scrollDirection: Axis.horizontal,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _loopItems.length,
                        itemBuilder: (context, index) {
                          final item = _loopItems[index];
                          return _buildFilmFrame(
                            item: item,
                            width: frameWidth,
                            height: frameHeight,
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 6),
                    // Bottom Film Sprocket Holes
                    _buildSprocketRow(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSprocketRow() {
    return Container(
      height: 16,
      padding: const EdgeInsets.symmetric(vertical: 3),
      color: const Color(0xFF12090B),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final count = (constraints.maxWidth / 28).floor().clamp(10, 80);
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(
              count,
              (_) => Container(
                width: 12,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.antiqueGold.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilmFrame({
    required GalleryItem item,
    required double width,
    required double height,
  }) {
    return Container(
      width: width,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.antiqueGold.withValues(alpha: 0.65),
                width: 1.5,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedBuilder(
                  animation: _kenBurnsController,
                  builder: (context, child) {
                    final scale = 1.0 + (_kenBurnsController.value * 0.08);
                    return Transform.scale(
                      scale: scale,
                      child: child,
                    );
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
                // Warm cinema vignette overlay
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.45),
                      ],
                      stops: const [0.55, 1.0],
                    ),
                  ),
                ),
                // Floating heart badge
                Positioned(
                  top: 8,
                  right: 8,
                  child: Icon(
                    Icons.favorite,
                    color: Colors.white.withValues(alpha: 0.85),
                    size: 16,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.cormorantGaramond(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.antiqueGoldLight,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}
