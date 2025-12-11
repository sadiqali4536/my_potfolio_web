import 'package:flutter/material.dart';

/// ---------------- Works Model ----------------
class WorksModel {
  final String title;
  final String description;
  final String image;
  final Color color;
  final List<String> tech;
  final List<String> features;
  final List<String> gallery;

  const WorksModel({
    required this.title,
    required this.description,
    required this.image,
    required this.color,
    required this.tech,
    required this.features,
    required this.gallery,
  });

  // Convert to Map for backward compatibility
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'image': image,
      'color': color,
      'tech': tech,
      'features': features,
      'gallery': gallery,
    };
  }
}

/// ---------------- Static Works Data ----------------
class WorksData {
  static final List<WorksModel> project = [
    // WorksModel(
    //   title: 'EDBEBO',
    //   description: 'A full-featured e-learning application ',
    //   image: 'assets/images/Splash Screen.jpg',
    //   color: const Color(0xFF0066CC),
    //   tech: ['Flutter', 'Firebase', 'REST API', 'SQLite'],
    //   features: [
    //     'User authentication with email and social login',
    //     'Real-time product search and filtering',
    //     'Shopping cart with wishlist functionality',
    //     'Secure payment gateway integration',
    //     'Order tracking and history',
    //     'Push notifications for offers and updates',
    //     'Multi-language support',
    //   ],
    //   gallery: [
    //     'assets/images/4239758.jpg',
    //     'assets/images/4239758.jpg',
    //     'assets/images/4239758.jpg',
    //     'assets/images/4239758.jpg',
    //   ],
    // ),
    // WorksModel(
    //   title: 'Fitness Tracking App',
    //   description:
    //       'A comprehensive fitness tracking application with workout plans, calorie counter, and progress analytics.',
    //   image: 'assets/images/4239758.jpg',
    //   color: const Color(0xFFFF6B6B),
    //   tech: ['Flutter', 'Firebase', 'Node.js'],
    //   features: [
    //     'Personalized workout plans and routines',
    //     'Calorie and nutrition tracking',
    //     'Activity and step counter integration',
    //     'Progress charts and statistics',
    //     'Goal setting and achievements',
    //     'Social sharing and challenges',
    //     'Wearable device integration',
    //   ],
    //   gallery: [
    //     '<a href="https://www.freepik.com/free-vector/banking-app-interface_9158980.htm">Image by freepik</a>',
    //     'https://via.placeholder.com/400x300/FF6B6B/FFFFFF?text=Workout',
    //     'https://via.placeholder.com/400x300/FF6B6B/FFFFFF?text=Progress',
    //   ],
    // ),
    // WorksModel(
    //   title: 'Restaurant Management System',
    //   description:
    //       'A complete restaurant management solution with table booking, menu management, and order processing.',
    //   image:
    //       'https://via.placeholder.com/600x400/4CAF50/FFFFFF?text=Restaurant+App',
    //   color: const Color(0xFF4CAF50),
    //   tech: ['Flutter', 'Firebase', 'REST API'],
    //   features: [
    //     'Table reservation and management',
    //     'Digital menu with categories and filters',
    //     'Online ordering and delivery tracking',
    //     'Kitchen display system integration',
    //     'Payment processing and billing',
    //     'Customer feedback and ratings',
    //     'Inventory management',
    //   ],
    //   gallery: [
    //     'https://via.placeholder.com/400x300/4CAF50/FFFFFF?text=Menu',
    //     'https://via.placeholder.com/400x300/4CAF50/FFFFFF?text=Booking',
    //     'https://via.placeholder.com/400x300/4CAF50/FFFFFF?text=Orders',
    //   ],
    // ),
    // WorksModel(
    //   title: 'Real Estate Property App',
    //   description:
    //       'A modern property listing and search application with virtual tours, mortgage calculator, and agent messaging.',
    //   image:
    //       'https://via.placeholder.com/600x400/9C27B0/FFFFFF?text=Real+Estate',
    //   color: const Color(0xFF9C27B0),
    //   tech: ['Flutter', 'Firebase', 'SQLite'],
    //   features: [
    //     'Advanced property search with filters',
    //     'Interactive map view with location pins',
    //     'Virtual property tours and photo galleries',
    //     'Mortgage and EMI calculator',
    //     'Saved searches and favorite properties',
    //     'Direct messaging with agents',
    //     'Property comparison feature',
    //   ],
    //   gallery: [
    //     'https://via.placeholder.com/400x300/9C27B0/FFFFFF?text=Search',
    //     'https://via.placeholder.com/400x300/9C27B0/FFFFFF?text=Property+Details',
    //     'https://via.placeholder.com/400x300/9C27B0/FFFFFF?text=Map+View',
    //   ],
    // ),
    // WorksModel(
    //   title: 'Educational Learning Platform',
    //   description:
    //       'An interactive learning management system with courses, quizzes, live classes, and progress tracking.',
    //   image:
    //       'https://via.placeholder.com/600x400/FF9800/FFFFFF?text=Learning+Platform',
    //   color: const Color(0xFFFF9800),
    //   tech: ['Flutter', 'Firebase', 'Node.js', 'REST API'],
    //   features: [
    //     'Course catalog with video lectures',
    //     'Interactive quizzes and assessments',
    //     'Live class scheduling and video calls',
    //     'Progress tracking and certificates',
    //     'Discussion forums and Q&A',
    //     'Downloadable study materials',
    //     'Gamification with badges and leaderboards',
    //   ],
    //   gallery: [
    //     'https://via.placeholder.com/400x300/FF9800/FFFFFF?text=Courses',
    //     'https://via.placeholder.com/400x300/FF9800/FFFFFF?text=Video+Lecture',
    //     'https://via.placeholder.com/400x300/FF9800/FFFFFF?text=Quiz',
    //     'https://via.placeholder.com/400x300/FF9800/FFFFFF?text=Progress',
    //   ],
    // ),
    // WorksModel(
    //   title: 'Task Management & Team Collaboration',
    //   description:
    //       'A powerful project management tool with task tracking, team collaboration, and productivity analytics.',
    //   image:
    //       'https://via.placeholder.com/600x400/2196F3/FFFFFF?text=Task+Manager',
    //   color: const Color(0xFF2196F3),
    //   tech: ['Flutter', 'Firebase', 'REST API'],
    //   features: [
    //     'Project and task board with Kanban view',
    //     'Team member assignment and roles',
    //     'File sharing and document management',
    //     'Time tracking and reporting',
    //     'Calendar integration and reminders',
    //     'Real-time collaboration and chat',
    //     'Productivity analytics and insights',
    //   ],
    //   gallery: [
    //     'https://via.placeholder.com/400x300/2196F3/FFFFFF?text=Dashboard',
    //     'https://via.placeholder.com/400x300/2196F3/FFFFFF?text=Kanban+Board',
    //     'https://via.placeholder.com/400x300/2196F3/FFFFFF?text=Analytics',
    //   ],
    // ),
    // WorksModel(
    //   title: 'Healthcare Appointment Booking',
    //   description:
    //       'A comprehensive healthcare app for booking doctor appointments, medical records, and telemedicine consultations.',
    //   image:
    //       'https://via.placeholder.com/600x400/00BCD4/FFFFFF?text=Healthcare+App',
    //   color: const Color(0xFF00BCD4),
    //   tech: ['Flutter', 'Firebase', 'Node.js'],
    //   features: [
    //     'Doctor search by specialty and location',
    //     'Online appointment booking and management',
    //     'Telemedicine video consultations',
    //     'Digital medical records and prescriptions',
    //     'Medicine reminder and refill alerts',
    //     'Lab test booking and report access',
    //     'Health tips and wellness articles',
    //   ],
    //   gallery: [
    //     'https://via.placeholder.com/400x300/00BCD4/FFFFFF?text=Find+Doctors',
    //     'https://via.placeholder.com/400x300/00BCD4/FFFFFF?text=Appointments',
    //     'https://via.placeholder.com/400x300/00BCD4/FFFFFF?text=Video+Call',
    //   ],
    // ),
    // WorksModel(
    //   title: 'Travel & Hotel Booking Platform',
    //   description:
    //       'A complete travel booking solution with flight search, hotel reservations, and trip planning features.',
    //   image:
    //       'https://via.placeholder.com/600x400/E91E63/FFFFFF?text=Travel+App',
    //   color: const Color(0xFFE91E63),
    //   tech: ['Flutter', 'REST API', 'SQLite'],
    //   features: [
    //     'Flight search and booking engine',
    //     'Hotel reservations with filters and reviews',
    //     'Trip itinerary planning and management',
    //     'Local attraction recommendations',
    //     'Currency converter and travel guides',
    //     'Booking history and e-tickets',
    //     'Multi-destination trip planning',
    //   ],
    //   gallery: [
    //     'https://via.placeholder.com/400x300/E91E63/FFFFFF?text=Search',
    //     'https://via.placeholder.com/400x300/E91E63/FFFFFF?text=Hotels',
    //     'https://via.placeholder.com/400x300/E91E63/FFFFFF?text=Itinerary',
    //   ],
    // ),
  ];

  // Get all projects as maps for backward compatibility
  static List<Map<String, dynamic>> get projectMaps {
    return project.map((p) => p.toMap()).toList();
  }

  // Filter projects by technology
  static List<WorksModel> getProjectsByTech(String technology) {
    return project
        .where(
          (p) => p.tech.any((t) => t.toLowerCase() == technology.toLowerCase()),
        )
        .toList();
  }

  // Get project by index
  static WorksModel? getProjectByIndex(int index) {
    if (index >= 0 && index < project.length) {
      return project[index];
    }
    return null;
  }

  // Get project by title
  static WorksModel? getProjectByTitle(String title) {
    try {
      return project.firstWhere(
        (p) => p.title.toLowerCase() == title.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }
}
