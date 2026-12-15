import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import 'hospital_sample_beds.dart';

/// Popup listing every bed. Returns the chosen available bed, or null.
Future<HospitalBed?> showBedListDialog(
  BuildContext context, {
  HospitalBed? selected,
}) => showDialog<HospitalBed>(
  context: context,
  builder: (_) => _BedListDialog(selected: selected),
);

class _BedListDialog extends StatefulWidget {
  const _BedListDialog({this.selected});

  final HospitalBed? selected;

  @override
  State<_BedListDialog> createState() => _BedListDialogState();
}

class _BedListDialogState extends State<_BedListDialog> {
  static const _filters = ['All', 'Available', 'Occupied'];

  String _filter = 'All';
  String _query = '';

  bool _matches(HospitalBed bed) {
    if (_filter == 'Available' && bed.occupied) return false;
    if (_filter == 'Occupied' && !bed.occupied) return false;
    final text = '${bed.number} ${bed.type} ${bed.patient ?? ''}';
    return text.toLowerCase().contains(_query.toLowerCase());
  }

  int _count(String filter) => switch (filter) {
    'Available' => sampleBeds.where((b) => !b.occupied).length,
    'Occupied' => sampleBeds.where((b) => b.occupied).length,
    _ => sampleBeds.length,
  };

  Widget _cell(String text, int flex, {bool header = false}) => Expanded(
    flex: flex,
    child: Text(
      text,
      overflow: TextOverflow.ellipsis,
      style: GoogleFonts.manrope(
        fontWeight: header ? FontWeight.w800 : FontWeight.w600,
        color: header ? AppColors.primary : null,
      ),
    ),
  );

  Widget _row(HospitalBed bed) {
    final color = bed.occupied ? Colors.red.shade700 : Colors.green.shade700;
    return Container(
      color: bed == widget.selected
          ? AppColors.primary.withValues(alpha: 0.08)
          : null,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          _cell(bed.number, 2),
          _cell(bed.type, 2),
          _cell(bed.charge.toStringAsFixed(0), 2),
          Expanded(
            flex: 2,
            child: Text(
              bed.occupied ? 'Occupied' : 'Available',
              style: GoogleFonts.manrope(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
          _cell(bed.patient ?? '—', 3),
          SizedBox(
            width: 90,
            child: bed.occupied
                ? null
                : OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(bed),
                    child: Text(bed == widget.selected ? 'Selected' : 'Select'),
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final beds = sampleBeds.where(_matches).toList();
    return AlertDialog(
      title: const Text('All Beds'),
      content: SizedBox(
        width: 720,
        height: 480,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              decoration: const InputDecoration(
                hintText: 'Search bed, type or patient',
                prefixIcon: Icon(Icons.search, size: 20),
              ),
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                for (final filter in _filters)
                  ChoiceChip(
                    label: Text('$filter (${_count(filter)})'),
                    selected: _filter == filter,
                    onSelected: (_) => setState(() => _filter = filter),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  _cell('Bed', 2, header: true),
                  _cell('Type', 2, header: true),
                  _cell('Per Day', 2, header: true),
                  _cell('Status', 2, header: true),
                  _cell('Patient', 3, header: true),
                  const SizedBox(width: 90),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: beds.isEmpty
                  ? const Center(child: Text('No beds found'))
                  : ListView.separated(
                      itemCount: beds.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (_, i) => _row(beds[i]),
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
