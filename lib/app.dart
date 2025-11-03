// lib/app.dart
import 'package:flutter/material.dart';
import 'package:veneers_app/core/theme.dart';
import 'package:veneers_app/core/router.dart';

class VeneersApp extends StatelessWidget {
  const VeneersApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '1-800-VENEERS',
      theme: appTheme(),
      routerConfig: router,
    );
  }
}
