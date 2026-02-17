class DoctorPatientSummary {
  const DoctorPatientSummary({
    required this.id,
    required this.name,
    required this.caseType,
    required this.stage,
    required this.nextVisit,
  });

  final String id;
  final String name;
  final String caseType;
  final String stage;
  final String nextVisit;

  String get initials {
    final cleaned = name.trim();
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

  DoctorPatientSummary copyWith({
    String? id,
    String? name,
    String? caseType,
    String? stage,
    String? nextVisit,
  }) {
    return DoctorPatientSummary(
      id: id ?? this.id,
      name: name ?? this.name,
      caseType: caseType ?? this.caseType,
      stage: stage ?? this.stage,
      nextVisit: nextVisit ?? this.nextVisit,
    );
  }
}

class DoctorMessage {
  const DoctorMessage({
    required this.isDoctor,
    required this.text,
    required this.sentAt,
  });

  final bool isDoctor;
  final String text;
  final DateTime sentAt;

  DoctorMessage copyWith({
    bool? isDoctor,
    String? text,
    DateTime? sentAt,
  }) {
    return DoctorMessage(
      isDoctor: isDoctor ?? this.isDoctor,
      text: text ?? this.text,
      sentAt: sentAt ?? this.sentAt,
    );
  }
}

class DoctorPatientThread {
  const DoctorPatientThread({
    required this.patient,
    required this.messages,
  });

  final DoctorPatientSummary patient;
  final List<DoctorMessage> messages;

  DoctorPatientThread copyWith({
    DoctorPatientSummary? patient,
    List<DoctorMessage>? messages,
  }) {
    return DoctorPatientThread(
      patient: patient ?? this.patient,
      messages: messages ?? this.messages,
    );
  }
}
