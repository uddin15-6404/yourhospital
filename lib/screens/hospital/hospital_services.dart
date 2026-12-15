import 'package:flutter/material.dart';

import '../../widgets/opd_service_search_results_dialog.dart';

/// Sample hospital services for design work: (name, department, id, type, date).
const List<OpdServiceItem> sampleServices = [
  ('Nursing Charge', 'Nursing', 'SV-101', 'Service', 'Jan 01, 2026'),
  ('Operation Theatre', 'Surgery', 'SV-205', 'Service', 'Jan 01, 2026'),
  ('Oxygen Support', 'ICU', 'SV-301', 'Service', 'Jan 01, 2026'),
  ('Dressing', 'Surgery', 'SV-302', 'Service', 'Jan 01, 2026'),
  ('Doctor Visit', 'Medicine', 'SV-303', 'Service', 'Jan 01, 2026'),
  ('ECG', 'Cardiology', 'SV-304', 'Service', 'Jan 01, 2026'),
  ('Nebulization', 'Nursing', 'SV-305', 'Service', 'Jan 01, 2026'),
];

const Map<String, double> sampleServiceCharges = {
  'SV-101': 500,
  'SV-205': 1500,
  'SV-301': 800,
  'SV-302': 300,
  'SV-303': 700,
  'SV-304': 400,
  'SV-305': 200,
};

/// Service search popup, for [SearchInputField.dialogBuilder].
Future<void> showHospitalServiceDialog({
  required BuildContext context,
  required TextEditingController controller,
  required List<OpdServiceItem> items,
  required void Function(int index) onSelect,
  required List<IndexedOpdServiceItem> matches,
}) async {
  final picked = await showDialog<int>(
    context: context,
    builder: (_) => OpdServiceSearchResultsDialog(
      controller: controller,
      items: items,
      matches: matches,
      priceByServiceId: {
        for (final e in sampleServiceCharges.entries)
          e.key: e.value.toStringAsFixed(0),
      },
      category: 'Hospital',
    ),
  );
  if (picked != null && picked >= 0 && picked < items.length) {
    onSelect(picked);
  }
}
