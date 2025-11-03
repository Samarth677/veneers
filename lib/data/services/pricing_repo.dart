class PricingRepo {
  // Mock metro multipliers and base ranges by treatment.
  static const _metroMult = <String, double>{
    'NYC': 1.35,
    'LA': 1.25,
    'Chicago': 1.15,
    'Phoenix': 0.85,
    'Dallas': 0.95,
    'Default': 1.00,
  };

  static const _base = <String, List<int>>{
    // min, max in USD; implants min honored at 800
    'Dental Implant': [800, 3500],
    'Veneer': [300, 1500],
    'All-on-4': [7000, 40000], // per arch
    'Root Canal': [400, 1500],
    'Crown': [700, 2500],
    'Whitening': [150, 800],
  };

  String _metroFromZip(String zip) {
    if (zip.isEmpty) return 'Default';
    final z = int.tryParse(zip) ?? 0;
    if (z >= 10000 && z < 15000) return 'NYC';
    if (z >= 90000 && z < 97000) return 'LA';
    if (z >= 60000 && z < 63000) return 'Chicago';
    if (z >= 85000 && z < 86000) return 'Phoenix';
    if (z >= 75000 && z < 77000) return 'Dallas';
    return 'Default';
  }

  Future<Map<String, dynamic>> estimate(String zip, String treatment) async {
    final metro = _metroFromZip(zip);
    final mult = _metroMult[metro] ?? 1.0;
    final base = _base[treatment] ?? _base['Dental Implant']!;
    final min = (base[0] * mult).round();
    final max = (base[1] * mult).round();
    return {'metro': metro, 'mult': mult, 'min': min, 'max': max};
    // Banner on UI already explains the lower bound may reflect
    // international settings or training facilities.
  }
}
