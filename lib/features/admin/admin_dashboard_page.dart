import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:veneers_app/core/widgets/gradient_button.dart';
import 'package:veneers_app/features/auth/session_controller.dart';

class AdminDashboardPage extends ConsumerStatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  ConsumerState<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends ConsumerState<AdminDashboardPage> {
  final _doctorDrafts = <String, String>{};
  final _savingIds = <String>{};
  List<_ProfileRecord> _profiles = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchProfiles();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    if (!session.isAdmin) {
      return const Scaffold(
        body: Center(child: Text('Not authorized')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loading ? null : () => _fetchProfiles(),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              await session.signOut();
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      AppGradientButton(
                        label: 'Retry',
                        onPressed: _fetchProfiles,
                        icon: Icons.refresh,
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => _fetchProfiles(showLoader: false),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _profiles.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final profile = _profiles[index];
                      final doctorDraft = _doctorDrafts[profile.id] ?? profile.doctorId ?? '';
                      final isSaving = _savingIds.contains(profile.id);
                      return _UserManagementCard(
                        profile: profile,
                        doctorDraft: doctorDraft,
                        isSaving: isSaving,
                        onRoleChanged: (role) {
                          if (role == null) return;
                          _updateProfile(
                            profile: profile,
                            role: role,
                            doctorId: role == UserRole.doctor ? doctorDraft : null,
                          );
                        },
                        onDoctorDraftChanged: (value) {
                          setState(() {
                            _doctorDrafts[profile.id] = value;
                          });
                        },
                        onSaveDoctor: () => _updateProfile(
                          profile: profile,
                          doctorId: doctorDraft.trim().isEmpty ? null : doctorDraft.trim(),
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  Future<void> _fetchProfiles({bool showLoader = true}) async {
    setState(() {
      if (showLoader) {
        _loading = true;
      }
      _error = null;
    });
    try {
      final response = await Supabase.instance.client
          .from('profiles')
          .select('*')
          .order('created_at', ascending: false);
      final profiles = (response as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(_ProfileRecord.fromJson)
          .toList(growable: false);
      setState(() {
        _profiles = profiles;
      });
    } catch (error) {
      setState(() {
        _error = 'Unable to load users. Check your Supabase policies.';
      });
    } finally {
      if (showLoader) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Future<void> _updateProfile({
    required _ProfileRecord profile,
    UserRole? role,
    String? doctorId,
  }) async {
    final payload = <String, dynamic>{
      if (role != null) 'role': _roleToString(role),
      'doctor_id': doctorId,
      'updated_at': DateTime.now().toIso8601String(),
    };
    setState(() {
      _savingIds.add(profile.id);
    });
    try {
      await Supabase.instance.client
          .from('profiles')
          .update(payload)
          .eq('id', profile.id);
      setState(() {
        final idx = _profiles.indexWhere((element) => element.id == profile.id);
        if (idx != -1) {
          _profiles = List.of(_profiles)
            ..[idx] = _profiles[idx].copyWith(
              role: role ?? _profiles[idx].role,
              doctorId: payload['doctor_id'] as String?,
            );
        }
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User updated')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Update failed: $error')),
        );
      }
    } finally {
      setState(() {
        _savingIds.remove(profile.id);
      });
    }
  }
}

class _UserManagementCard extends StatelessWidget {
  const _UserManagementCard({
    required this.profile,
    required this.doctorDraft,
    required this.isSaving,
    required this.onRoleChanged,
    required this.onDoctorDraftChanged,
    required this.onSaveDoctor,
  });

  final _ProfileRecord profile;
  final String doctorDraft;
  final bool isSaving;
  final ValueChanged<UserRole?> onRoleChanged;
  final ValueChanged<String> onDoctorDraftChanged;
  final VoidCallback onSaveDoctor;

  @override
  Widget build(BuildContext context) {
    final roleOptions = UserRole.values;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 0,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFF123B70),
                  child: Text(
                    profile.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.displayName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile.email,
                        style: const TextStyle(
                          color: Color(0xFF5B6B88),
                        ),
                      ),
                    ],
                  ),
                ),
                DropdownButton<UserRole>(
                  value: profile.role,
                  underline: const SizedBox.shrink(),
                  icon: const Icon(Icons.expand_more),
                  onChanged: isSaving ? null : onRoleChanged,
                  items: [
                    for (final option in roleOptions)
                      DropdownMenuItem(
                        value: option,
                        child: Text(_roleLabel(option)),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: ValueKey('doctor-${profile.id}'),
              initialValue: doctorDraft,
              enabled: profile.role == UserRole.doctor && !isSaving,
              decoration: InputDecoration(
                labelText: 'Doctor Profile ID (e.g., dr-carter)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                suffixIcon: profile.role == UserRole.doctor
                    ? IconButton(
                        icon: isSaving
                            ? const SizedBox(
                                height: 16,
                                width: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.save_outlined),
                        onPressed: isSaving ? null : onSaveDoctor,
                      )
                    : null,
              ),
              onChanged: onDoctorDraftChanged,
              onFieldSubmitted: (_) => onSaveDoctor(),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _Pill(label: _roleLabel(profile.role)),
                if (profile.createdAt != null)
                  Text(
                    'Joined ${profile.createdAtString}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF8D99AE),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileRecord {
  const _ProfileRecord({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
    required this.doctorId,
    required this.createdAt,
  });

  final String id;
  final String email;
  final String displayName;
  final UserRole role;
  final String? doctorId;
  final DateTime? createdAt;

  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) {
      final segment = parts.first;
      return segment.substring(0, segment.length >= 2 ? 2 : 1).toUpperCase();
    }
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  String get createdAtString {
    if (createdAt == null) return '';
    return '${createdAt!.month}/${createdAt!.day}/${createdAt!.year}';
  }

  _ProfileRecord copyWith({
    UserRole? role,
    String? doctorId,
  }) {
    return _ProfileRecord(
      id: id,
      email: email,
      displayName: displayName,
      role: role ?? this.role,
      doctorId: doctorId,
      createdAt: createdAt,
    );
  }

  static _ProfileRecord fromJson(Map<String, dynamic> json) {
    final roleString = (json['role'] as String?)?.toLowerCase();
    final role = () {
      switch (roleString) {
        case 'doctor':
          return UserRole.doctor;
        case 'admin':
          return UserRole.admin;
        default:
          return UserRole.patient;
      }
    }();
    return _ProfileRecord(
      id: json['id'] as String,
      email: (json['email'] ?? '') as String,
      displayName: (json['display_name'] ?? 'User') as String,
      role: role,
      doctorId: json['doctor_id'] as String?,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'] as String) : null,
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF4FF),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF123B70),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

String _roleLabel(UserRole role) {
  switch (role) {
    case UserRole.admin:
      return 'Admin';
    case UserRole.doctor:
      return 'Doctor';
    case UserRole.patient:
      return 'Patient';
  }
}

String _roleToString(UserRole role) {
  switch (role) {
    case UserRole.admin:
      return 'admin';
    case UserRole.doctor:
      return 'doctor';
    case UserRole.patient:
      return 'patient';
  }
}
