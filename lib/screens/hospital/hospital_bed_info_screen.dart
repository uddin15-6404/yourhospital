import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
class HospitalBedInfoScreen extends StatelessWidget {
  const HospitalBedInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final beds = List.generate(
      12,
      (i) => {
        'bed': 'B-${100 + i}',
        'type': i % 3 == 0 ? 'ICU' : i.isEven ? 'Private' : 'General',
        'status': i % 4 == 0 ? 'Occupied' : 'Available',
        'patient': i % 4 == 0 ? 'Patient ${i + 1}' : '—',
        'charge': 800 + i * 50,
      },
    );

    return Scaffold(
      backgroundColor: AppColors.light,
      body: SafeArea(
        child: Row(
          children: [
            const SizedBox.shrink(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bed Info', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 22, color: AppColors.primary)),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    decoration: const InputDecoration(
                                      hintText: 'Search bed no / type / status',
                                      isDense: true,
                                      prefixIcon: Icon(Icons.search),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                DropdownButton<String>(
                                  value: 'All',
                                  items: const [
                                    DropdownMenuItem(value: 'All', child: Text('All')),
                                    DropdownMenuItem(value: 'Available', child: Text('Available')),
                                    DropdownMenuItem(value: 'Occupied', child: Text('Occupied')),
                                  ],
                                  onChanged: (_) {},
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: DataTable(
                                columns: const [
                                  DataColumn(label: Text('Bed')),
                                  DataColumn(label: Text('Type')),
                                  DataColumn(label: Text('Status')),
                                  DataColumn(label: Text('Patient')),
                                  DataColumn(label: Text('Charge')),
                                ],
                                rows: beds
                                    .map(
                                      (b) => DataRow(
                                        cells: [
                                          DataCell(Text(b['bed'] as String)),
                                          DataCell(Text(b['type'] as String)),
                                          DataCell(_statusChip(b['status'] as String)),
                                          DataCell(Text(b['patient'] as String)),
                                          DataCell(Text('৳${(b['charge'] as num).toStringAsFixed(0)}')),
                                        ],
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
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

  Widget _statusChip(String status) {
    final isAvailable = status.toLowerCase() == 'available';
    final color = isAvailable ? Colors.green : Colors.red;
    return Chip(
      label: Text(status, style: const TextStyle(color: Colors.white)),
      backgroundColor: color,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: EdgeInsets.zero,
    );
  }
}


