// lib/app.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:veneers_app/core/theme.dart';

class VeneersApp extends StatelessWidget {
  const VeneersApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '1-800-VENEERS',
      theme: appTheme(),
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return DecoratedBox(
          decoration: const BoxDecoration(
            gradient: AppGradients.background,
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
