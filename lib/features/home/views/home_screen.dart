import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanjay_and_benita/core/utils/url_helper.dart';
import 'package:sanjay_and_benita/data/repositories/wedding_config_repository.dart';
import 'package:sanjay_and_benita/features/couple/views/couple_section.dart';
import 'package:sanjay_and_benita/features/love_story/views/love_story_section.dart';
import 'package:sanjay_and_benita/features/events/views/events_section.dart';
import 'package:sanjay_and_benita/features/gallery/views/gallery_section.dart';
import 'package:sanjay_and_benita/features/gallery/widgets/journey_film_slider.dart';
import 'package:sanjay_and_benita/features/contact/views/contact_location_section.dart';
import 'package:sanjay_and_benita/features/home/widgets/invitation_preview_dialog.dart';
import 'package:sanjay_and_benita/features/home/widgets/wedding_nav_bar.dart';
import 'package:sanjay_and_benita/features/home/widgets/hero_section.dart';
import 'package:sanjay_and_benita/features/home/widgets/invitation_message_section.dart';
import 'package:sanjay_and_benita/features/home/widgets/footer_section.dart';
import 'package:sanjay_and_benita/features/home/viewmodels/theme_viewmodel.dart';
import 'package:sanjay_and_benita/features/home/viewmodels/language_viewmodel.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  // Global Keys for smooth scrolling navigation
  final GlobalKey _invitationKey = GlobalKey();
  final GlobalKey _coupleKey = GlobalKey();
  final GlobalKey _storyKey = GlobalKey();
  final GlobalKey _eventsKey = GlobalKey();
  final GlobalKey _galleryKey = GlobalKey();
  final GlobalKey _locationKey = GlobalKey();

  void _scrollToSection(int index) {
    GlobalKey targetKey;
    switch (index) {
      case 0:
        targetKey = _invitationKey;
        break;
      case 1:
        targetKey = _coupleKey;
        break;
      case 2:
        targetKey = _storyKey;
        break;
      case 3:
        targetKey = _eventsKey;
        break;
      case 4:
        targetKey = _galleryKey;
        break;
      case 5:
      default:
        targetKey = _locationKey;
        break;
    }

    final sectionContext = targetKey.currentContext;
    if (sectionContext != null) {
      Scrollable.ensureVisible(
        sectionContext,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _showInvitationPreview() {
    final currentLang = ref.read(languageProvider);
    final config = WeddingConfigRepository.getConfig(currentLang);
    InvitationPreviewDialog.show(context, config);
  }

  void _downloadPdf() async {
    _showInvitationPreview();
  }

  void _shareWhatsApp() {
    final currentLang = ref.read(languageProvider);
    final config = WeddingConfigRepository.getConfig(currentLang);
    final currentUrl = Uri.base.toString();
    final message = '${config.whatsappShareMessage}\n$currentUrl';
    UrlHelper.openWhatsApp(phoneOrEmpty: '', message: message);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch theme and language changes to trigger full UI rebuild
    final themeState = ref.watch(weddingThemeStateProvider);
    final currentTheme = themeState.themeType;
    final currentLang = ref.watch(languageProvider);
    final config = WeddingConfigRepository.getConfig(currentLang);

    return Scaffold(
      body: Stack(
        children: [
          TweenAnimationBuilder<double>(
            key: ValueKey('${currentTheme.name}_${currentLang.name}'),
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.scale(
                  scale: 0.97 + (0.03 * value),
                  child: child,
                ),
              );
            },
            child: SingleChildScrollView(
              controller: _scrollController,
            child: Column(
              children: [
                const SizedBox(height: 70),
                HeroSection(
                  config: config,
                  onExploreClick: () => _scrollToSection(0),
                  onPreviewInvitation: _showInvitationPreview,
                ),
                Container(
                  key: _invitationKey,
                  child: InvitationMessageSection(
                    config: config,
                    onPreviewInvitation: _showInvitationPreview,
                  ),
                ),
                Container(
                  key: _coupleKey,
                  child: CoupleSection(config: config),
                ),
                Container(
                  key: _storyKey,
                  child: LoveStorySection(milestones: config.loveStory),
                ),
                Container(
                  key: _eventsKey,
                  child: EventsSection(events: config.events),
                ),
                Container(
                  key: _galleryKey,
                  child: GallerySection(items: config.gallery),
                ),
                Container(
                  key: _locationKey,
                  child: ContactLocationSection(config: config),
                ),
                JourneyFilmSlider(
                  items: config.gallery,
                  isTamil: currentLang == AppLanguage.tamil,
                ),
                FooterSection(
                  config: config,
                  onNavigateToSection: _scrollToSection,
                ),
              ],
            ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: WeddingNavBar(
              config: config,
              onNavigate: _scrollToSection,
              onDownloadPdf: _downloadPdf,
              onShareWhatsApp: _shareWhatsApp,
            ),
          ),
        ],
      ),
    );
  }
}
