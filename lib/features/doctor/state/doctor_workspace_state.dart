import 'package:veneers_app/features/doctor/models/doctor_models.dart';

class DoctorWorkspaceState {
  const DoctorWorkspaceState({
    this.patients = const [],
    this.activePatientId,
    this.isSending = false,
  });

  final List<DoctorPatientThread> patients;
  final String? activePatientId;
  final bool isSending;

  DoctorPatientThread? get activeThread {
    if (patients.isEmpty) return null;
    if (activePatientId == null) return patients.first;
    return patients.firstWhere(
      (thread) => thread.patient.id == activePatientId,
      orElse: () => patients.first,
    );
  }

  DoctorWorkspaceState copyWith({
    List<DoctorPatientThread>? patients,
    String? activePatientId,
    bool? isSending,
  }) {
    return DoctorWorkspaceState(
      patients: patients ?? this.patients,
      activePatientId: activePatientId ?? this.activePatientId,
      isSending: isSending ?? this.isSending,
    );
  }
}
