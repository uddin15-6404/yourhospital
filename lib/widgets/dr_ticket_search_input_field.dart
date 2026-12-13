import 'package:flutter/material.dart';

import 'patient_search_input_field.dart';

/// Search field for doctor tickets (code/name/date/fee/notes).
class DrTicketSearchInputField extends StatelessWidget {
  const DrTicketSearchInputField({
    super.key,
    required this.controller,
    required this.decoration,
    required this.tickets,
    required this.onSelect,
    this.focusNode,
    this.nextFocusOnEmpty,
    this.width,
    this.autofocus = false,
    this.validator,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final InputDecoration decoration;
  final List<(String, String, String, String, String)> tickets;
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
      focusNode: focusNode,
      decoration: effectiveDecoration,
      items: tickets,
      onSelect: onSelect,
      nextFocusOnEmpty: nextFocusOnEmpty,
      width: width,
      autofocus: autofocus,
      validator: validator,
    );
  }
}
