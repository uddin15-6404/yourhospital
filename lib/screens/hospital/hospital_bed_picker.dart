import 'package:flutter/material.dart';

import 'hospital_bed_list_dialog.dart';
import 'hospital_sample_beds.dart';

/// Available beds as chips, with a popup listing every bed.
class HospitalBedPicker extends StatelessWidget {
  const HospitalBedPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final HospitalBed? selected;
  final ValueChanged<HospitalBed?> onChanged;

  static const int _quickBedCount = 9;

  @override
  Widget build(BuildContext context) {
    final available = sampleBeds.where((b) => !b.occupied).toList();
    final quick = available.take(_quickBedCount).toList();
    // Keep a bed chosen from the popup visible.
    if (selected != null && !quick.contains(selected)) quick.add(selected!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (available.isEmpty) const Text('No bed is available right now'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final bed in quick)
              ChoiceChip(
                label: Text('${bed.number} · ${bed.type}'),
                selected: selected == bed,
                tooltip: '${bed.charge.toStringAsFixed(0)} per day',
                onSelected: (on) => onChanged(on ? bed : null),
              ),
          ],
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () async {
            final picked = await showBedListDialog(context, selected: selected);
            if (picked != null && context.mounted) onChanged(picked);
          },
          icon: const Icon(Icons.bed_outlined),
          label: Text('View All Beds (${available.length} available)'),
        ),
      ],
    );
  }
}
