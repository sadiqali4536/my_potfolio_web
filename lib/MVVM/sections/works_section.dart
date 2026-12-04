import 'package:flutter/material.dart';
import 'package:code_way/MVVM/model/mydata.dart';
import 'package:code_way/core/controllers/portfolio_controller.dart';
import 'package:code_way/core/models/project_model.dart';
import 'package:code_way/MVVM/pages/work_view_page.dart';

/// ---------------- Responsive Image Widget ----------------
class ResponsiveImage extends StatelessWidget {
  final String imageUrl;
  final double aspectRatio; // width / height
  final double? maxHeight; // optional max height

  const ResponsiveImage({
    super.key,
    required this.imageUrl,
    this.aspectRatio = 16 / 9,
    this.maxHeight,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Adjust container width based on screen size
    double containerWidth = screenWidth * 0.9;
    if (screenWidth >= 600 && screenWidth < 1024) containerWidth = 400;
    if (screenWidth >= 1024 && screenWidth < 1440) containerWidth = 500;
    if (screenWidth >= 1440) containerWidth = 600;

    double containerHeight = containerWidth / aspectRatio;
    if (maxHeight != null && containerHeight > maxHeight!) {
      containerHeight = maxHeight!;
    }

    Widget imageWidget;
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      imageWidget = Image.network(
        imageUrl,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Image.asset(
          'assets/background_gradient_image/skill_backround.png',
          fit: BoxFit.contain,
        ),
      );
    } else if (imageUrl.isNotEmpty) {
      imageWidget = Image.asset(
        imageUrl,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Image.asset(
          'assets/background_gradient_image/skill_backround.png',
          fit: BoxFit.contain,
        ),
      );
    } else {
      imageWidget = Image.asset(
        'assets/background_gradient_image/skill_backround.png',
        fit: BoxFit.contain,
      );
    }

    return Container(
      width: containerWidth,
      height: containerHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: const Color.fromARGB(255, 255, 255, 255),
      ),
      clipBehavior: Clip.antiAlias,
      child: imageWidget,
    );
  }
}

/// ---------------- Works Section ----------------
class WorksSection extends StatelessWidget {
  final List<ProjectModel>? projects;

  const WorksSection({super.key, this.projects});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> projectMaps =
        (projects ?? PortfolioController.instance.projects)
            .map((p) => p.toLegacyMap())
            .toList();

    if (projectMaps.isEmpty) {
      return const SizedBox.shrink();
    }

    final size = MediaQuery.of(context).size;
    final width = size.width;

    double cardWidth;

    if (width < 600) {
      cardWidth = width * 0.9;
    } else if (width < 1024) {
      cardWidth = (width - 72) / 2;
    } else if (width < 1440) {
      cardWidth = (width - 96) / 3;
    } else {
      cardWidth = (width - 120) / 4;
    }

    // Show only first 6 projects
    final displayProjects = projectMaps.take(6).toList();
    final hasMore = projectMaps.length > 6;

    return Container(
      color: Colors.white,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          width < 600
              ? Column(
                  children: [
                    const Text(
                      'Recent Works',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A2E),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (hasMore) ...[
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const WorkViewPage(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.grid_view, size: 18),
                        label: Text(
                          'View All (${projectMaps.length})',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A1A2E),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 4,
                        ),
                      ),
                    ],
                  ],
                )
              : SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: Stack(
                    children: [
                      if (hasMore)
                        Positioned(
                          right: 0,
                          top: 0,
                          bottom: 0,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const WorkViewPage(),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.grid_view, size: 18),
                              label: Text(
                                'View All (${projectMaps.length})',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1A1A2E),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 4,
                              ),
                            ),
                          ),
                        ),
                      Center(
                        child: Text(
                          'Recent Works',
                          style: TextStyle(
                            fontSize: width < 1024 ? 32 : 40,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1A1A2E),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
          const SizedBox(height: 8),
          const Text(
            'Mobile applications I have contributed to',
            style: TextStyle(fontSize: 20, color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 40),
          Center(
            child: Wrap(
              spacing: 24,
              runSpacing: 24,
              alignment: WrapAlignment.center,
              children: displayProjects
                  .map(
                    (project) => WorksCard(project: project, width: cardWidth),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

/// ---------------- Works Card ----------------
class WorksCard extends StatefulWidget {
  final Map<String, dynamic> project;
  final double width;

  const WorksCard({super.key, required this.project, required this.width});

  @override
  State<WorksCard> createState() => _WorksCardState();
}

class _WorksCardState extends State<WorksCard>
    with SingleTickerProviderStateMixin {
  bool isHovered = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.02,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _elevationAnimation = Tween<double>(
      begin: 4.0,
      end: 12.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onHover(bool hover) {
    setState(() {
      isHovered = hover;
      if (hover) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _onHover(true),
      onExit: (_) => _onHover(false),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProjectDetailsPage(project: widget.project),
            ),
          );
        },
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                width: widget.width,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: _elevationAnimation.value,
                      offset: Offset(0, _elevationAnimation.value / 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ResponsiveImage(
                      imageUrl: (widget.project["image"] ?? '').toString(),
                      aspectRatio: 280 / 140,
                      maxHeight: 140,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (widget.project['title'] ?? '').toString(),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A2E),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            (widget.project['description'] ?? '').toString(),
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF6B7280),
                              height: 1.4,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: List<Widget>.from(
                              ((widget.project['tech'] ?? []) as List<dynamic>)
                                  .map((tech) {
                                    final techStr = tech.toString();
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _getTechColor(techStr),
                                        borderRadius: BorderRadius.circular(
                                          9999,
                                        ),
                                      ),
                                      child: Text(
                                        techStr,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: _getTechTextColor(techStr),
                                        ),
                                      ),
                                    );
                                  })
                                  .toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Color _getTechColor(String tech) {
    switch (tech.toLowerCase()) {
      case 'flutter':
        return const Color(0xFFE3F2FD);
      case 'firebase':
        return const Color(0xFFFFF3E0);
      case 'node.js':
        return const Color(0xFFE8F5E9);
      case 'sqlite':
        return const Color(0xFFFCE4EC);
      case 'rest api':
        return const Color(0xFFE1F5FE);
      default:
        return const Color(0xFFF3E5F5);
    }
  }

  Color _getTechTextColor(String tech) {
    switch (tech.toLowerCase()) {
      case 'flutter':
        return const Color(0xFF1976D2);
      case 'firebase':
        return const Color(0xFFE65100);
      case 'node.js':
        return const Color(0xFF2E7D32);
      case 'sqlite':
        return const Color(0xFFC2185B);
      case 'rest api':
        return const Color(0xFF0277BD);
      default:
        return const Color(0xFF6A1B9A);
    }
  }
}

/// ---------------- Project Details Page ----------------
class ProjectDetailsPage extends StatelessWidget {
  final Map<String, dynamic> project;

  const ProjectDetailsPage({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    if (width < 600) return _buildBaseLayout(context, isMobile: true);
    if (width < 1024) return _buildBaseLayout(context, horizontalPadding: 40);
    if (width < 1440) return _buildBaseLayout(context, horizontalPadding: 60);
    return _buildBaseLayout(context, horizontalPadding: 120);
  }

  Widget _buildBaseLayout(
    BuildContext context, {
    bool isMobile = false,
    double horizontalPadding = 20,
  }) {
    final features = ((project['features'] ?? []) as List<dynamic>)
        .map((f) => f.toString())
        .where((f) => f.isNotEmpty)
        .toList();
    final gallery = ((project['gallery'] ?? []) as List<dynamic>)
        .map((g) => g.toString())
        .where((g) => g.isNotEmpty)
        .toList();

    final String fullDesc =
        (project['fullDescription'] ?? project['description'] ?? '').toString();
    final String githubUrl = (project['githubUrl'] ?? '').toString().trim();
    final String playStoreUrl = (project['playStoreUrl'] ?? '')
        .toString()
        .trim();
    final String appStoreUrl = (project['appStoreUrl'] ?? '').toString().trim();
    final String websiteUrl = (project['websiteUrl'] ?? '').toString().trim();
    final bool hasLinks =
        githubUrl.isNotEmpty ||
        playStoreUrl.isNotEmpty ||
        appStoreUrl.isNotEmpty ||
        websiteUrl.isNotEmpty;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: isMobile ? 250 : 400,
            pinned: true,
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF1A1A2E),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      project['color'] ?? Colors.blue,
                      ((project['color'] as Color?) ?? Colors.blue).withOpacity(
                        0.7,
                      ),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: ResponsiveImage(
                    imageUrl: (project['image'] ?? '').toString(),
                    aspectRatio: 16 / 9,
                    maxHeight: isMobile ? 250 : 400,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              color: const Color(0xFFF8F9FD),
              child: Column(
                children: [
                  const SizedBox(height: 30),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTitleDescription(fullDesc),
                        if (hasLinks) ...[
                          const SizedBox(height: 20),
                          _buildLinksRow(
                            githubUrl: githubUrl,
                            playStoreUrl: playStoreUrl,
                            appStoreUrl: appStoreUrl,
                            websiteUrl: websiteUrl,
                          ),
                        ],
                        const SizedBox(height: 30),
                        _buildTechStackSection(),
                        const SizedBox(height: 30),
                        if (features.isNotEmpty)
                          _buildFeaturesSection(features),
                        const SizedBox(height: 30),
                        if (gallery.isNotEmpty) _buildGallerySection(gallery),
                        const SizedBox(height: 40),
                        Center(
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back),
                            label: const Text('Back to Projects'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 50),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinksRow({
    required String githubUrl,
    required String playStoreUrl,
    required String appStoreUrl,
    required String websiteUrl,
  }) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        if (playStoreUrl.isNotEmpty)
          ElevatedButton.icon(
            onPressed: () => Mydata.launchUrlLink(playStoreUrl),
            icon: const Icon(Icons.shop, size: 18),
            label: const Text('Google Play'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF01875F),
              foregroundColor: Colors.white,
            ),
          ),
        if (appStoreUrl.isNotEmpty)
          ElevatedButton.icon(
            onPressed: () => Mydata.launchUrlLink(appStoreUrl),
            icon: const Icon(Icons.apple, size: 18),
            label: const Text('App Store'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A1A2E),
              foregroundColor: Colors.white,
            ),
          ),
        if (githubUrl.isNotEmpty)
          OutlinedButton.icon(
            onPressed: () => Mydata.launchUrlLink(githubUrl),
            icon: const Icon(Icons.code, size: 18),
            label: const Text('GitHub'),
          ),
        if (websiteUrl.isNotEmpty)
          OutlinedButton.icon(
            onPressed: () => Mydata.launchUrlLink(websiteUrl),
            icon: const Icon(Icons.open_in_new, size: 18),
            label: const Text('Live Link'),
          ),
      ],
    );
  }

  Widget _buildTitleDescription(String descriptionText) {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (project['title'] ?? '').toString(),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A2E),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            descriptionText,
            style: const TextStyle(
              fontSize: 18,
              color: Color(0xFF6B7280),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTechStackSection() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.code, color: Color(0xFF5B9FFF), size: 24),
              SizedBox(width: 10),
              Text(
                'Tech Stack',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: List<Widget>.from(
              ((project['tech'] ?? []) as List<dynamic>).map((tech) {
                final techStr = tech.toString();
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getTechColor(techStr),
                    borderRadius: BorderRadius.circular(99999),
                  ),
                  child: Text(
                    techStr,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: _getTechTextColor(techStr),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesSection(List<String> features) {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.stars, color: Color(0xFFFFB800), size: 24),
              SizedBox(width: 10),
              Text(
                'Key Features',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Column(children: features.map((f) => _buildFeatureItem(f)).toList()),
        ],
      ),
    );
  }

  Widget _buildGallerySection(List<String> gallery) {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 255, 255, 255),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.photo_library, color: Color(0xFFFF6B6B), size: 24),
              SizedBox(width: 10),
              Text(
                'Project Gallery',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final cols = w >= 900 ? 4 : (w >= 560 ? 2 : 1);
              final itemWidth = (w - (12 * (cols - 1))) / cols;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: List.generate(gallery.length, (index) {
                  final url = gallery[index];
                  return MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () =>
                          _showGalleryPreviewDialog(context, gallery, index),
                      child: SizedBox(
                        width: itemWidth,
                        child: ResponsiveImage(
                          imageUrl: url,
                          aspectRatio: 16 / 9,
                          maxHeight: 200,
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showGalleryPreviewDialog(
    BuildContext context,
    List<String> gallery,
    int initialIndex,
  ) {
    int currentIndex = initialIndex;
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final url = gallery[currentIndex];
          final isNetwork =
              url.startsWith('http://') || url.startsWith('https://');
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920, maxHeight: 680),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding: const EdgeInsets.all(14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Image ${currentIndex + 1} of ${gallery.length}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        if (gallery.length > 1) ...[
                          IconButton(
                            tooltip: 'Previous',
                            onPressed: currentIndex > 0
                                ? () => setDialogState(() => currentIndex--)
                                : null,
                            icon: const Icon(
                              Icons.chevron_left_rounded,
                              color: Colors.white,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Next',
                            onPressed: currentIndex < gallery.length - 1
                                ? () => setDialogState(() => currentIndex++)
                                : null,
                            icon: const Icon(
                              Icons.chevron_right_rounded,
                              color: Colors.white,
                            ),
                          ),
                        ],
                        IconButton(
                          tooltip: 'Close',
                          onPressed: () => Navigator.of(ctx).pop(),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Flexible(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: InteractiveViewer(
                          minScale: 0.8,
                          maxScale: 4.0,
                          child: isNetwork
                              ? Image.network(url, fit: BoxFit.contain)
                              : Image.asset(url, fit: BoxFit.contain),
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
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 4),
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: project['color'] ?? Colors.blue,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF4B5563),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getTechColor(String tech) {
    switch (tech.toLowerCase()) {
      case 'flutter':
        return const Color(0xFFE3F2FD);
      case 'firebase':
        return const Color(0xFFFFF3E0);
      case 'node.js':
        return const Color(0xFFE8F5E9);
      case 'sqlite':
        return const Color(0xFFFCE4EC);
      case 'rest api':
        return const Color(0xFFE1F5FE);
      default:
        return const Color(0xFFF3E5F5);
    }
  }

  Color _getTechTextColor(String tech) {
    switch (tech.toLowerCase()) {
      case 'flutter':
        return const Color(0xFF1976D2);
      case 'firebase':
        return const Color(0xFFE65100);
      case 'node.js':
        return const Color(0xFF2E7D32);
      case 'sqlite':
        return const Color(0xFFC2185B);
      case 'rest api':
        return const Color(0xFF0277BD);
      default:
        return const Color(0xFF6A1B9A);
    }
  }
}
