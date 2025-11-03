// lib/features/home/home_page.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:veneers_app/core/theme.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final danger = DangerColors.of(context).danger;

    return Scaffold(
      appBar: AppBar(title: const Text('1-800-VENEERS')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _EmergencyCTA(
            color: danger,
            onStart: () => context.go('/emergency'),
          ),
          const SizedBox(height: 12),
          _NavButton(label: 'Treatment Problems',
              onTap: () => context.go('/treatment-problems')),
          _NavButton(label: 'Consultations',
              onTap: () => context.go('/consultations')),
          _NavButton(label: 'Second Opinion',
              onTap: () => context.go('/second-opinion')),
          _NavButton(label: 'Compare Treatment Costs',
              onTap: () => context.go('/pricing')),
          _NavButton(label: 'Calculate Pricing by ZIP Code',
              onTap: () => context.go('/pricing')),
          _NavButton(label: 'AI Assistant',
              onTap: () => context.go('/assistant')),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _NavButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Center(child: Text(label)),
        onTap: onTap,
      ),
    );
  }
}

class _EmergencyCTA extends StatelessWidget {
  final Color color;
  final VoidCallback onStart;
  const _EmergencyCTA({required this.color, required this.onStart});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withAlpha((0.85 * 255).round())],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('DENTAL EMERGENCY?',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: Colors.white,
                )),
            const SizedBox(height: 4),
            const Text(
              '24/7 Triage • Immediate Referral • Life-saving Assessment',
              style: TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: onStart,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black87,
              ),
              child: const Text('Start Emergency Triage Now'),
            ),
          ],
        ),
      ),
    );
  }
}
