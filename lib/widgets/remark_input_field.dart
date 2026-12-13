import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Multiline remarks field with keyboard shortcuts:
/// - Enter: triggers onSubmit
/// - Shift+Enter: inserts newline
class RemarkInputField extends StatefulWidget {
  const RemarkInputField({
    super.key,
    required this.controller,
    required this.decoration,
    required this.onSubmit,
    this.focusNode,
    this.minLines = 2,
  });

  final TextEditingController controller;
  final InputDecoration decoration;
  final VoidCallback onSubmit;
  final FocusNode? focusNode;
  final int minLines;

  @override
  State<RemarkInputField> createState() => _RemarkInputFieldState();
}

class _RemarkInputFieldState extends State<RemarkInputField> {
  late final FocusNode _focusNode = widget.focusNode ?? FocusNode();

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void _insertNewline() {
    final selection = widget.controller.selection;
    final text = widget.controller.text;
    if (!selection.isValid) {
      widget.controller.text = '$text\n';
      widget.controller.selection = TextSelection.collapsed(offset: widget.controller.text.length);
      return;
    }
    final updated = text.replaceRange(selection.start, selection.end, '\n');
    final newOffset = selection.start + 1;
    widget.controller.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: newOffset),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: <ShortcutActivator, Intent>{
        const SingleActivator(LogicalKeyboardKey.enter): const _SubmitIntent(),
        const SingleActivator(LogicalKeyboardKey.enter, shift: true): const _NewlineIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _SubmitIntent: CallbackAction<_SubmitIntent>(onInvoke: (_) {
            widget.onSubmit();
            return null;
          }),
          _NewlineIntent: CallbackAction<_NewlineIntent>(onInvoke: (_) {
            _insertNewline();
            return null;
          }),
        },
        child: TextFormField(
          controller: widget.controller,
          focusNode: _focusNode,
          maxLines: null,
          minLines: widget.minLines,
          textInputAction: TextInputAction.newline,
          keyboardType: TextInputType.multiline,
          decoration: widget.decoration,
        ),
      ),
    );
  }
}

class _SubmitIntent extends Intent {
  const _SubmitIntent();
}

class _NewlineIntent extends Intent {
  const _NewlineIntent();
}
