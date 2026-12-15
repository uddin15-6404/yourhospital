import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../routes/routes.dart';
import 'hospital_sample_beds.dart';
import 'hospital_top_nav.dart';

class HospitalBedInfoScreen extends StatelessWidget {
  const HospitalBedInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.light,
      appBar: AppBar(
        toolbarHeight: 0,
        automaticallyImplyLeading: false,
        bottom: const HospitalTopNav(active: AppRoutes.hospitalBedInfo),
      ),
      body: SafeArea(
        child: Row(
          children: [
            const SizedBox.shrink(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bed Info',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                        color: AppColors.primary,
                      ),
                    ),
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
                                    DropdownMenuItem(
                                      value: 'All',
                                      child: Text('All'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'Available',
                                      child: Text('Available'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'Occupied',
                                      child: Text('Occupied'),
                                    ),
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
                                rows: sampleBeds
                                    .map(
                                      (b) => DataRow(
                                        cells: [
                                          DataCell(Text(b.number)),
                                          DataCell(Text(b.type)),
                                          DataCell(
                                            _statusChip(
                                              b.occupied
                                                  ? 'Occupied'
                                                  : 'Available',
                                            ),
                                          ),
                                          DataCell(Text(b.patient ?? '—')),
                                          DataCell(
                                            Text(
                                              '${b.charge.toStringAsFixed(0)}',
                                            ),
                                          ),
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
