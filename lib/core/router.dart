// lib/core/router.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:veneers_app/features/admin/admin_dashboard_page.dart';
import 'package:veneers_app/features/assistant/assistant_page.dart';
import 'package:veneers_app/features/auth/login_page.dart';
import 'package:veneers_app/features/auth/session_controller.dart';
import 'package:veneers_app/features/consultations/consultations_page.dart';
import 'package:veneers_app/features/doctor/doctor_dashboard_page.dart';
import 'package:veneers_app/features/emergency/emergency_page.dart';
import 'package:veneers_app/features/home/home_page.dart';
import 'package:veneers_app/features/more/more_page.dart';
import 'package:veneers_app/features/pricing/pricing_page.dart';
import 'package:veneers_app/features/second_opinion/second_opinion_page.dart';
import 'package:veneers_app/features/treatment_problems/treatment_problems_page.dart';
import 'package:veneers_app/features/splash/splash_screen.dart';

GoRouter createRouter() {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: sessionController,
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(path: '/home', builder: (_, __) => const HomePage()),
      GoRoute(path: '/pricing', builder: (_, __) => const PricingPage()),
      GoRoute(path: '/emergency', builder: (_, __) => const EmergencyPage()),
      GoRoute(
        path: '/consultations',
        builder: (_, __) => const ConsultationsPage(),
      ),
      GoRoute(
        path: '/second-opinion',
        builder: (_, __) => const SecondOpinionPage(),
      ),
      GoRoute(path: '/assistant', builder: (_, __) => const AssistantPage()),
      GoRoute(
        path: '/treatment-problems',
        builder: (_, __) => const TreatmentProblemsPage(),
      ),
      GoRoute(path: '/more', builder: (_, __) => const MorePage()),
      GoRoute(path: '/doctor', builder: (_, __) => const DoctorDashboardPage()),
      GoRoute(path: '/admin', builder: (_, __) => const AdminDashboardPage()),
    ],
    redirect: (_, state) {
      final user = sessionController.user;
      final loggingIn = state.matchedLocation == '/login';
      final isSplash = state.matchedLocation == '/splash';
      if (user == null) {
        if (loggingIn || isSplash) {
          return null;
        }
        return '/login';
      }

      final isDoctor = user.role == UserRole.doctor;
      final isAdmin = user.role == UserRole.admin;

      if (loggingIn || isSplash) {
        if (isAdmin) return '/admin';
        return isDoctor ? '/doctor' : '/home';
      }

      final location = state.matchedLocation;
      if (isAdmin && !location.startsWith('/admin')) {
        return '/admin';
      }

      if (!isAdmin && location.startsWith('/admin')) {
        return isDoctor ? '/doctor' : '/home';
      }

      final isDoctorRoute = location.startsWith('/doctor');
      final isPatientRoute = location == '/login' ||
          location.startsWith('/home') ||
          location.startsWith('/consultations') ||
          location.startsWith('/second-opinion') ||
          location.startsWith('/pricing') ||
          location.startsWith('/assistant') ||
          location.startsWith('/treatment-problems') ||
          location.startsWith('/more') ||
          location.startsWith('/emergency');

      if (isDoctor && isPatientRoute && !location.startsWith('/assistant')) {
        return '/doctor';
      }

      if (!isDoctor && isDoctorRoute) {
        return '/home';
      }

      return null;
    },
    errorBuilder: (_, __) =>
        const Scaffold(body: Center(child: Text('Route not found'))),
  );
}
