import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:code_way/MVVM/utils/widgets/client_link_handler.dart';
import 'package:code_way/core/data/default_portfolio_data.dart';
import 'package:code_way/core/models/client_model.dart';
import 'package:code_way/core/models/highlight_model.dart';

class ClientsSection extends StatefulWidget {
  final List<ClientModel> clients;
  final List<HighlightModel> highlights;

  const ClientsSection({
    super.key,
    this.clients = DefaultPortfolioData.clients,
    this.highlights = DefaultPortfolioData.highlights,
  });

  @override
  State<ClientsSection> createState() => _ClientsSectionState();
}

class _ClientsSectionState extends State<ClientsSection>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  Timer? _timer;
  bool _isHovering = false;

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _pulseController;

  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _pulseAnimation;

  final LinearGradient gradient = const LinearGradient(
    colors: [Color(0xFF3B82F6), Color(0xFFFBBF24)],
  );

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
    _setupAnimations();
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _pulseAnimation =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.1), weight: 1),
          TweenSequenceItem(tween: Tween(begin: 1.1, end: 1.0), weight: 1),
        ]).animate(
          CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
        );

    _fadeController.forward();
    _slideController.forward();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _pulseController.forward();
    });
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(milliseconds: 15), (timer) {
      if (!_scrollController.hasClients || _isHovering) return;

      final max = _scrollController.position.maxScrollExtent;
      if (max <= 0) return;
      double nextOffset = _scrollController.offset + 1;

      if (nextOffset >= max) {
        _scrollController.jumpTo(0);
      } else {
        _scrollController.jumpTo(nextOffset);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    double titleFontSize;
    double statFontSize;
    double statLabelFontSize;

    if (width < 600) {
      titleFontSize = 28;
      statFontSize = 26;
      statLabelFontSize = 14;
    } else if (width < 1024) {
      titleFontSize = 36;
      statFontSize = 34;
      statLabelFontSize = 16;
    } else {
      titleFontSize = 42;
      statFontSize = 40;
      statLabelFontSize = 18;
    }

    final clients = widget.clients;
    final highlights = widget.highlights;
    final scrollItems = clients.isEmpty ? <ClientModel>[] : [...clients, ...clients];

    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: EdgeInsets.symmetric(
        horizontal: width < 600 ? 20 : (width < 1024 ? 30 : 40),
        vertical: 40,
      ),
      child: SlideTransition(
        position: _slideAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            children: [
              // Animated Title with shimmer effect
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 1500),
                curve: Curves.easeInOut,
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: 0.8 + (0.2 * value),
                    child: Opacity(opacity: value, child: child),
                  );
                },
                child: ShaderMask(
                  shaderCallback: (bounds) => gradient.createShader(
                    Rect.fromLTWH(0, 0, bounds.width, bounds.height),
                  ),
                  child: Text(
                    "Client & Project Experience",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              if (highlights.isNotEmpty) ...[
                const SizedBox(height: 50),

                // Animated Highlights with pulse - Responsive layout
                ScaleTransition(
                  scale: _pulseAnimation,
                  child: width < 600
                      ? Column(
                          children: [
                            for (int i = 0; i < highlights.length; i++) ...[
                              if (i > 0) const SizedBox(height: 30),
                              _buildAnimatedStat(
                                highlights[i].value,
                                highlights[i].title,
                                highlights[i].color,
                                statFontSize,
                                statLabelFontSize,
                                i * 200,
                              ),
                            ],
                          ],
                        )
                      : Wrap(
                          alignment: WrapAlignment.center,
                          spacing: width < 1024 ? 30 : 60,
                          runSpacing: 20,
                          children: [
                            for (int i = 0; i < highlights.length; i++)
                              _buildAnimatedStat(
                                highlights[i].value,
                                highlights[i].title,
                                highlights[i].color,
                                statFontSize,
                                statLabelFontSize,
                                i * 200,
                              ),
                          ],
                        ),
                ),
              ],

              if (scrollItems.isNotEmpty) ...[
                const SizedBox(height: 50),

                // Animated client logos carousel
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: MouseRegion(
                    onEnter: (_) => setState(() => _isHovering = true),
                    onExit: (_) => setState(() => _isHovering = false),
                    child: SizedBox(
                      height: 110,
                      width: double.infinity,
                      child: ListView.builder(
                        controller: _scrollController,
                        scrollDirection: Axis.horizontal,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: scrollItems.length,
                        itemBuilder: (context, index) {
                          return _buildClientLogo(scrollItems[index], index);
                        },
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedStat(
    String value,
    String label,
    Color color,
    double valSize,
    double labelSize,
    int delay,
  ) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 800 + delay),
      curve: Curves.easeOutCubic,
      builder: (context, animValue, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - animValue)),
          child: Opacity(opacity: animValue, child: child),
        );
      },
      child: _buildStat(value, label, color, valSize, labelSize),
    );
  }

  Widget _buildStat(
    String value,
    String label,
    Color color,
    double valSize,
    double labelSize,
  ) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: valSize,
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: labelSize, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildClientLogo(ClientModel client, int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 600 + (index * 50)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(opacity: value, child: child);
      },
      child: _AnimatedClientLogoItem(client: client),
    );
  }
}

class _AnimatedClientLogoItem extends StatefulWidget {
  final ClientModel client;

  const _AnimatedClientLogoItem({required this.client});

  @override
  State<_AnimatedClientLogoItem> createState() =>
      _AnimatedClientLogoItemState();
}

class _AnimatedClientLogoItemState extends State<_AnimatedClientLogoItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  Widget _buildLogoImage() {
    final networkUrl = widget.client.logoFile.downloadUrl;
    if (networkUrl.isNotEmpty) {
      return Image.network(
        networkUrl,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) {
          if (widget.client.assetPath.isNotEmpty) {
            return Image.asset(widget.client.assetPath, fit: BoxFit.contain);
          }
          return const Icon(Icons.business, size: 32, color: Colors.grey);
        },
      );
    }
    if (widget.client.assetPath.isNotEmpty) {
      return Image.asset(
        widget.client.assetPath,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.business, size: 32, color: Colors.grey),
      );
    }
    return const Icon(Icons.business, size: 32, color: Colors.grey);
  }

  @override
  Widget build(BuildContext context) {
    final hasLinks =
        ClientNavigationHandler.availableLinks(widget.client).isNotEmpty;

    return MouseRegion(
      cursor: hasLinks ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => _hoverController.forward(),
      onExit: (_) => _hoverController.reverse(),
      child: GestureDetector(
        onTap: hasLinks
            ? () => ClientNavigationHandler.handleClientTap(
                  context,
                  widget.client,
                )
            : null,
        child: AnimatedBuilder(
        animation: _hoverController,
        builder: (context, child) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                width: 120,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: AspectRatio(
                        aspectRatio: 1.5,
                        child: _buildLogoImage(),
                      ),
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      child: Text(
                        widget.client.name,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: _hoverController.value > 0.5
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      ),
    );
  }
}
