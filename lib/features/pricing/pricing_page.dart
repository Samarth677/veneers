import 'package:flutter/material.dart';
import 'package:veneers_app/core/widgets/gradient_button.dart';
import 'package:veneers_app/data/services/pricing_repo.dart';

class PricingPage extends StatefulWidget {
  const PricingPage({super.key});
  @override
  State<PricingPage> createState() => _PricingPageState();
}

class _PricingPageState extends State<PricingPage> {
  final _zip = TextEditingController();
  final _repo = PricingRepo();

  String _treatment = 'Dental Implant';
  Map<String, dynamic>? _result;
  bool _busy = false;

  @override
  void dispose() {
    _zip.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final zip = _zip.text.trim();
    if (zip.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid ZIP')),
      );
      return;
    }
    setState(() { _busy = true; _result = null; });
    try {
      final res = await _repo.estimate(zip, _treatment);
      setState(() => _result = res);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pricing by ZIP')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: ListView(
          children: [
            TextField(
              controller: _zip,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'ZIP code',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _treatment,
              decoration: const InputDecoration(
                labelText: 'Treatment',
                border: OutlineInputBorder(),
              ),
              items: const [
                'Dental Implant', 'Veneer', 'All-on-4', 'Root Canal', 'Crown', 'Whitening'
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _treatment = v!),
            ),
            const SizedBox(height: 16),
            AppGradientButton(
              label: _busy ? 'Calculating…' : 'See Pricing',
              onPressed: _busy ? null : _run,
              icon: Icons.trending_up,
              isLoading: _busy,
            ),
            const SizedBox(height: 20),
            if (_result != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Metro: ${_result!['metro']}  ×${_result!['mult']}'),
                    const SizedBox(height: 8),
                    Text('Estimated range: \$${_result!['min']} – \$${_result!['max']}'),
                    const SizedBox(height: 8),
                    const Text(
                        'Note: The lowest prices reflect international settings with top quality providers or training facilities.'
                    ),
                  ]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
