// Simple policy-based triage engine.
// Returns: { level: 'RED'|'YELLOW'|'GREEN', advice: String }
class TriageRepo {
  Future<Map<String, dynamic>> triage({
    required bool breathing,
    required bool swelling,
    required bool fever,
    required bool severePain,
    required bool brokenTooth,
    required bool comorbidity,
  }) async {
    // Base rules
    String level;
    if (breathing) {
      level = 'RED';
    } else if (swelling && (fever || severePain)) {
      level = 'RED';
    } else if (severePain || swelling || brokenTooth || fever) {
      level = 'YELLOW';
    } else {
      level = 'GREEN';
    }

    // Comorbidity escalates one level
    if (comorbidity) {
      if (level == 'YELLOW') level = 'RED';
      if (level == 'GREEN') level = 'YELLOW';
    }

    final advice = switch (level) {
      'RED' =>
      'Potential emergency. Go to the ER or call 911 now. If available, we will also route you to the on-call dentist.',
      'YELLOW' =>
      'Urgent same-day care recommended. We can arrange a same-day appointment or have the on-call dentist contact you.',
      _ =>
      'Non-urgent. Book the next available appointment or start an online consultation.',
    };

    return {
      'level': level,
      'advice': advice,
    };
  }
}

