import 'package:flutter/material.dart';
import 'package:veneers_app/core/widgets/gradient_button.dart';
import 'package:veneers_app/data/services/triage_repo.dart';

class EmergencyPage extends StatefulWidget {
  const EmergencyPage({super.key});
  @override
  State<EmergencyPage> createState() => _EmergencyPageState();
}

class _EmergencyPageState extends State<EmergencyPage> {
  final _repo = TriageRepo();

  bool breathing = false;
  bool swelling = false;
  bool fever = false;
  bool severePain = false;
  bool brokenTooth = false;
  bool comorbidity = false;

  Map<String, dynamic>? _res;
  bool _busy = false;

  // helper for checkbox rows
  Widget _chk(String label, bool value, ValueChanged<bool?> onChanged) {
    return CheckboxListTile(
      title: Text(label),
      value: value,
      onChanged: onChanged,
      controlAffinity: ListTileControlAffinity.leading,
      dense: true,
      contentPadding: EdgeInsets.zero,
    );
  }

  Future<void> _triage() async {
    setState(() {
      _busy = true;
      _res = null;
    });
    try {
      final res = await _repo.triage(
        breathing: breathing,
        swelling: swelling,
        fever: fever,
        severePain: severePain,
        brokenTooth: brokenTooth,
        comorbidity: comorbidity,
      );
      setState(() => _res = res);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dental Emergency')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Answer the questions to assess urgency:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            _chk('Difficulty breathing / swallowing / opening mouth', breathing,
                    (v) => setState(() => breathing = v ?? false)),
            _chk('Face or neck swelling', swelling,
                    (v) => setState(() => swelling = v ?? false)),
            _chk('Fever / chills / feel unwell', fever,
                    (v) => setState(() => fever = v ?? false)),
            _chk('Severe dental/jaw pain', severePain,
                    (v) => setState(() => severePain = v ?? false)),
            _chk('Broken/avulsed tooth or significant trauma', brokenTooth,
                    (v) => setState(() => brokenTooth = v ?? false)),
            _chk('Comorbidities: heart disease / diabetes / immune issues',
                comorbidity, (v) => setState(() => comorbidity = v ?? false)),

        const SizedBox(height: 12),
        AppGradientButton(
          label: _busy ? 'Evaluating…' : 'Start Emergency Triage',
          onPressed: _busy ? null : _triage,
          icon: Icons.favorite_rounded,
          isLoading: _busy,
        ),

            const SizedBox(height: 12),
            if (_res != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Triage level: ${_res!['level']}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(_res!['advice'] as String),
                      const SizedBox(height: 12),
                      const Text(
                        'If you have trouble breathing, swallowing, or chest pain, go to the ER or call 911 now.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
