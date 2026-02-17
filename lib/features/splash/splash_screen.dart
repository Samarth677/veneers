import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:veneers_app/core/theme.dart';
import 'package:veneers_app/core/widgets/mascot_avatar.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;
  late final AnimationController _winkController;
  late final Animation<double> _winkAnimation;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _fadeController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
    _fadeAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut);
    _fadeController.forward();

    _winkController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _winkAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween(0), weight: 25),
      TweenSequenceItem(
        tween:
            Tween(begin: 0.0, end: 1.0).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 35,
      ),
      TweenSequenceItem(
        tween:
            Tween(begin: 1.0, end: 0.0).chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 40,
      ),
    ]).animate(_winkController);

    Future.delayed(const Duration(milliseconds: 450), () {
      if (mounted) _winkController.forward();
    });

    _timer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        context.go('/login');
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fadeController.dispose();
    _winkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: AppGradients.background,
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.35),
                    borderRadius: BorderRadius.circular(36),
                    border: Border.all(color: Colors.white.withOpacity(0.5)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x4D91A7FF),
                        blurRadius: 30,
                        offset: Offset(0, 30),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedBuilder(
                        animation: _winkAnimation,
                        builder: (context, child) {
                          return MascotAvatar(
                            winkProgress: _winkAnimation.value,
                            size: 200,
                          );
                        },
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'Your AI Dental Assistant',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: const Color(0xFF5A678A),
                              letterSpacing: 0.6,
                            ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Warming up a brighter smile for you...',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF8FA0C4),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
