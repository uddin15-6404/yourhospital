import 'package:flutter/material.dart';
import 'patient_search_input_field.dart';

/// Incharge search input using the generic SearchInputField.
/// Tuple structure: (name, phone, code, department, title).
class InchargeSearchInputField extends StatelessWidget {
  const InchargeSearchInputField({
    super.key,
    required this.controller,
    required this.decoration,
    required this.incharges,
    required this.onSelect,
    this.nextFocusOnEmpty,
    this.focusNode,
    this.width,
    this.autofocus = false,
    this.validator,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final InputDecoration decoration;
  final List<(String, String, String, String, String)> incharges;
  final void Function(int index) onSelect;
  final FocusNode? nextFocusOnEmpty;
  final double? width;
  final bool autofocus;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    final effectiveDecoration = decoration.copyWith(
      isDense: decoration.isDense ?? true,
      contentPadding: decoration.contentPadding ?? const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      suffixIconConstraints:
          decoration.suffixIconConstraints ?? const BoxConstraints(minHeight: 36, minWidth: 36),
    );

    return SearchInputField(
      controller: controller,
      decoration: effectiveDecoration,
      items: incharges,
      onSelect: onSelect,
      nextFocusOnEmpty: nextFocusOnEmpty,
      focusNode: focusNode,
      width: width,
      autofocus: autofocus,
      validator: validator,
    );
  }
}
