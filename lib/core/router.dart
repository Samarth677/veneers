// lib/core/router.dart
import 'package:go_router/go_router.dart';
import 'package:veneers_app/features/home/home_page.dart';
import 'package:veneers_app/features/pricing/pricing_page.dart';
import 'package:veneers_app/features/emergency/emergency_page.dart';
import 'package:veneers_app/features/consultations/consultations_page.dart';
import 'package:veneers_app/features/second_opinion/second_opinion_page.dart';
import 'package:veneers_app/features/assistant/assistant_page.dart';
import 'package:veneers_app/features/treatment_problems/treatment_problems_page.dart';
import 'package:flutter/material.dart';

final router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, __) => const HomePage()),
    GoRoute(path: '/pricing', builder: (_, __) => const PricingPage()),
    GoRoute(path: '/emergency', builder: (_, __) => const EmergencyPage()),
    GoRoute(path: '/consultations', builder: (_, __) => const ConsultationsPage()),
    GoRoute(path: '/second-opinion', builder: (_, __) => const SecondOpinionPage()),
    GoRoute(path: '/assistant', builder: (_, __) => const AssistantPage()),
    GoRoute(path: '/treatment-problems', builder: (_, __) => const TreatmentProblemsPage()),
  ],
  errorBuilder: (_, __) => const Scaffold(
    body: Center(child: Text('Route not found')),
  ),
);
