import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum UserRole { patient, doctor, admin }

class AppUser {
  AppUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
    Map<String, String>? metadata,
  }) : metadata = metadata ?? const {};

  final String id;
  final String email;
  final String displayName;
  final UserRole role;
  final Map<String, String> metadata;

  String get initials {
    final cleaned = displayName.trim();
    if (cleaned.isEmpty) return '?';
    final parts = cleaned.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    final first = parts.first.isNotEmpty ? parts.first[0] : '';
    final last = parts.last.isNotEmpty ? parts.last[0] : '';
    final combined = (first + last).toUpperCase();
    return combined.isEmpty ? '?' : combined;
  }

  String? get doctorId {
    final value = metadata['doctorId'];
    if (value == null || value.trim().isEmpty) return null;
    return value;
  }
}

class SessionController extends ChangeNotifier {
  SupabaseClient? _client;
  StreamSubscription<AuthState>? _authSubscription;
  bool _initialized = false;
  bool _initializing = false;
  bool _authInFlight = false;
  String? _lastError;
  String? _adminEmail;
  AppUser? _user;

  AppUser? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isDoctor => _user?.role == UserRole.doctor;
  bool get isPatient => _user?.role == UserRole.patient;
  bool get isAdmin => _user?.role == UserRole.admin;
  bool get isReady => _initialized;
  bool get isProcessing => _authInFlight;
  String? get lastError => _lastError;

  void configure({
    required SupabaseClient client,
    String? adminEmail,
  }) {
    _client ??= client;
    _adminEmail ??= adminEmail?.trim().toLowerCase();
    _listenToAuthChanges();
  }

  Future<void> ensureInitialized() async {
    if (_initialized || _initializing) return;
    _initializing = true;
    try {
      final user = _client?.auth.currentUser;
      await _syncUser(user);
      _initialized = true;
    } finally {
      _initializing = false;
    }
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final client = _ensureClient();
    _setAuthState(inFlight: true);
    try {
      final response = await client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'display_name': displayName.trim()},
      );
      final user = response.user;
      if (user == null) {
        throw AuthException('Sign up requires email confirmation. Check your inbox.');
      }
      if (response.session == null) {
        throw AuthException(
          'We sent a verification link to ${email.trim()}. Confirm it, then sign in with the same password.',
        );
      }
      await _upsertProfile(
        userId: user.id,
        email: user.email ?? email,
        displayName: displayName,
        role: UserRole.patient,
      );
      await _syncUser(user);
    } on AuthException catch (error) {
      _setAuthState(error: error.message);
      rethrow;
    } catch (error) {
      _setAuthState(error: error.toString());
      rethrow;
    } finally {
      _setAuthState(inFlight: false);
    }
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final client = _ensureClient();
    _setAuthState(inFlight: true);
    try {
      await client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      await _syncUser(client.auth.currentUser);
    } on AuthException catch (error) {
      _setAuthState(error: error.message);
      rethrow;
    } catch (error) {
      _setAuthState(error: error.toString());
      rethrow;
    } finally {
      _setAuthState(inFlight: false);
    }
  }

  Future<void> signOut() async {
    final client = _ensureClient();
    await client.auth.signOut();
    _user = null;
    notifyListeners();
  }

  SupabaseClient _ensureClient() {
    final client = _client;
    if (client == null) {
      throw StateError('Supabase client not configured on SessionController');
    }
    return client;
  }

  void _listenToAuthChanges() {
    final client = _client;
    if (client == null || _authSubscription != null) return;
    _authSubscription = client.auth.onAuthStateChange.listen((event) {
      _syncUser(event.session?.user);
    });
  }

  Future<void> _syncUser(User? authUser) async {
    final client = _client;
    if (client == null) return;
    if (authUser == null) {
      _user = null;
      notifyListeners();
      return;
    }

    final profile = await _fetchOrCreateProfile(authUser);
    final role = _roleFromProfile(
      profileRole: profile['role'] as String?,
      email: authUser.email,
    );

    _user = AppUser(
      id: authUser.id,
      email: authUser.email ?? '',
      displayName: (profile['display_name'] as String?)?.trim().isNotEmpty == true
          ? (profile['display_name'] as String).trim()
          : (authUser.email ?? 'User'),
      role: role,
      metadata: {
        if (profile['doctor_id'] != null) 'doctorId': '${profile['doctor_id']}'.trim(),
      },
    );
    _lastError = null;
    notifyListeners();
  }

  Future<Map<String, dynamic>> _fetchOrCreateProfile(User authUser) async {
    final client = _ensureClient();
    final existing = await client
        .from('profiles')
        .select('*')
        .eq('id', authUser.id)
        .maybeSingle();

    if (existing != null) return existing;

    final metadata = authUser.userMetadata;
    final fallbackName = (metadata?['display_name'] as String?) ??
        authUser.email ??
        'Patient';
    final payload = {
      'id': authUser.id,
      'email': authUser.email,
      'display_name': fallbackName,
      'role': 'patient',
      'doctor_id': null,
    };
    await client.from('profiles').insert(payload);
    return payload;
  }

  Future<void> _upsertProfile({
    required String userId,
    required String email,
    required String displayName,
    required UserRole role,
  }) async {
    final client = _ensureClient();
    await client.from('profiles').upsert({
      'id': userId,
      'email': email,
      'display_name': displayName,
      'role': _roleToString(role),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  UserRole _roleFromProfile({
    String? profileRole,
    String? email,
  }) {
    final normalized = profileRole?.toLowerCase();
    if (normalized == 'doctor') return UserRole.doctor;
    if (normalized == 'admin') return UserRole.admin;

    final adminEmail = _adminEmail;
    if (adminEmail != null && email != null && email.toLowerCase() == adminEmail) {
      return UserRole.admin;
    }
    return UserRole.patient;
  }

  String _roleToString(UserRole role) {
    switch (role) {
      case UserRole.doctor:
        return 'doctor';
      case UserRole.admin:
        return 'admin';
      case UserRole.patient:
        return 'patient';
    }
  }

  void _setAuthState({bool? inFlight, String? error}) {
    if (inFlight != null) {
      _authInFlight = inFlight;
    }
    _lastError = error;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}

final sessionController = SessionController();

final sessionProvider = ChangeNotifierProvider<SessionController>((ref) {
  ref.onDispose(sessionController.dispose);
  return sessionController;
});
