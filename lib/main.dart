import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/env/env.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load .env if present
  try {
    await dotenv.load(fileName: ".env");
  } catch (_) {}

  // Prefer compile-time values, then .env
  final url  = Env.url.isNotEmpty  ? Env.url  : (dotenv.env['SUPABASE_URL'] ?? '');
  final anon = Env.anon.isNotEmpty ? Env.anon : (dotenv.env['SUPABASE_ANON_KEY'] ?? '');

  assert(url.isNotEmpty && anon.isNotEmpty, 'Supabase keys missing');

  await Supabase.initialize(url: url, anonKey: anon);
  runApp(const VeneersApp());
}
