import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../routes/routes.dart';
import '../../widgets/date_input_field.dart';
import 'report_menu.dart';

const _blue = Color(0xFF0F6DDC);

/// Departments on the left, their reports in the middle, filters on the right.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  static const _presets = [
    'Today',
    'Yesterday',
    'Last 7 Days',
    'This Month',
    'Last Month',
  ];

  final _searchCtrl = TextEditingController();
  final _fromCtrl = TextEditingController();
  final _toCtrl = TextEditingController();
  final _userCtrl = TextEditingController();
  final Map<String, TextEditingController> _extra = {
    for (final field in reportFieldLabels.keys) field: TextEditingController(),
  };

  ReportGroup _group = reportGroups.first;
  Report _report = reportGroups.first.reports.first;
  late ReportType _type = _report.types.first;
  DateTime _from = DateUtils.dateOnly(DateTime.now());
  DateTime _to = DateUtils.dateOnly(DateTime.now());

  @override
  void dispose() {
    for (final c in [
      _searchCtrl,
      _fromCtrl,
      _toCtrl,
      _userCtrl,
      ..._extra.values,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // ---- State --------------------------------------------------------------

  String get _query => _searchCtrl.text.trim().toLowerCase();

  /// Reports of the chosen group, or matches from every group while searching.
  List<(ReportGroup, Report)> get _visible => [
    for (final group in reportGroups)
      for (final report in group.reports)
        if (_query.isEmpty
            ? group == _group
            : '${group.name} ${report.name} ${report.types.map((t) => t.label).join(' ')}'
                  .toLowerCase()
                  .contains(_query))
          (group, report),
  ];

  void _select(ReportGroup group, Report report) => setState(() {
    _group = group;
    _report = report;
    _type = report.types.first;
  });

  (DateTime, DateTime) _range(String preset) {
    final today = DateUtils.dateOnly(DateTime.now());
    DateTime ago(int days) =>
        DateTime(today.year, today.month, today.day - days);
    return switch (preset) {
      'Yesterday' => (ago(1), ago(1)),
      'Last 7 Days' => (ago(6), today),
      'This Month' => (DateTime(today.year, today.month), today),
      'Last Month' => (
        DateTime(today.year, today.month - 1),
        DateTime(today.year, today.month, 0),
      ),
      _ => (today, today),
    };
  }

  void _generate() {
    final missing = [
      for (final field in _type.extraFields)
        if (_extra[field]!.text.trim().isEmpty) reportFieldLabels[field]!,
    ];
    final String message;
    var color = Colors.red.shade700;
    if (_from.isAfter(_to)) {
      message = 'From Date cannot be after To Date';
    } else if (missing.isNotEmpty) {
      message = 'Please enter: ${missing.join(', ')}';
    } else if (_type.id == null) {
      message = '${_report.name} needs to be added to the backend first.';
      color = Colors.orange.shade800;
    } else {
      // TODO: fetch /admin/reports/<path> once the report API exists. The path
      // is _type.userId when a user code is entered, otherwise _type.id.
      message = '${_report.name}: design preview only, no report generated.';
      color = _blue;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  // ---- UI -----------------------------------------------------------------

  TextStyle _bold([double size = 14, Color? color]) => GoogleFonts.manrope(
    fontWeight: FontWeight.w800,
    fontSize: size,
    color: color,
  );

  Widget _panel({required Widget child}) => Card(
    clipBehavior: Clip.antiAlias,
    child: Material(type: MaterialType.transparency, child: child),
  );

  Widget _groups() => _panel(
    child: ListView(
      children: [
        for (final group in reportGroups)
          ListTile(
            dense: true,
            leading: Icon(group.icon, size: 20),
            title: Text(group.name, style: _bold()),
            trailing: Text('${group.reports.length}'),
            selected: _query.isEmpty && group == _group,
            selectedColor: _blue,
            selectedTileColor: const Color(0xFFE3F2FD),
            onTap: () {
              _searchCtrl.clear();
              _select(group, group.reports.first);
            },
          ),
      ],
    ),
  );

  Widget _reports() {
    final visible = _visible;
    return _panel(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Search all reports',
                prefixIcon: Icon(Icons.search, size: 20),
              ),
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? const Center(child: Text('No report found'))
                : ListView(
                    children: [
                      for (final (group, report) in visible)
                        ListTile(
                          selected: report == _report,
                          selectedColor: _blue,
                          selectedTileColor: const Color(0xFFE3F2FD),
                          title: Text(report.name, style: _bold()),
                          subtitle: Text(
                            _query.isEmpty
                                ? report.about
                                : '${group.name} · ${report.about}',
                          ),
                          trailing: report.types.every((t) => t.id == null)
                              ? Text('New', style: _bold(11, Colors.orange))
                              : null,
                          onTap: () => _select(group, report),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _input(TextEditingController controller, String label) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: TextField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      onSubmitted: (_) => _generate(),
    ),
  );

  Widget _date(
    String label,
    TextEditingController controller,
    DateTime value,
    ValueChanged<DateTime> onChanged,
  ) => Expanded(
    child: DateInputField(
      label: label,
      controller: controller,
      initialDate: value,
      firstDate: DateTime(2000),
      lastDate: DateTime(2099),
      onChanged: (d) => setState(() => onChanged(DateUtils.dateOnly(d))),
    ),
  );

  Widget _filters() => _panel(
    child: ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Text(_report.name, style: _bold(18, _blue)),
        const SizedBox(height: 4),
        Text(_report.about),
        const SizedBox(height: 14),
        Text('Report Type', style: _bold()),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final type in _report.types)
              ChoiceChip(
                label: Text(type.label),
                selected: type == _type,
                onSelected: (_) => setState(() => _type = type),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Text('Date', style: _bold()),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final preset in _presets)
              ChoiceChip(
                label: Text(preset),
                selected: _range(preset) == (_from, _to),
                onSelected: (_) => setState(() {
                  final (from, to) = _range(preset);
                  _from = from;
                  _to = to;
                }),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _date('From Date', _fromCtrl, _from, (d) => _from = d),
            const SizedBox(width: 8),
            _date('To Date', _toCtrl, _to, (d) => _to = d),
          ],
        ),
        if (_type.userId != null)
          _input(_userCtrl, 'User Code (empty = all users)'),
        for (final field in _type.extraFields)
          _input(_extra[field]!, reportFieldLabels[field]!),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _generate,
          icon: const Icon(Icons.bar_chart),
          label: const Text('Generate Report'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(
                      context,
                    ).pushReplacementNamed(AppRoutes.dashboard),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 16),
                    label: const Text('Back'),
                  ),
                  Expanded(
                    child: Text(
                      'Reports',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w800,
                        fontSize: 20,
                        color: _blue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 90),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(width: 210, child: _groups()),
                    Expanded(child: _reports()),
                    SizedBox(width: 360, child: _filters()),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
