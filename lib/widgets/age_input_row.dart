import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AgeInputRow extends StatelessWidget {
  const AgeInputRow({
    super.key,
    required this.yearCtrl,
    required this.monthCtrl,
    required this.dayCtrl,
    required this.yearNode,
    required this.monthNode,
    required this.dayNode,
    required this.decoration,
    this.onChanged,
    this.nextFocus,
    this.labelStyle,
    this.labelText = 'Age *',
  });

  final TextEditingController yearCtrl;
  final TextEditingController monthCtrl;
  final TextEditingController dayCtrl;
  final FocusNode yearNode;
  final FocusNode monthNode;
  final FocusNode dayNode;
  final FocusNode? nextFocus;
  final void Function()? onChanged;
  final InputDecoration Function(String label) decoration;
  final TextStyle? labelStyle;
  final String labelText;

  @override
  Widget build(BuildContext context) {
    Widget box(
      String label,
      TextEditingController ctrl,
      FocusNode node,
      FocusNode next,
      int maxValue,
    ) {
      return SizedBox(
        width: 64,
        child: Shortcuts(
          shortcuts: {
            LogicalKeySet(LogicalKeyboardKey.arrowUp): const _AgeAdjustIntent(
              1,
            ),
            LogicalKeySet(LogicalKeyboardKey.arrowDown): const _AgeAdjustIntent(
              -1,
            ),
          },
          child: Actions(
            actions: {
              _AgeAdjustIntent: CallbackAction<_AgeAdjustIntent>(
                onInvoke: (intent) {
                  final current = int.tryParse(ctrl.text) ?? 0;
                  final nextVal = (current + intent.delta).clamp(0, maxValue);
                  _setNormalizedValue(ctrl, nextVal);
                  onChanged?.call();
                  return null;
                },
              ),
            },
            child: TextFormField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(maxValue >= 100 ? 3 : 2),
              ],
              focusNode: node,
              textInputAction: TextInputAction.next,
              textAlign: TextAlign.center,
              onFieldSubmitted: (_) =>
                  FocusScope.of(context).requestFocus(next),
              onChanged: (_) {
                _normalizeAndClamp(ctrl, maxValue);
                onChanged?.call();
              },
              decoration: decoration(label).copyWith(
                labelText: null,
                hintText: label,
                floatingLabelBehavior: FloatingLabelBehavior.never,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (labelStyle != null)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Text(labelText, style: labelStyle),
          ),
        box('Y', yearCtrl, yearNode, monthNode, 200),
        const SizedBox(width: 10),
        box('M', monthCtrl, monthNode, dayNode, 12),
        const SizedBox(width: 10),
        box('D', dayCtrl, dayNode, nextFocus ?? dayNode, 31),
      ],
    );
  }

  void _normalizeAndClamp(TextEditingController ctrl, int maxValue) {
    final text = ctrl.text;
    if (text.isEmpty) return;
    final value = int.tryParse(text);
    if (value == null) return;
    final clamped = value.clamp(0, maxValue);
    if (clamped.toString() != text) {
      _setNormalizedValue(ctrl, clamped);
    }
  }

  void _setNormalizedValue(TextEditingController ctrl, int value) {
    ctrl.text = value.toString();
    ctrl.selection = TextSelection.collapsed(offset: ctrl.text.length);
  }
}

class _AgeAdjustIntent extends Intent {
  const _AgeAdjustIntent(this.delta);
  final int delta;
}
