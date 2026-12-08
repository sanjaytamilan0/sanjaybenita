import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanjay_and_benita/core/theme/app_colors.dart';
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
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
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
      key: _scaffoldKey,
      drawer: _buildMobileDrawer(config, currentLang == AppLanguage.tamil),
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
              onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileDrawer(dynamic config, bool isTamil) {
    return Drawer(
      backgroundColor: AppColors.backgroundIvory,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
              decoration: BoxDecoration(
                color: AppColors.primaryMaroon,
                border: Border(
                  bottom: BorderSide(color: AppColors.antiqueGold, width: 2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${config.groomName} ❤️ ${config.brideName}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    config.invitationTitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.antiqueGoldLight,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _drawerNavItem(Icons.favorite_outline, isTamil ? 'அழைப்பு' : 'Invitation', 0),
            _drawerNavItem(Icons.people_outline, isTamil ? 'மணமக்கள்' : 'Couple', 1),
            _drawerNavItem(Icons.auto_stories_outlined, isTamil ? 'காதல் கதை' : 'Our Story', 2),
            _drawerNavItem(Icons.event_outlined, isTamil ? 'நிகழ்வுகள்' : 'Events', 3),
            _drawerNavItem(Icons.photo_library_outlined, isTamil ? 'படங்கள்' : 'Gallery', 4),
            _drawerNavItem(Icons.location_on_outlined, isTamil ? 'இடம்' : 'Venue & Contact', 5),
            const Divider(height: 28),
            ListTile(
              leading: Icon(Icons.picture_as_pdf_rounded, color: AppColors.primaryMaroon),
              title: Text(
                isTamil ? 'அழைப்பிதழ் பதிவிறக்கு' : 'Download Invitation',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDarkBrown,
                ),
              ),
              onTap: () {
                Navigator.of(context).pop();
                _downloadPdf();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerNavItem(IconData icon, String title, int index) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primaryMaroon),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textDarkBrown,
        ),
      ),
      onTap: () {
        Navigator.of(context).pop();
        _scrollToSection(index);
      },
    );
  }
}
