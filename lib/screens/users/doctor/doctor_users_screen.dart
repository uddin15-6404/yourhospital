import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme.dart';
import '../../../routes/routes.dart';

class DoctorUsersScreen extends StatefulWidget {
  const DoctorUsersScreen({super.key});

  @override
  State<DoctorUsersScreen> createState() => _DoctorUsersScreenState();
}

class _DoctorUsersScreenState extends State<DoctorUsersScreen> {
  final _doctors = <Map<String, dynamic>>[
    {
      'name': 'Dr. Kabir Hasan',
      'reg': 'DR-1001',
      'specialty': 'Medicine',
      'phone': '01711-000123',
      'email': 'kabir@clinic.com',
      'status': 'Active',
      'joined': '12-Feb-2026',
      'room': '101',
      'consultation_fee': '500.00',
      'consultation_days':
          'Saturday (8:30 to 10:30), Sunday (9:00 to 11:00), Monday (8:30 to 10:30), Tuesday (9:00 to 11:00), Wednesday (8:30 to 10:30), Thursday (9:00 to 11:00), Friday (8:30 to 10:30)',
    },
    {
      'name': 'Dr. Tasnim Ahmed',
      'reg': 'DR-1002',
      'specialty': 'Cardiology',
      'phone': '01711-000456',
      'email': 'tasnim@clinic.com',
      'status': 'Active',
      'joined': '05-Jan-2026',
      'room': '204',
      'consultation_fee': '800.00',
      'consultation_days':
          'Monday (10:00 to 12:00), Wednesday (10:00 to 12:00)',
    },
    {
      'name': 'Dr. Farhana Rahman',
      'reg': 'DR-1003',
      'specialty': 'Gynae',
      'phone': '01711-000789',
      'email': 'farhana@clinic.com',
      'status': 'Inactive',
      'joined': '22-Nov-2025',
      'room': '305',
      'consultation_fee': '600.00',
      'consultation_days':
          'Tuesday (16:00 to 18:00), Thursday (16:00 to 18:00)',
    },
  ];

  void _showViewDoctorDialog(Map<String, dynamic> doctor) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 650),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 150,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF5FF),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 110,
                              height: 110,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.2,
                                  ),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.12),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: doctor['imageBytes'] != null
                                    ? (kIsWeb
                                          ? Image.memory(
                                              doctor['imageBytes'] as Uint8List,
                                              fit: BoxFit.cover,
                                            )
                                          : Image.file(
                                              File(
                                                doctor['imagePath'] as String,
                                              ),
                                              fit: BoxFit.cover,
                                            ))
                                    : Image.asset(
                                        'assets/img/doctor_avatar.gif',
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                Container(
                                                  color: AppColors.primary,
                                                  alignment: Alignment.center,
                                                  child: const Icon(
                                                    Icons.medical_services,
                                                    size: 36,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.1,
                                  ),
                                ),
                              ),
                              child: Text(
                                doctor['reg'],
                                style: GoogleFonts.manrope(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              doctor['name'],
                              style: GoogleFonts.montserrat(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _viewDetailItem(
                              'Room Number',
                              doctor['room'] ?? 'N/A',
                            ),
                            _viewDetailItem(
                              'Consultation Fee',
                              doctor['consultation_fee'] != null
                                  ? '৳${doctor['consultation_fee']}'
                                  : 'N/A',
                            ),
                            _viewDetailItem('Status', doctor['status']),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F8FF),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Qualification & Specialty',
                          style: GoogleFonts.manrope(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          doctor['specialty'] ?? 'N/A',
                          style: GoogleFonts.manrope(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F8FF),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Consultation Schedule',
                          style: GoogleFonts.manrope(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (doctor['consultation_days'] == null)
                          Text(
                            'No schedule set.',
                            style: GoogleFonts.manrope(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          )
                        else
                          ...(doctor['consultation_days'] as String)
                              .split(', ')
                              .map(
                                (day) => Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.access_time,
                                        size: 14,
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        day,
                                        style: GoogleFonts.manrope(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          _showEditDoctorDialog(doctor);
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(110, 44),
                          side: const BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          minimumSize: const Size(110, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _viewDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.manrope(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: GoogleFonts.manrope(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: label == 'Status'
                  ? (value == 'Active'
                        ? Colors.green.shade700
                        : Colors.red.shade700)
                  : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  void _showEditDoctorDialog(Map<String, dynamic> doctor) {
    final nameCtrl = TextEditingController(text: doctor['name']);
    final codeCtrl = TextEditingController(text: doctor['reg']);
    final feeCtrl = TextEditingController(text: doctor['consultation_fee']);
    final qualificationCtrl = TextEditingController(text: doctor['specialty']);
    final roomCtrl = TextEditingController(text: doctor['room']);

    final nameNode = FocusNode();
    final codeNode = FocusNode();
    final feeNode = FocusNode();
    final roomNode = FocusNode();
    final qualificationNode = FocusNode();

    final scheduleEntries = <Map<String, dynamic>>[];
    // Day dropdown options
    const consultationDays = [
      'Saturday',
      'Sunday',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
    ];

    // Parse existing schedule
    if (doctor['consultation_days'] != null) {
      final days = (doctor['consultation_days'] as String).split(', ');
      for (final d in days) {
        final match = RegExp(r'(.*) \((.*)\)').firstMatch(d);
        if (match != null) {
          scheduleEntries.add({
            'day': match.group(1),
            'timeCtrl': TextEditingController(text: match.group(2)),
            'timeNode': FocusNode(),
          });
        }
      }
    }

    String status = doctor['status'] ?? 'Active';
    Uint8List? selectedImageBytes = doctor['imageBytes'];
    String? selectedImagePath = doctor['imagePath'];

    void disposeNodes() {
      nameNode.dispose();
      codeNode.dispose();
      feeNode.dispose();
      roomNode.dispose();
      qualificationNode.dispose();
    }

    void disposeScheduleEntries() {
      for (final entry in scheduleEntries) {
        final ctrl = entry['timeCtrl'];
        final node = entry['timeNode'];
        if (ctrl is TextEditingController) {
          ctrl.dispose();
        }
        if (node is FocusNode) {
          node.dispose();
        }
      }
      scheduleEntries.clear();
    }

    Widget scheduleRow(
      int index,
      void Function(VoidCallback fn) setDialogState,
    ) {
      final entry = scheduleEntries[index];
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: entry['day'] as String?,
                items: consultationDays
                    .map(
                      (day) => DropdownMenuItem(value: day, child: Text(day)),
                    )
                    .toList(),
                onChanged: (value) =>
                    setDialogState(() => entry['day'] = value ?? entry['day']),
                decoration: _dialogDecoration('Day'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: entry['timeCtrl'] as TextEditingController,
                focusNode: entry['timeNode'] as FocusNode,
                decoration: _dialogDecoration('Time'),
                onSubmitted: (_) {
                  if (index < scheduleEntries.length - 1) {
                    (scheduleEntries[index + 1]['timeNode'] as FocusNode)
                        .requestFocus();
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () {
                setDialogState(() {
                  (entry['timeCtrl'] as TextEditingController).dispose();
                  (entry['timeNode'] as FocusNode).dispose();
                  scheduleEntries.removeAt(index);
                });
              },
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Remove slot',
              splashRadius: 20,
            ),
          ],
        ),
      );
    }

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final maxDialogHeight = MediaQuery.of(context).size.height * 0.85;

          void handleSave() {
            if (nameCtrl.text.isEmpty || codeCtrl.text.isEmpty) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please fill required fields: Name and Code'),
                  ),
                );
              }
              return;
            }

            final consultationFee = feeCtrl.text.isEmpty
                ? null
                : double.tryParse(feeCtrl.text);

            final updatedDoctor = {
              ...doctor,
              'name': nameCtrl.text,
              'reg': codeCtrl.text,
              'specialty': qualificationCtrl.text.isEmpty
                  ? null
                  : qualificationCtrl.text,
              'status': status,
              'consultation_fee': consultationFee?.toStringAsFixed(2),
              'consultation_days': scheduleEntries.isEmpty
                  ? null
                  : scheduleEntries
                        .map(
                          (entry) =>
                              '${entry["day"]} (${(entry['timeCtrl'] as TextEditingController).text})',
                        )
                        .join(', '),
              'qualification': qualificationCtrl.text.isEmpty
                  ? null
                  : qualificationCtrl.text,
              'room': roomCtrl.text.isEmpty ? null : roomCtrl.text,
              'imageBytes': selectedImageBytes,
              'imagePath': selectedImagePath,
            };

            setState(() {
              final index = _doctors.indexOf(doctor);
              if (index != -1) {
                _doctors[index] = updatedDoctor;
              }
            });
            disposeScheduleEntries();
            disposeNodes();
            Navigator.of(ctx).pop();
          }

          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 560,
                maxHeight: maxDialogHeight,
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Text(
                          'Edit Doctor',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.w800,
                            fontSize: 22,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 150,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF5FF),
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 130,
                                      height: 130,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.primary.withValues(
                                            alpha: 0.2,
                                          ),
                                          width: 1.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.12,
                                            ),
                                            blurRadius: 16,
                                            offset: const Offset(0, 6),
                                          ),
                                        ],
                                      ),
                                      child: ClipOval(
                                        child: selectedImageBytes != null
                                            ? (kIsWeb
                                                  ? Image.memory(
                                                      selectedImageBytes!,
                                                      fit: BoxFit.cover,
                                                    )
                                                  : Image.file(
                                                      File(selectedImagePath!),
                                                      fit: BoxFit.cover,
                                                    ))
                                            : Image.asset(
                                                'assets/img/doctor_avatar.gif',
                                                fit: BoxFit.cover,
                                                errorBuilder:
                                                    (
                                                      context,
                                                      error,
                                                      stackTrace,
                                                    ) => Container(
                                                      color: AppColors.primary,
                                                      alignment:
                                                          Alignment.center,
                                                      child: const Icon(
                                                        Icons.medical_services,
                                                        size: 36,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                              ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton(
                                        onPressed: () async {
                                          final result = await FilePicker
                                              .platform
                                              .pickFiles(
                                                type: FileType.image,
                                                withData: true,
                                              );

                                          if (result != null &&
                                              result.files.single.bytes !=
                                                  null) {
                                            setDialogState(() {
                                              selectedImageBytes =
                                                  result.files.single.bytes;
                                              selectedImagePath =
                                                  result.files.single.path;
                                            });
                                          }
                                        },
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          side: BorderSide(
                                            color: AppColors.primary.withValues(
                                              alpha: 0.25,
                                            ),
                                          ),
                                          foregroundColor: AppColors.primary,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 10,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          'Upload Photo',
                                          style: GoogleFonts.manrope(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _dialogField(
                                      codeCtrl,
                                      'Doctor Code *',
                                      focusNode: codeNode,
                                      onSubmitted: () =>
                                          nameNode.requestFocus(),
                                    ),
                                    const SizedBox(height: 4),
                                    _dialogField(
                                      nameCtrl,
                                      'Full Name *',
                                      focusNode: nameNode,
                                      onSubmitted: () => feeNode.requestFocus(),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _dialogField(
                                            feeCtrl,
                                            'Consultation Fee',
                                            focusNode: feeNode,
                                            keyboardType:
                                                const TextInputType.numberWithOptions(
                                                  decimal: true,
                                                ),
                                            inputFormatters: [
                                              FilteringTextInputFormatter.allow(
                                                RegExp(r'[0-9.]'),
                                              ),
                                            ],
                                            onSubmitted: () =>
                                                roomNode.requestFocus(),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: _dialogField(
                                            roomCtrl,
                                            'Room Number',
                                            focusNode: roomNode,
                                            onSubmitted: () => qualificationNode
                                                .requestFocus(),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Status',
                                          style: GoogleFonts.manrope(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                          ),
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              status,
                                              style: GoogleFonts.manrope(
                                                color: status == 'Active'
                                                    ? Colors.green.shade700
                                                    : Colors.red.shade700,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Switch.adaptive(
                                              value: status == 'Active',
                                              activeThumbColor:
                                                  AppColors.primary,
                                              onChanged: (value) =>
                                                  setDialogState(
                                                    () => status = value
                                                        ? 'Active'
                                                        : 'Inactive',
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Qualification textarea
                          // (label keeps consistent, but schedule rows are added below)
                          _dialogTextArea(
                            qualificationCtrl,
                            'Qualification / Specialty',
                            focusNode: qualificationNode,
                            rows: 3,
                            onSubmitted: () {
                              if (scheduleEntries.isNotEmpty) {
                                (scheduleEntries.first['timeNode'] as FocusNode)
                                    .requestFocus();
                              } else {
                                handleSave();
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Consultation Slots',
                                style: GoogleFonts.manrope(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () {
                                  setDialogState(() {
                                    scheduleEntries.add({
                                      'day': consultationDays.first,
                                      'timeCtrl': TextEditingController(),
                                      'timeNode': FocusNode(),
                                    });
                                  });
                                },
                                icon: const Icon(Icons.add, size: 18),
                                label: const Text('Add Slot'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (scheduleEntries.isEmpty)
                            Text(
                              'Add a consultation day and time slot.',
                              style: GoogleFonts.manrope(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          for (var i = 0; i < scheduleEntries.length; i++)
                            scheduleRow(i, setDialogState),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () {
                                  disposeScheduleEntries();
                                  disposeNodes();
                                  Navigator.of(ctx).pop();
                                },
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.grey.shade800,
                                ),
                                child: const Text('Cancel'),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                onPressed: handleSave,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  minimumSize: const Size(120, 44),
                                ),
                                child: const Text('Save Changes'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showAddDoctorDialog() {
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    final feeCtrl = TextEditingController();
    final qualificationCtrl = TextEditingController();
    final roomCtrl = TextEditingController();

    final nameNode = FocusNode();
    final codeNode = FocusNode();
    final feeNode = FocusNode();
    final roomNode = FocusNode();
    final qualificationNode = FocusNode();

    final scheduleEntries = <Map<String, dynamic>>[];
    // Day dropdown options
    const consultationDays = [
      // requested: keep Saturday as an option
      'Saturday',
      'Sunday',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
    ];
    String status = 'Active';
    Uint8List? selectedImageBytes;
    String? selectedImagePath;

    void disposeNodes() {
      nameNode.dispose();
      codeNode.dispose();
      feeNode.dispose();
      roomNode.dispose();
      qualificationNode.dispose();
    }

    void disposeScheduleEntries() {
      for (final entry in scheduleEntries) {
        final ctrl = entry['timeCtrl'];
        final node = entry['timeNode'];
        if (ctrl is TextEditingController) {
          ctrl.dispose();
        }
        if (node is FocusNode) {
          node.dispose();
        }
      }
      scheduleEntries.clear();
    }

    Widget scheduleRow(
      int index,
      void Function(VoidCallback fn) setDialogState,
    ) {
      final entry = scheduleEntries[index];
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: entry['day'] as String?,
                items: consultationDays
                    .map(
                      (day) => DropdownMenuItem(value: day, child: Text(day)),
                    )
                    .toList(),
                onChanged: (value) =>
                    setDialogState(() => entry['day'] = value ?? entry['day']),
                decoration: _dialogDecoration('Day'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: entry['timeCtrl'] as TextEditingController,
                focusNode: entry['timeNode'] as FocusNode,
                decoration: _dialogDecoration('Time'),
                onSubmitted: (_) {
                  if (index < scheduleEntries.length - 1) {
                    (scheduleEntries[index + 1]['timeNode'] as FocusNode)
                        .requestFocus();
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () {
                setDialogState(() {
                  (entry['timeCtrl'] as TextEditingController).dispose();
                  (entry['timeNode'] as FocusNode).dispose();
                  scheduleEntries.removeAt(index);
                });
              },
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Remove slot',
              splashRadius: 20,
            ),
          ],
        ),
      );
    }

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final maxDialogHeight = MediaQuery.of(context).size.height * 0.85;

          void handleCreate() {
            if (nameCtrl.text.isEmpty || codeCtrl.text.isEmpty) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please fill required fields: Name and Code'),
                  ),
                );
              }
              return;
            }

            final consultationFee = feeCtrl.text.isEmpty
                ? null
                : double.tryParse(feeCtrl.text);

            final newDoctor = {
              'name': nameCtrl.text,
              'reg': codeCtrl.text,
              'specialty': qualificationCtrl.text.isEmpty
                  ? null
                  : qualificationCtrl.text,
              'phone': '',
              'email': '',
              'status': status,
              'joined': DateTime.now().toIso8601String().split('T').first,
              'consultation_fee': consultationFee?.toStringAsFixed(2),
              'consultation_schedule': scheduleEntries
                  .map(
                    (entry) => {
                      'day': entry['day'],
                      'time': (entry['timeCtrl'] as TextEditingController).text,
                    },
                  )
                  .toList(),
              'consultation_days': scheduleEntries.isEmpty
                  ? null
                  : scheduleEntries
                        .map(
                          (entry) =>
                              '${entry["day"]} (${(entry['timeCtrl'] as TextEditingController).text})',
                        )
                        .join(', '),
              'qualification': qualificationCtrl.text.isEmpty
                  ? null
                  : qualificationCtrl.text,
              'room': roomCtrl.text.isEmpty ? null : roomCtrl.text,
              'imageBytes': selectedImageBytes,
              'imagePath': selectedImagePath,
            };

            setState(() {
              _doctors.add(newDoctor);
            });
            disposeScheduleEntries();
            disposeNodes();
            Navigator.of(ctx).pop();
          }

          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 560,
                maxHeight: maxDialogHeight,
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Text(
                          'Add New Doctor',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.w800,
                            fontSize: 22,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 150,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF5FF),
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 130,
                                      height: 130,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.primary.withValues(
                                            alpha: 0.2,
                                          ),
                                          width: 1.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.12,
                                            ),
                                            blurRadius: 16,
                                            offset: const Offset(0, 6),
                                          ),
                                        ],
                                      ),
                                      child: ClipOval(
                                        child: selectedImageBytes != null
                                            ? (kIsWeb
                                                  ? Image.memory(
                                                      selectedImageBytes!,
                                                      fit: BoxFit.cover,
                                                    )
                                                  : Image.file(
                                                      File(selectedImagePath!),
                                                      fit: BoxFit.cover,
                                                    ))
                                            : Image.asset(
                                                'assets/img/doctor_avatar.gif',
                                                fit: BoxFit.cover,
                                                errorBuilder:
                                                    (
                                                      context,
                                                      error,
                                                      stackTrace,
                                                    ) => Container(
                                                      color: AppColors.primary,
                                                      alignment:
                                                          Alignment.center,
                                                      child: const Icon(
                                                        Icons.medical_services,
                                                        size: 36,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                              ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton(
                                        onPressed: () async {
                                          final result = await FilePicker
                                              .platform
                                              .pickFiles(
                                                type: FileType.image,
                                                withData: true,
                                              );

                                          if (result != null &&
                                              result.files.single.bytes !=
                                                  null) {
                                            setDialogState(() {
                                              selectedImageBytes =
                                                  result.files.single.bytes;
                                              selectedImagePath =
                                                  result.files.single.path;
                                            });
                                          }
                                        },
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          side: BorderSide(
                                            color: AppColors.primary.withValues(
                                              alpha: 0.25,
                                            ),
                                          ),
                                          foregroundColor: AppColors.primary,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 10,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          'Upload Photo',
                                          style: GoogleFonts.manrope(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _dialogField(
                                      codeCtrl,
                                      'Doctor Code *',
                                      focusNode: codeNode,
                                      onSubmitted: () =>
                                          nameNode.requestFocus(),
                                    ),
                                    const SizedBox(height: 4),
                                    _dialogField(
                                      nameCtrl,
                                      'Full Name *',
                                      focusNode: nameNode,
                                      onSubmitted: () => feeNode.requestFocus(),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _dialogField(
                                            feeCtrl,
                                            'Consultation Fee',
                                            focusNode: feeNode,
                                            keyboardType:
                                                const TextInputType.numberWithOptions(
                                                  decimal: true,
                                                ),
                                            inputFormatters: [
                                              FilteringTextInputFormatter.allow(
                                                RegExp(r'[0-9.]'),
                                              ),
                                            ],
                                            onSubmitted: () =>
                                                roomNode.requestFocus(),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: _dialogField(
                                            roomCtrl,
                                            'Room Number',
                                            focusNode: roomNode,
                                            onSubmitted: () => qualificationNode
                                                .requestFocus(),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Status',
                                          style: GoogleFonts.manrope(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                          ),
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              status,
                                              style: GoogleFonts.manrope(
                                                color: status == 'Active'
                                                    ? Colors.green.shade700
                                                    : Colors.red.shade700,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Switch.adaptive(
                                              value: status == 'Active',
                                              activeThumbColor:
                                                  AppColors.primary,
                                              onChanged: (value) =>
                                                  setDialogState(
                                                    () => status = value
                                                        ? 'Active'
                                                        : 'Inactive',
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Qualification textarea
                          // (label keeps consistent, but schedule rows are added below)
                          _dialogTextArea(
                            qualificationCtrl,
                            'Qualification / Specialty',
                            focusNode: qualificationNode,
                            rows: 3,
                            onSubmitted: () {
                              if (scheduleEntries.isNotEmpty) {
                                (scheduleEntries.first['timeNode'] as FocusNode)
                                    .requestFocus();
                              } else {
                                handleCreate();
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Consultation Slots',
                                style: GoogleFonts.manrope(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () {
                                  setDialogState(() {
                                    scheduleEntries.add({
                                      'day': consultationDays.first,
                                      'timeCtrl': TextEditingController(),
                                      'timeNode': FocusNode(),
                                    });
                                  });
                                },
                                icon: const Icon(Icons.add, size: 18),
                                label: const Text('Add Slot'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (scheduleEntries.isEmpty)
                            Text(
                              'Add a consultation day and time slot.',
                              style: GoogleFonts.manrope(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          for (var i = 0; i < scheduleEntries.length; i++)
                            scheduleRow(i, setDialogState),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () {
                                  disposeScheduleEntries();
                                  disposeNodes();
                                  Navigator.of(ctx).pop();
                                },
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.grey.shade800,
                                ),
                                child: const Text('Cancel'),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                onPressed: handleCreate,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  minimumSize: const Size(120, 44),
                                ),
                                child: const Text('Create'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _dialogField(
    TextEditingController ctrl,
    String label, {
    TextInputType keyboardType = TextInputType.text,
    String? hint,
    List<TextInputFormatter>? inputFormatters,
    VoidCallback? onSubmitted,
    FocusNode? focusNode,
  }) {
    return TextField(
      controller: ctrl,
      focusNode: focusNode,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: _dialogDecoration(label, hint: hint),
      onSubmitted: (_) => onSubmitted?.call(),
      textInputAction: onSubmitted != null ? TextInputAction.next : null,
    );
  }

  Widget _dialogTextArea(
    TextEditingController ctrl,
    String label, {
    int rows = 3,
    VoidCallback? onSubmitted,
    FocusNode? focusNode,
  }) {
    return KeyboardListener(
      focusNode: FocusNode(skipTraversal: true),
      onKeyEvent: (event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.enter &&
            HardwareKeyboard.instance.isShiftPressed) {
          onSubmitted?.call();
        }
      },
      child: TextField(
        controller: ctrl,
        focusNode: focusNode,
        maxLines: rows,
        keyboardType: TextInputType.multiline,
        decoration: _dialogDecoration(label),
        // In multiline TextField, Enter key adds a new line by default.
        // Shift + Enter is handled by KeyboardListener to trigger onSubmitted.
      ),
    );
  }

  InputDecoration _dialogDecoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF6F8FF),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.primary, width: 1.6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode(),
      autofocus: true,
      onKeyEvent: (event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.space) {
          // Only open if no dialog is currently open
          if (ModalRoute.of(context)?.isCurrent ?? false) {
            _showAddDoctorDialog();
          }
        }
      },
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: DoctorUsersTopNav(
          active: AppRoutes.doctorUsers,
          onAddDoctor: _showAddDoctorDialog,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1024),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [_contentLayout()],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _contentLayout() {
    return _tableCard();
  }

  Widget _tableCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary,
                  AppColors.primary.withValues(alpha: 0.85),
                ],
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.people, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text(
                  'All Doctors (${_doctors.length})',
                  style: GoogleFonts.montserrat(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 1000, // Reduced from 1250 to fit within 1024px container
              child: Table(
                columnWidths: const {
                  0: FixedColumnWidth(
                    220,
                  ), // Doctor Info - slightly more compact
                  1: IntrinsicColumnWidth(), // Qualification - fits content
                  2: FlexColumnWidth(), // Schedule - expands to fill
                  3: FixedColumnWidth(110), // Room & Fee - fits labels
                  4: FixedColumnWidth(100), // Actions - fits icons
                },
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  // Header Row
                  TableRow(
                    decoration: BoxDecoration(color: Colors.grey.shade50),
                    children: [
                      _tableHeaderCell('Doctor Info'),
                      _tableHeaderCell('Qualification & Specialty'),
                      _tableHeaderCell('Schedule'),
                      _tableHeaderCell('Room & Fee'),
                      _tableHeaderCell('Actions'),
                    ],
                  ),
                  // Data Rows
                  ...List.generate(_doctors.length, (index) {
                    final r = _doctors[index];
                    final bool isActive = r['status'] == 'Active';
                    return TableRow(
                      decoration: BoxDecoration(
                        color: isActive
                            ? Colors.green.withValues(alpha: 0.08)
                            : Colors.red.withValues(
                                alpha: 0.12,
                              ), // Stronger inactive color
                        border: Border(
                          bottom: BorderSide(color: Colors.grey.shade200),
                        ),
                      ),
                      children: [
                        // Doctor Info
                        _clickableCell(
                          r,
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: AppColors.primary.withValues(
                                    alpha: 0.15,
                                  ),
                                  child: ClipOval(
                                    child: r['imageBytes'] != null
                                        ? (kIsWeb
                                              ? Image.memory(
                                                  r['imageBytes'] as Uint8List,
                                                  fit: BoxFit.cover,
                                                )
                                              : Image.file(
                                                  File(
                                                    r['imagePath'] as String,
                                                  ),
                                                  fit: BoxFit.cover,
                                                ))
                                        : Image.asset(
                                            'assets/img/doctor_avatar.gif',
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (
                                                  context,
                                                  error,
                                                  stackTrace,
                                                ) => Text(
                                                  r['name']
                                                      .toString()
                                                      .substring(0, 1),
                                                  style: GoogleFonts.montserrat(
                                                    fontWeight: FontWeight.w800,
                                                    color: AppColors.primary,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.blue.shade50,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          r['reg'],
                                          style: GoogleFonts.manrope(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 11,
                                            color: Colors.blue.shade700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        r['name'],
                                        style: GoogleFonts.manrope(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Qualification
                        _clickableCell(
                          r,
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Text(
                              r['specialty'] ?? 'N/A',
                              style: GoogleFonts.manrope(fontSize: 12),
                            ),
                          ),
                        ),
                        // Schedule
                        _clickableCell(
                          r,
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children:
                                  (r['consultation_days'] as String? ?? 'N/A')
                                      .split(', ')
                                      .map(
                                        (day) => Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 1,
                                          ),
                                          child: Text(
                                            day,
                                            style: GoogleFonts.manrope(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                            ),
                          ),
                        ),
                        // Room & Fee
                        _clickableCell(
                          r,
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Room: ${r['room'] ?? 'N/A'}',
                                  style: GoogleFonts.manrope(fontSize: 12),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  r['consultation_fee'] != null
                                      ? 'Fee: ৳${r['consultation_fee']}'
                                      : 'Fee: N/A',
                                  style: GoogleFonts.manrope(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Actions
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () => _showViewDoctorDialog(r),
                                icon: const Icon(
                                  Icons.visibility_outlined,
                                  size: 18,
                                ),
                                tooltip: 'View',
                                splashRadius: 20,
                              ),
                              IconButton(
                                onPressed: () => _showEditDoctorDialog(r),
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                tooltip: 'Edit',
                                splashRadius: 20,
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _clickableCell(Map<String, dynamic> doctor, Widget child) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _showViewDoctorDialog(doctor),
      child: child,
    );
  }

  Widget _tableHeaderCell(String text) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: _columnHeader(text),
    );
  }

  Widget _columnHeader(String text) {
    return Text(
      text,
      style: GoogleFonts.manrope(fontWeight: FontWeight.w800, fontSize: 13),
    );
  }
}

class DoctorUsersTopNav extends StatelessWidget implements PreferredSizeWidget {
  const DoctorUsersTopNav({super.key, required this.active, this.onAddDoctor});

  final String active;
  final VoidCallback? onAddDoctor;

  static const _primary = Color(0xFF0F6DDC);
  static const _height = 60.0;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    final items = [
      _NavItem(
        label: 'Add New Doctor',
        icon: Icons.person_add_alt_1,
        route: null,
      ),
      _NavItem(
        label: 'Doctor List',
        icon: Icons.people_outline,
        route: AppRoutes.doctorUsers,
      ),
    ];

    return Container(
      height: _height,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 1),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FBFF),
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: SizedBox(
        height: 40,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  backgroundColor: Colors.white,
                  foregroundColor: _primary,
                  side: const BorderSide(color: _primary, width: 1.2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.of(
                  context,
                ).pushReplacementNamed(AppRoutes.dashboard),
                icon: const Icon(Icons.arrow_back_ios_new, size: 16),
                label: Text(
                  'Back',
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final item in items) ...[
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          backgroundColor:
                              item.route != null && active == item.route
                              ? _primary
                              : Colors.white,
                          foregroundColor:
                              item.route != null && active == item.route
                              ? Colors.white
                              : _primary,
                          side: const BorderSide(color: _primary, width: 1.2),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 11,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: item.route == null
                            ? onAddDoctor
                            : () => Navigator.of(
                                context,
                              ).pushReplacementNamed(item.route!),
                        icon: Icon(item.icon, size: 18),
                        label: Text(
                          item.label,
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      if (item != items.last) const SizedBox(width: 10),
                    ],
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  backgroundColor: Colors.white,
                  foregroundColor: _primary,
                  side: const BorderSide(color: _primary, width: 1.2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Row(
                        children: const [
                          Icon(Icons.keyboard_alt_outlined, color: _primary),
                          SizedBox(width: 8),
                          Text('Keyboard Shortcuts'),
                        ],
                      ),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Enter : Next Field',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Shift + Enter : Save / Create (in Specialty)',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Enter (in Specialty) : New Line',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Space : Open "Add New Doctor" dialog',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Tab / Shift + Tab : Navigate Fields',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                },
                icon: const Icon(Icons.info_outline, size: 18),
                label: Text(
                  'info',
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({required this.label, required this.icon, this.route});

  final String label;
  final IconData icon;
  final String? route;
}
