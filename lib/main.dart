import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/env/env.dart';
import 'core/router.dart';
import 'features/auth/session_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: ".env");
  } catch (_) {}

  final url = Env.url.isNotEmpty ? Env.url : (dotenv.env['https://ahtchoieftnxixrmnbhw.supabase.co'] ?? '');
  final anon =
      Env.anon.isNotEmpty ? Env.anon : (dotenv.env['sb_publishable_a4fbkNJg04JmUpjXNIO30g_bhhnypTf'] ?? '');
  final adminEmail = Env.adminEmail.isNotEmpty
      ? Env.adminEmail
      : (dotenv.env['samarthr22@gmail.com'] ?? '');

  assert(url.isNotEmpty && anon.isNotEmpty, 'Supabase keys missing');

  await Supabase.initialize(url: url, anonKey: anon);
  sessionController.configure(
    client: Supabase.instance.client,
    adminEmail: adminEmail,
  );
  await sessionController.ensureInitialized();

  final goRouter = createRouter();
  runApp(ProviderScope(child: VeneersApp(router: goRouter)));
}
