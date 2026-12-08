import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../data/models/wedding_config_model.dart';
import '../viewmodels/audio_viewmodel.dart';
import '../viewmodels/language_viewmodel.dart';
import 'theme_selector_dialog.dart';

class WeddingNavBar extends ConsumerWidget {
  final WeddingConfig config;
  final Function(int) onNavigate;
  final VoidCallback onDownloadPdf;
  final VoidCallback onShareWhatsApp;
  final VoidCallback? onOpenDrawer;

  const WeddingNavBar({
    super.key,
    required this.config,
    required this.onNavigate,
    required this.onDownloadPdf,
    required this.onShareWhatsApp,
    this.onOpenDrawer,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isDesktop = screenWidth >= 1024;
    final isCompact = screenWidth < 700;
    final audioState = ref.watch(audioViewModelProvider);
    final currentLang = ref.watch(languageProvider);
    final isTamil = currentLang == AppLanguage.tamil;

    return Container(
      height: 70,
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveLayout.horizontalPadding(context),
      ),
      decoration: BoxDecoration(
        color: AppColors.backgroundIvory.withValues(alpha: 0.95),
        border: Border(
          bottom: BorderSide(color: AppColors.borderGold, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Leading Drawer Button (Mobile) + Logo / Brand
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isCompact && onOpenDrawer != null) ...[
                  IconButton(
                    onPressed: onOpenDrawer,
                    icon: Icon(Icons.menu_rounded, color: AppColors.primaryMaroon),
                    tooltip: isTamil ? 'பட்டியல்' : 'Menu',
                  ),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: InkWell(
                    onTap: () => onNavigate(0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.favorite, color: AppColors.primaryMaroon, size: 20),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            '${config.groomName} ❤️ ${config.brideName}',
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cinzelDecorative(
                              fontSize: isCompact ? 14 : 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryMaroon,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Actions & Navigation
          if (isCompact)
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert_rounded, color: AppColors.primaryMaroon),
              tooltip: isTamil ? 'அமைப்புகள்' : 'Settings',
              color: AppColors.surfaceCream,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: AppColors.borderGold, width: 1.2),
              ),
              onSelected: (value) {
                switch (value) {
                  case 'language':
                    ref.read(languageProvider.notifier).toggleLanguage();
                    break;
                  case 'theme':
                    ThemeSelectorDialog.show(context);
                    break;
                  case 'music':
                    ref.read(audioViewModelProvider.notifier).toggleMusic();
                    break;
                  case 'share':
                    onShareWhatsApp();
                    break;
                  case 'download':
                    onDownloadPdf();
                    break;
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'language',
                  child: Row(
                    children: [
                      Icon(Icons.language_rounded, size: 18, color: AppColors.primaryMaroon),
                      const SizedBox(width: 10),
                      Text(
                        isTamil ? 'Switch to English (ENG)' : 'தமிழ் (Tamil)',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDarkBrown,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'theme',
                  child: Row(
                    children: [
                      Icon(Icons.palette_outlined, size: 18, color: AppColors.antiqueGoldDark),
                      const SizedBox(width: 10),
                      Text(
                        isTamil ? 'தீம் மாற்றுக' : 'Wedding Theme',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDarkBrown,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'music',
                  child: Row(
                    children: [
                      Icon(
                        audioState.isPlaying ? Icons.music_note_rounded : Icons.music_off_rounded,
                        size: 18,
                        color: AppColors.primaryMaroon,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        audioState.isPlaying
                            ? (isTamil ? 'இசையை நிறுத்து' : 'Mute Music')
                            : (isTamil ? 'இசையை இயக்கு' : 'Play Music'),
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDarkBrown,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'share',
                  child: Row(
                    children: [
                      const Icon(Icons.share_rounded, size: 18, color: Colors.green),
                      const SizedBox(width: 10),
                      Text(
                        isTamil ? 'பகிரவும் (WhatsApp)' : 'Share on WhatsApp',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDarkBrown,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'download',
                  child: Row(
                    children: [
                      Icon(Icons.picture_as_pdf_rounded, size: 18, color: AppColors.primaryMaroon),
                      const SizedBox(width: 10),
                      Text(
                        isTamil ? 'அழைப்பிதழ் பதிவிறக்கு' : 'Download Invitation',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDarkBrown,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          else
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isDesktop) ...[
                _buildNavItem(isTamil ? 'மணமக்கள்' : 'Couple', () => onNavigate(1)),
                _buildNavItem(isTamil ? 'காதல் கதை' : 'Story', () => onNavigate(2)),
                _buildNavItem(isTamil ? 'நிகழ்வுகள்' : 'Events', () => onNavigate(3)),
                _buildNavItem(isTamil ? 'படங்கள்' : 'Gallery', () => onNavigate(4)),
                _buildNavItem(isTamil ? 'இடம்' : 'Venue', () => onNavigate(5)),
                const SizedBox(width: 6),
              ],

              // Language Switcher Button (English / தமிழ்)
              Tooltip(
                message: isTamil ? 'Switch to English' : 'தமிழுக்கு மாறவும்',
                child: TextButton(
                  onPressed: () =>
                      ref.read(languageProvider.notifier).toggleLanguage(),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.antiqueGold.withValues(alpha: 0.15),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: AppColors.antiqueGold.withValues(alpha: 0.6),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.language_rounded, size: 16, color: AppColors.primaryMaroon),
                      const SizedBox(width: 4),
                      Text(
                        isTamil ? 'ENG' : 'தமிழ்',
                        style: GoogleFonts.cinzel(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryMaroon,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 4),

              // Theme Switcher Button
              Tooltip(
                message: 'Change Wedding Theme Palette',
                child: IconButton(
                  onPressed: () => ThemeSelectorDialog.show(context),
                  icon: Icon(Icons.palette_outlined, color: AppColors.antiqueGoldDark),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.antiqueGold.withValues(alpha: 0.15),
                  ),
                ),
              ),

              // Music Toggle Button
              Tooltip(
                message: audioState.isPlaying ? 'Mute Music' : 'Play Wedding Music',
                child: IconButton(
                  onPressed: () =>
                      ref.read(audioViewModelProvider.notifier).toggleMusic(),
                  icon: Icon(
                    audioState.isPlaying
                        ? Icons.music_note_rounded
                        : Icons.music_off_rounded,
                    color: audioState.isPlaying
                        ? AppColors.primaryMaroon
                        : AppColors.textMutedBrown,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: audioState.isPlaying
                        ? AppColors.antiqueGold.withValues(alpha: 0.2)
                        : Colors.transparent,
                  ),
                ),
              ),

              // WhatsApp Share
              Tooltip(
                message: 'Share Invitation on WhatsApp',
                child: IconButton(
                  onPressed: onShareWhatsApp,
                  icon: const Icon(Icons.share_rounded, color: Colors.green),
                ),
              ),

              // PDF Download Button
              if (isDesktop)
                ElevatedButton.icon(
                  onPressed: onDownloadPdf,
                  icon: const Icon(Icons.download_rounded, size: 16),
                  label: Text(
                    isTamil ? 'அழைப்பிதழ் பதிவிறக்குக' : 'DOWNLOAD INVITATION',
                    style: GoogleFonts.cinzel(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                )
              else
                IconButton(
                  onPressed: onDownloadPdf,
                  icon: Icon(Icons.picture_as_pdf, color: AppColors.primaryMaroon),
                  tooltip: 'Download PDF',
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Text(
            title,
            style: GoogleFonts.cinzel(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textDarkBrown,
            ),
          ),
        ),
      ),
    );
  }
}
