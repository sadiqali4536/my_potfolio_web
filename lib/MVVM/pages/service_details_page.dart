import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ---------------- Service Details Page ----------------
class ServiceDetailsPage extends StatelessWidget {
  final Map<String, dynamic> service;

  const ServiceDetailsPage({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final features = (service['features'] ?? []) as List<dynamic>;
    final String iconUrl = (service['iconUrl'] ?? '').toString();
    final String fullDesc = (service['fullDescription'] ?? '').toString();
    final String description = fullDesc.isNotEmpty
        ? fullDesc
        : (service['description'] ?? '').toString();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A2E)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          service['title'] ?? 'Service Details',
          style: GoogleFonts.poppins(
            color: const Color(0xFF1A1A2E),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: width < 600 ? 20 : (width < 1024 ? 40 : 80),
            vertical: 40,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Service Header Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(40),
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
                  children: [
                    // Icon
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: service['bgColor'] ?? Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: iconUrl.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Image.network(
                                iconUrl,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => Icon(
                                  service['icon'] ?? Icons.star,
                                  color: service['iconColor'] ?? Colors.blue,
                                  size: 50,
                                ),
                              ),
                            )
                          : Icon(
                              service['icon'] ?? Icons.star,
                              color: service['iconColor'] ?? Colors.blue,
                              size: 50,
                            ),
                    ),
                    const SizedBox(height: 24),
                    // Title
                    Text(
                      service['title'] ?? '',
                      style: GoogleFonts.poppins(
                        fontSize: width < 600 ? 28 : 36,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1A1A2E),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    // Description
                    Text(
                      description,
                      style: GoogleFonts.poppins(
                        fontSize: width < 600 ? 16 : 18,
                        color: const Color(0xFF6B7280),
                        height: 1.6,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Features Section
              if (features.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(40),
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
                      Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: service['iconColor'] ?? Colors.blue,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Capabilities & Deliverables',
                            style: GoogleFonts.poppins(
                              fontSize: width < 600 ? 22 : 28,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1A1A2E),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      // Features Grid
                      _buildFeaturesGrid(features, width),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturesGrid(List<dynamic> features, double width) {
    int columns = width < 600 ? 1 : 2;

    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = columns == 1
            ? constraints.maxWidth
            : (constraints.maxWidth - 20) / columns;

        return Wrap(
          spacing: 20,
          runSpacing: 20,
          children: features.map((feature) {
            return SizedBox(
              width: itemWidth,
              child: _buildFeatureItem(feature.toString()),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildFeatureItem(String feature) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:
            (service['bgColor'] as Color?)?.withOpacity(0.3) ??
            Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              (service['iconColor'] as Color?)?.withOpacity(0.2) ??
              Colors.blue.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle_outline,
            color: service['iconColor'] ?? Colors.blue,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              feature,
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: const Color(0xFF1A1A2E),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
