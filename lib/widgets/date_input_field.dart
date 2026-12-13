import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DateInputField extends StatefulWidget {
  const DateInputField({
    super.key,
    required this.label,
    required this.controller,
    required this.initialDate,
    this.firstDate,
    this.lastDate,
    this.onChanged,
    this.nextFocus,
    this.focusNode,
    this.hintText = 'dd-MMM-yyyy',
    this.enabled = true,
  });

  final String label;
  final TextEditingController controller;
  final DateTime initialDate;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final ValueChanged<DateTime>? onChanged;
  final FocusNode? nextFocus;
  final FocusNode? focusNode;
  final String hintText;
  final bool enabled;

  @override
  State<DateInputField> createState() => _DateInputFieldState();
}

class _DateInputFieldState extends State<DateInputField> {
  late DateTime _value;
  bool _pickerOpen = false;
  late FocusNode _focus;
  late bool _ownsFocusNode;
  int _segment = 0; // 0=day,1=month,2=year
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _ownsFocusNode = widget.focusNode == null;
    _focus = widget.focusNode ?? FocusNode();
    _focus.addListener(_handleFocusChange);
    _value = widget.initialDate;
    widget.controller.text = _format(_value);
  }

  @override
  void didUpdateWidget(covariant DateInputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialDate != widget.initialDate) {
      _value = widget.initialDate;
      widget.controller.text = _format(_value);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_handleFocusChange);
    if (_ownsFocusNode) _focus.dispose();
    super.dispose();
  }

  String _format(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}-${_months[d.month - 1]}-${d.year}';
  String _formatFriendly(DateTime d) =>
      '${_weekdayNames[d.weekday - 1]}, ${_months[d.month - 1]} ${d.day}';

  static const _months = [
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
  static const _weekdayNames = [
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];

  Future<void> _pick() async {
    if (_pickerOpen) return;
    _pickerOpen = true;
    try {
      final picked = await _showStyledPicker(
        context: context,
        initialDate: _value,
        firstDate: widget.firstDate ?? DateTime(1900),
        lastDate: widget.lastDate ?? DateTime(DateTime.now().year + 5),
      );
      if (picked != null) {
        _setDate(picked);
        _requestNextFocus();
        _segment = 0;
        _selectSegment();
      }
    } finally {
      _pickerOpen = false;
    }
  }

  Future<DateTime?> _showStyledPicker({
    required BuildContext context,
    required DateTime initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
  }) {
    return showDialog<DateTime>(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) {
        DateTime temp = initialDate;
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),
          child: StatefulBuilder(
            builder: (ctx, setState) {
              final headerStyle = Theme.of(ctx).textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              );
              final dateStyle = Theme.of(ctx).textTheme.headlineMedium
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800);
              return ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: 520,
                  maxWidth: 620,
                  minHeight: 420,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 160,
                      color: const Color(0xFF3F51B5),
                      padding: const EdgeInsets.fromLTRB(16, 18, 12, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('SELECT DATE', style: headerStyle),
                              const SizedBox(height: 24),
                              Text(_formatFriendly(temp), style: dateStyle),
                            ],
                          ),
                          const Icon(
                            Icons.edit_calendar,
                            color: Colors.white70,
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: CalendarDatePicker(
                        initialDate: temp,
                        firstDate: firstDate,
                        lastDate: lastDate,
                        onDateChanged: (d) {
                          temp = d;
                          Navigator.of(dialogCtx).pop(d);
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _togglePicker() {
    if (_pickerOpen) {
      Navigator.of(context, rootNavigator: true).maybePop();
      _pickerOpen = false;
    } else {
      _pick();
    }
  }

  void _setDate(DateTime d) {
    setState(() => _value = d);
    widget.controller.text = _format(d);
    _dirty = _value != widget.initialDate;
    widget.onChanged?.call(d);
    _selectSegment();
  }

  void _adjustForSegment(int delta) {
    DateTime next;
    switch (_segment) {
      case 0: // day
        next = _value.add(Duration(days: delta));
        break;
      case 1: // month
        final newMonth = _value.month + delta;
        final yearOffset = (newMonth - 1) ~/ 12;
        final month = ((newMonth - 1) % 12) + 1;
        final day = _value.day.clamp(
          1,
          _daysInMonth(_value.year + yearOffset, month),
        );
        next = DateTime(_value.year + yearOffset, month, day);
        break;
      default: // year
        final day = _value.day.clamp(
          1,
          _daysInMonth(_value.year + delta, _value.month),
        );
        next = DateTime(_value.year + delta, _value.month, day);
    }
    _setDate(next);
  }

  int _daysInMonth(int year, int month) {
    final beginningNextMonth = (month == 12)
        ? DateTime(year + 1, 1, 1)
        : DateTime(year, month + 1, 1);
    return beginningNextMonth.subtract(const Duration(days: 1)).day;
  }

  void _selectSegment() {
    final text = widget.controller.text;
    if (text.length < 11) return;
    int start, end;
    switch (_segment) {
      case 0:
        start = 0;
        end = 2;
        break;
      case 1:
        start = 3;
        end = 6;
        break;
      default:
        start = 7;
        end = text.length;
    }
    widget.controller.selection = TextSelection(
      baseOffset: start,
      extentOffset: end,
    );
  }

  void _advanceSegment({required bool forward, bool moveNextOnEnd = false}) {
    final newIndex = forward
        ? (_segment + 1).clamp(0, 2)
        : (_segment - 1).clamp(0, 2);
    if (newIndex == _segment && moveNextOnEnd && forward) {
      _requestNextFocus();
    } else {
      _segment = newIndex;
      _selectSegment();
    }
  }

  void _requestNextFocus() {
    final node = widget.nextFocus;
    if (node != null && node.context != null && node.canRequestFocus) {
      FocusScope.of(node.context!).requestFocus(node);
    }
  }

  void _handleFocusChange() {
    if (_focus.hasFocus) {
      _segment = 0;
      _selectSegment();
    }
  }

  @override
  Widget build(BuildContext context) {
    final shortcuts = <LogicalKeySet, Intent>{
      LogicalKeySet(LogicalKeyboardKey.arrowUp): const _AdjIntent(1),
      LogicalKeySet(LogicalKeyboardKey.arrowDown): const _AdjIntent(-1),
      LogicalKeySet(LogicalKeyboardKey.space): const _TogglePickerIntent(),
      LogicalKeySet(LogicalKeyboardKey.arrowRight): const _SegNextIntent(),
      LogicalKeySet(LogicalKeyboardKey.arrowLeft): const _SegPrevIntent(),
      LogicalKeySet(LogicalKeyboardKey.tab): const _NextFieldIntent(),
      LogicalKeySet(LogicalKeyboardKey.enter): const _SegCycleIntent(),
      // Enter inside the dialog still confirms; outer enter cycles segments, then next field.
    };

    return Shortcuts(
      shortcuts: shortcuts,
      child: Actions(
        actions: {
          _AdjIntent: CallbackAction<_AdjIntent>(
            onInvoke: (i) {
              _adjustForSegment(i.delta);
              return null;
            },
          ),
          _TogglePickerIntent: CallbackAction<_TogglePickerIntent>(
            onInvoke: (_) {
              _togglePicker();
              return null;
            },
          ),
          _SegNextIntent: CallbackAction<_SegNextIntent>(
            onInvoke: (_) {
              _advanceSegment(forward: true);
              return null;
            },
          ),
          _SegPrevIntent: CallbackAction<_SegPrevIntent>(
            onInvoke: (_) {
              _advanceSegment(forward: false);
              return null;
            },
          ),
          _NextFieldIntent: CallbackAction<_NextFieldIntent>(
            onInvoke: (_) {
              _requestNextFocus();
              return null;
            },
          ),
          _SegCycleIntent: CallbackAction<_SegCycleIntent>(
            onInvoke: (_) {
              _requestNextFocus();
              return null;
            },
          ),
        },
        child: TextFormField(
          focusNode: _focus,
          controller: widget.controller,
          readOnly: true,
          showCursor: false,
          enabled: widget.enabled,
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hintText,
            isDense: true,
            visualDensity: const VisualDensity(
              horizontal: -0.5,
              vertical: -0.5,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            filled: true,
            fillColor: _dirty
                ? const Color(0xFFF6D9D9)
                : const Color(0xFFF1F4F8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: _dirty ? const Color(0xFFE0A8A8) : Colors.grey.shade300,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: _dirty ? const Color(0xFFE0A8A8) : Colors.grey.shade300,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: _dirty ? const Color(0xFFDD7E7E) : Colors.blue.shade300,
                width: 1.1,
              ),
            ),
            suffixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            suffixIcon: const SizedBox.shrink(),
          ),
          style: TextStyle(
            fontSize: 14,
            fontWeight: _dirty ? FontWeight.w800 : FontWeight.w600,
            color: Colors.black87,
          ),
          onTap: _pick,
          onFieldSubmitted: (_) => _requestNextFocus(),
          onTapOutside: (_) => _selectSegment(),
          onChanged: (_) => _selectSegment(),
          onEditingComplete: () => _selectSegment(),
        ),
      ),
    );
  }
}

class _AdjIntent extends Intent {
  const _AdjIntent(this.delta);
  final int delta;
}

class _SegNextIntent extends Intent {
  const _SegNextIntent();
}

class _SegPrevIntent extends Intent {
  const _SegPrevIntent();
}

class _NextFieldIntent extends Intent {
  const _NextFieldIntent();
}

class _TogglePickerIntent extends Intent {
  const _TogglePickerIntent();
}

class _SegCycleIntent extends Intent {
  const _SegCycleIntent();
}
