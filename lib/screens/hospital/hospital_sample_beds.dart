/// Sample bed data for design work. Replace with backend data later.
class HospitalBed {
  const HospitalBed({
    required this.number,
    required this.type,
    required this.charge,
    required this.occupied,
    this.patient,
  });

  final String number;
  final String type;
  final double charge;
  final bool occupied;
  final String? patient;
}

final List<HospitalBed> sampleBeds = List.generate(12, (i) {
  final occupied = i % 4 == 0;
  return HospitalBed(
    number: 'B-${100 + i}',
    type: i % 3 == 0
        ? 'ICU'
        : i.isEven
        ? 'Private'
        : 'General',
    charge: 800 + i * 50,
    occupied: occupied,
    patient: occupied ? 'Patient ${i + 1}' : null,
  );
});

/// A patient currently in a bed. Sample data for design work.
class SampleAdmission {
  const SampleAdmission(this.number, this.phone, this.date, this.bed);

  final String number;
  final String phone;
  final String date;
  final HospitalBed bed;

  String get patient => bed.patient!;

  /// Earlier advances: (receipt, date, remarks, amount).
  List<(String, String, String, double)> get advances => [
    ('ADV-${bed.number}-1', '10-Dec-2026', 'At admission', 1000),
    ('ADV-${bed.number}-2', '12-Dec-2026', 'Second advance', 500),
  ];

  /// Days to charge for the bed, at least one.
  int get daysStayed {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final parts = date.split('-');
    final admitted = DateTime(
      int.parse(parts[2]),
      months.indexOf(parts[1]) + 1,
      int.parse(parts[0]),
    );
    final days = DateTime.now().difference(admitted).inDays;
    return days < 1 ? 1 : days;
  }
}

final List<SampleAdmission> sampleAdmissions = [
  for (final (i, bed) in sampleBeds.where((b) => b.occupied).indexed)
    SampleAdmission(
      'ADM-2601${i + 1}',
      '0171100000${i + 1}',
      '${10 + i}-Dec-2026',
      bed,
    ),
];
