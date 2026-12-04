import 'package:code_way/core/controllers/portfolio_controller.dart';
import 'package:code_way/MVVM/sections/about_section.dart';
import 'package:code_way/MVVM/sections/clients_section.dart';
import 'package:code_way/MVVM/sections/contact_section.dart';
import 'package:code_way/MVVM/sections/footer_section.dart';
import 'package:code_way/MVVM/sections/home_section.dart';
import 'package:code_way/MVVM/sections/services_section.dart';
import 'package:code_way/MVVM/sections/skill_section.dart';
import 'package:code_way/MVVM/sections/works_section.dart';
import 'package:code_way/MVVM/utils/widgets/CustomNavbar.dart';
import 'package:code_way/MVVM/utils/widgets/lotti_animation.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  final PortfolioController _controller = PortfolioController.instance;

  final homeKey = GlobalKey();
  final aboutKey = GlobalKey();
  final servicesKey = GlobalKey();
  final worksKey = GlobalKey();
  final clientsKey = GlobalKey();
  final skillKey = GlobalKey();
  final contactKey = GlobalKey();
  final footerKey = GlobalKey();

  String activeSection = 'Home';
  late Map<String, GlobalKey> sectionKeys;

  bool isLoading = true;

  bool get hasWorks => _controller.projects.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _rebuildSectionKeys();
    _controller.addListener(_onPortfolioUpdated);
    _loadData();
    _scrollController.addListener(_onScroll);
  }

  void _rebuildSectionKeys() {
    sectionKeys = {
      'Home': homeKey,
      'About': aboutKey,
      'Services': servicesKey,
      if (hasWorks) 'Works': worksKey,
      'Skills': skillKey,
      'Contact': contactKey,
      'footer': footerKey,
    };
  }

  void _onPortfolioUpdated() {
    if (!mounted) return;
    setState(() {
      _rebuildSectionKeys();
    });
  }

  Future<void> _loadData() async {
    await _controller.loadPublicPortfolio();
    if (!mounted) return;
    setState(() {
      _rebuildSectionKeys();
      isLoading = false;
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_onPortfolioUpdated);
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSection(String label) {
    final key = sectionKeys[label];
    if (key != null && key.currentContext != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          Scrollable.ensureVisible(
            key.currentContext!,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
          setState(() => activeSection = label);
        } catch (e) {
          debugPrint("Scroll error: $e");
        }
      });
    }
  }

  void _onScroll() {
    for (var entry in sectionKeys.entries) {
      final key = entry.value;
      final context = key.currentContext;
      if (context != null) {
        final box = context.findRenderObject() as RenderBox;
        final position = box.localToGlobal(Offset.zero).dy;

        if (position <= 150 && position + box.size.height > 150) {
          if (activeSection != entry.key) {
            setState(() {
              activeSection = entry.key;
            });
          }
          break;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading && !_controller.hasLoaded) {
      return Scaffold(
        body: Container(
          color: Colors.white,
          width: double.infinity,
          height: double.infinity,
          child: const Center(child: CodewayLoadingScreen()),
        ),
      );
    }

    final profile = _controller.profile;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            CustomNavbar(
              onNavTap: _scrollToSection,
              activeLabel: activeSection,
              brandName: profile.fullName,
              navItems: [
                'Home',
                'About',
                'Services',
                if (hasWorks) 'Works',
                'Skills',
                'Contact',
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const ClampingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      key: homeKey,
                      child: HomeSection(
                        LetsBuildTogether: () => _scrollToSection("Contact"),
                        onViewWorkPressed: () =>
                            _scrollToSection(hasWorks ? 'Works' : 'Services'),
                        profile: profile,
                      ),
                    ),
                    if (profile.isVisible)
                      Container(
                        key: aboutKey,
                        color: Colors.white,
                        child: AboutSection(profile: profile),
                      ),
                    Container(
                      key: servicesKey,
                      color: const Color.fromARGB(156, 252, 252, 252),
                      child: ServicesSection(services: _controller.services),
                    ),
                    Container(
                      key: worksKey,
                      color: Colors.white,
                      child: WorksSection(projects: _controller.projects),
                    ),
                    Container(
                      key: clientsKey,
                      color: Colors.white,
                      child: ClientsSection(
                        clients: _controller.clients,
                        highlights: _controller.highlights,
                      ),
                    ),
                    Container(
                      key: skillKey,
                      child: SkillSection(skills: _controller.skills),
                    ),
                    Container(
                      key: contactKey,
                      child: ContactSection(
                        emailAddress: profile.emailAddress,
                        whatsappUrl: _controller.whatsappUrl,
                      ),
                    ),
                    if (_controller.settings.isVisible)
                      Container(
                        key: footerKey,
                        color: const Color(0xFF1F1F1F),
                        child: FooterSection(
                          ownerName: profile.fullName,
                          settings: _controller.settings,
                          socialLinks: _controller.socialLinks,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
