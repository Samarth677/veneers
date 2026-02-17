import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:veneers_app/features/doctor/models/doctor_models.dart';
import 'package:veneers_app/features/doctor/state/doctor_workspace_state.dart';

final doctorWorkspaceControllerProvider =
    StateNotifierProvider<DoctorWorkspaceController, DoctorWorkspaceState>(
  (ref) => DoctorWorkspaceController(),
);

class DoctorWorkspaceController extends StateNotifier<DoctorWorkspaceState> {
  DoctorWorkspaceController() : super(const DoctorWorkspaceState());

  Timer? _autoReplyTimer;

  @override
  void dispose() {
    _autoReplyTimer?.cancel();
    super.dispose();
  }

  void loadDoctor(String doctorId) {
    final sample = _buildSampleWorkspace(doctorId);
    state = DoctorWorkspaceState(
      patients: sample,
      activePatientId: sample.isNotEmpty ? sample.first.patient.id : null,
    );
  }

  void clear() {
    _autoReplyTimer?.cancel();
    state = const DoctorWorkspaceState();
  }

  void selectPatient(String patientId) {
    if (state.activePatientId == patientId) return;
    state = state.copyWith(activePatientId: patientId);
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    final activeId = state.activePatientId;
    final thread = state.activeThread;
    if (trimmed.isEmpty || activeId == null || thread == null) return;

    final outgoing = DoctorMessage(
      isDoctor: true,
      text: trimmed,
      sentAt: DateTime.now(),
    );

    final updatedThreads = _mapThreads(
      state.patients,
      (t) => t.patient.id == activeId
          ? t.copyWith(messages: [...t.messages, outgoing])
          : t,
    );

    state = state.copyWith(patients: updatedThreads, isSending: true);

    await Future<void>.delayed(const Duration(milliseconds: 250));
    state = state.copyWith(isSending: false);

    _autoReplyTimer?.cancel();
    _autoReplyTimer = Timer(const Duration(seconds: 1), () {
      final canned = _autoReplyForPatient(activeId);
      if (canned == null) return;
      final reply = DoctorMessage(
        isDoctor: false,
        text: canned,
        sentAt: DateTime.now(),
      );
      state = state.copyWith(
        patients: _mapThreads(
          state.patients,
          (t) => t.patient.id == activeId
              ? t.copyWith(messages: [...t.messages, reply])
              : t,
        ),
      );
    });
  }

  List<DoctorPatientThread> _mapThreads(
    List<DoctorPatientThread> threads,
    DoctorPatientThread Function(DoctorPatientThread) transform,
  ) {
    return threads.map(transform).toList(growable: false);
  }
}

List<DoctorPatientThread> _buildSampleWorkspace(String doctorId) {
  switch (doctorId) {
    case 'dr-carter':
      return _cosmeticFocus();
    case 'dr-ramirez':
      return _implantFocus();
    default:
      return _cosmeticFocus();
  }
}

List<DoctorPatientThread> _cosmeticFocus() {
  return [
    DoctorPatientThread(
      patient: const DoctorPatientSummary(
        id: 'pat-elia',
        name: 'Elia Thompson',
        caseType: '8 Upper Veneers',
        stage: 'Wax-up review',
        nextVisit: 'Prep visit • Nov 14, 10:00 AM',
      ),
      messages: [
        DoctorMessage(
          isDoctor: false,
          text: 'Thank you for the preview mockup. I love the contour on #7 and #10.',
          sentAt: DateTime.now().subtract(const Duration(hours: 18)),
        ),
        DoctorMessage(
          isDoctor: true,
          text: 'Great! I\'ll finalize the incisal edges and have temporaries ready for next week.',
          sentAt: DateTime.now().subtract(const Duration(hours: 16)),
        ),
      ],
    ),
    DoctorPatientThread(
      patient: const DoctorPatientSummary(
        id: 'pat-jalen',
        name: 'Jalen Brooks',
        caseType: 'Smile Trial Veneers',
        stage: 'Temps in place',
        nextVisit: 'Seat appointment • Nov 21, 2:30 PM',
      ),
      messages: [
        DoctorMessage(
          isDoctor: false,
          text: 'Temp veneers feel a little tall on the left side.',
          sentAt: DateTime.now().subtract(const Duration(hours: 30)),
        ),
        DoctorMessage(
          isDoctor: true,
          text: 'That is normal the first couple of days. Chew on the right side and we will finesse the left during the seat.',
          sentAt: DateTime.now().subtract(const Duration(hours: 28)),
        ),
      ],
    ),
    DoctorPatientThread(
      patient: const DoctorPatientSummary(
        id: 'pat-lin',
        name: 'Lin Chen',
        caseType: 'Lower Veneers + Whitening',
        stage: 'Lab fabrication',
        nextVisit: 'Delivery • Dec 5, 9:30 AM',
      ),
      messages: [
        DoctorMessage(
          isDoctor: false,
          text: 'Can I keep using my whitening trays while we wait for the veneers?',
          sentAt: DateTime.now().subtract(const Duration(days: 2, hours: 5)),
        ),
        DoctorMessage(
          isDoctor: true,
          text: 'Yes, every other night is perfect. Bring the trays to your delivery appointment so we can ensure the fit.',
          sentAt: DateTime.now().subtract(const Duration(days: 2, hours: 3)),
        ),
      ],
    ),
  ];
}

List<DoctorPatientThread> _implantFocus() {
  return [
    DoctorPatientThread(
      patient: const DoctorPatientSummary(
        id: 'pat-samira',
        name: 'Samira Patel',
        caseType: 'Hybrid Veneer & Implant',
        stage: 'Surgical healing',
        nextVisit: 'Post-op check • Nov 18, 1:00 PM',
      ),
      messages: [
        DoctorMessage(
          isDoctor: false,
          text: 'Sutures look good today, just a little tender.',
          sentAt: DateTime.now().subtract(const Duration(hours: 8)),
        ),
        DoctorMessage(
          isDoctor: true,
          text: 'That is expected on day three. Keep rinsing with chlorhexidine and stick to soft foods another 48 hours.',
          sentAt: DateTime.now().subtract(const Duration(hours: 7, minutes: 30)),
        ),
      ],
    ),
    DoctorPatientThread(
      patient: const DoctorPatientSummary(
        id: 'pat-micah',
        name: 'Micah Sterling',
        caseType: 'All-on-4 Upper',
        stage: 'Try-in phase',
        nextVisit: 'Prosthetic try-in • Nov 25, 11:15 AM',
      ),
      messages: [
        DoctorMessage(
          isDoctor: false,
          text: 'Excited for the try-in next week! Any prep I should do?',
          sentAt: DateTime.now().subtract(const Duration(days: 1, hours: 4)),
        ),
        DoctorMessage(
          isDoctor: true,
          text: 'Just bring your night guard so we can adjust the bite. We will review speech sounds together during the visit.',
          sentAt: DateTime.now().subtract(const Duration(days: 1, hours: 3, minutes: 20)),
        ),
      ],
    ),
  ];
}

String? _autoReplyForPatient(String patientId) {
  switch (patientId) {
    case 'pat-elia':
      return 'Got it! Thank you for checking in.';
    case 'pat-jalen':
      return 'Thanks, I\'ll keep you posted if anything feels different.';
    case 'pat-lin':
      return 'Perfect, I will bring the trays with me.';
    case 'pat-samira':
      return 'Understood, still following the soft diet.';
    case 'pat-micah':
      return 'Will do! Looking forward to the visit.';
    default:
      return null;
  }
}
