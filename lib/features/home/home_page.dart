// lib/features/home/home_page.dart
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:veneers_app/core/theme.dart';
import 'package:veneers_app/core/widgets/gradient_button.dart';
import 'package:veneers_app/core/widgets/mascot_avatar.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              ignoring: true,
              child: Opacity(
                opacity: 0.5,
                child: Lottie.asset(
                  'assets/lottie/floating_teeth.json',
                  fit: BoxFit.cover,
                  repeat: true,
                ),
              ),
            ),
          ),
          const _HomeContent(),
        ],
      ),
      bottomNavigationBar: const _BottomNavigation(),
    );
  }
}

class _EmergencyCTA extends StatelessWidget {
  final LinearGradient gradient;
  final VoidCallback onStart;
  const _EmergencyCTA({required this.gradient, required this.onStart});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: gradient.colors.last.withOpacity(0.35),
            offset: const Offset(0, 22),
            blurRadius: 38,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('🚨', style: TextStyle(fontSize: 32)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hey friend, need urgent comfort?',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 20,
                            ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Tap for instant triage, calm breathing tips, and the fastest referral in your area.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            AppGradientButton(
              label: 'Start Emergency Triage Now',
              onPressed: onStart,
              icon: Icons.favorite_rounded,
              gradient: const LinearGradient(
                colors: [Color(0xFFFFF1EB), Color(0xFFFFD1DA)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final maxWidth = size.width > 768 ? 520.0 : size.width;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
        child: Align(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _Header(),
                const SizedBox(height: 28),
                const _WelcomeCard(),
                const SizedBox(height: 28),
                Builder(
                  builder: (context) {
                    final danger = DangerColors.of(context);
                    return _EmergencyCTA(
                      gradient: danger.alertGradient,
                      onStart: () => context.go('/emergency'),
                    );
                  },
                ),
                const SizedBox(height: 24),
                const _CareCallout(),
                const SizedBox(height: 24),
                _ActionButton(
                  label: 'Start Your Smile Consultation',
                  icon: Icons.auto_awesome_outlined,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF9BE7FF), Color(0xFF6C63FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  onTap: () => context.go('/consultations'),
                ),
                const SizedBox(height: 14),
                _ActionButton(
                  label: 'Second Opinion Service',
                  icon: Icons.assignment_turned_in_outlined,
                  gradient: const LinearGradient(
                    colors: [Color(0xFFB9F2E5), Color(0xFF81D8D0)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  onTap: () => context.go('/second-opinion'),
                ),
                const SizedBox(height: 14),
                _ActionButton(
                  label: 'Compare Treatment Costs',
                  icon: Icons.stacked_bar_chart_outlined,
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFE7C7), Color(0xFFF9A8D4)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  onTap: () => context.go('/pricing'),
                ),
                const SizedBox(height: 14),
                _ActionButton(
                  label: 'Calculate Pricing by ZIP Code',
                  icon: Icons.location_on_outlined,
                  gradient: const LinearGradient(
                    colors: [Color(0xFFDCFCE7), Color(0xFFA5F3FC)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  onTap: () => context.go('/pricing'),
                ),
                const SizedBox(height: 14),
                _ActionButton(
                  label: 'AI Assistant',
                  icon: Icons.smart_toy_outlined,
                  gradient: const LinearGradient(
                    colors: [Color(0xFFB3C8FF), Color(0xFF6C63FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  onTap: () => context.go('/assistant'),
                ),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.4),
            boxShadow: const [
              BoxShadow(
                color: Color(0x55FFFFFF),
                blurRadius: 24,
                offset: Offset(-10, -10),
              ),
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 32,
                offset: Offset(12, 18),
              ),
            ],
          ),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: MascotAvatar(winkProgress: 0, size: 150),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Hey, Sunshine!',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Let’s craft your dream veneer journey together.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF5F6A8E),
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.mintLavender,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            offset: Offset(0, 18),
            blurRadius: 38,
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Meet Lumi, your AI tooth bestie',
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 24,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'We blend dental science and Gen Z vibes to coach you through veneers, whitening, and more.',
            style: textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF4A4A4A),
              fontSize: 15,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          AppGradientButton(
            label: 'Chat with Lumi now',
            icon: Icons.chat_bubble_outline_rounded,
            onPressed: () => context.go('/assistant'),
            gradient: const LinearGradient(
              colors: [Color(0xFF67E8F9), Color(0xFF6C63FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ],
      ),
    );
  }
}

class _CareCallout extends StatelessWidget {
  const _CareCallout();

  @override
  Widget build(BuildContext context) {
    return _CalloutCard(
      gradient: const LinearGradient(
        colors: [Color(0xFFFFF2E0), Color(0xFFFFE5C4)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
      icon: Icons.health_and_safety_rounded,
      title: 'Treatment Delays or Problems?',
      subtitle: 'Get help with ongoing dental work complications',
      buttonText: 'Upload Records & Get Help',
      onTap: () => context.go('/treatment-problems'),
      buttonColor: const Color(0xFFFF8B3D),
      textColor: const Color(0xFF7A4B19),
    );
  }
}

class _CalloutCard extends StatelessWidget {
  final LinearGradient gradient;
  final IconData icon;
  final String title;
  final String subtitle;
  final String buttonText;
  final VoidCallback onTap;
  final Color buttonColor;
  final Color textColor;

  const _CalloutCard({
    required this.gradient,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.buttonText,
    required this.onTap,
    required this.buttonColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x19000000),
            offset: Offset(0, 10),
            blurRadius: 20,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: textColor, size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: textColor.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: 20),
            AppGradientButton(
              label: buttonText,
              onPressed: onTap,
              icon: Icons.arrow_forward_rounded,
              gradient: LinearGradient(
                colors: [buttonColor, buttonColor.withOpacity(0.8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final LinearGradient gradient;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppGradientButton(
      label: label,
      icon: icon,
      gradient: gradient,
      onPressed: onTap,
    );
  }
}

class _BottomNavigation extends StatelessWidget {
  const _BottomNavigation();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.35),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.white.withOpacity(0.5)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 24,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _NavItem(
                  label: 'Home',
                  icon: Icons.home,
                  isActive: true,
                  onTap: () => context.go('/home'),
                ),
                _NavItem(
                  label: 'Consult',
                  icon: Icons.medical_information,
                  onTap: () => context.go('/consultations'),
                ),
                _NavItem(
                  label: 'Opinion',
                  icon: Icons.assignment_outlined,
                  onTap: () => context.go('/second-opinion'),
                ),
                _NavItem(
                  label: 'More',
                  icon: Icons.more_horiz,
                  onTap: () => context.go('/more'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback? onTap;
  const _NavItem({
    required this.label,
    required this.icon,
    this.isActive = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = isActive ? colorScheme.primary : const Color(0xFF8D99AE);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color:
                    isActive ? Colors.white.withOpacity(0.9) : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: color,
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
