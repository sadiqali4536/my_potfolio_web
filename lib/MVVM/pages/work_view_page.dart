import 'package:flutter/material.dart';
import 'package:code_way/core/controllers/portfolio_controller.dart';
import 'package:code_way/MVVM/sections/works_section.dart';

/// ---------------- Work View All Page ----------------
class WorkViewPage extends StatelessWidget {
  const WorkViewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final projects = PortfolioController.instance.projects
        .map((p) => p.toLegacyMap())
        .toList();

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

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A2E)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'All Works',
          style: TextStyle(
            color: Color(0xFF1A1A2E),
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Container(
          color: Colors.white,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
          child: Column(
            children: [
              Text(
                'Explore all ${projects.length} projects',
                style: const TextStyle(fontSize: 20, color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 40),
              Center(
                child: Wrap(
                  spacing: 24,
                  runSpacing: 24,
                  alignment: WrapAlignment.center,
                  children: projects
                      .map(
                        (project) => WorksCard(
                          project: project,
                          width: cardWidth,
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }
}
