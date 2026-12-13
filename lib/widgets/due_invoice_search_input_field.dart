import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Standalone search field for due invoices.
/// Tuple: (invoiceNo, date, total, paid, due)
class DueInvoiceSearchInputField extends StatelessWidget {
  const DueInvoiceSearchInputField({
    super.key,
    required this.controller,
    required this.decoration,
    required this.invoices,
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
  final List<(String, String, String, String, String)> invoices;
  final void Function(int index) onSelect;
  final FocusNode? nextFocusOnEmpty;
  final double? width;
  final bool autofocus;
  final FormFieldValidator<String>? validator;

  Future<void> _openDialog(BuildContext context) async {
    final query = controller.text.trim().toLowerCase();
    final allItems = [
      for (var i = 0; i < invoices.length; i++) (i, invoices[i]),
    ];
    var filtered = allItems
        .where((item) => query.isEmpty || _matchesQuery(query, item.$2))
        .toList();

    int selected = 0;
    final filterCtrl = TextEditingController(text: controller.text.trim());
    final borderColor = Colors.grey.shade300;

    final picked = await showDialog<int>(
      context: context,
      builder: (ctx) {
        return Dialog(
          child: Shortcuts(
            shortcuts: {
              LogicalKeySet(LogicalKeyboardKey.arrowDown): const _SearchNavIntent(
                1,
              ),
              LogicalKeySet(LogicalKeyboardKey.arrowUp): const _SearchNavIntent(
                -1,
              ),
              LogicalKeySet(LogicalKeyboardKey.enter): const _SearchSelectIntent(),
              LogicalKeySet(LogicalKeyboardKey.numpadEnter):
                  const _SearchSelectIntent(),
              LogicalKeySet(LogicalKeyboardKey.escape):
                  const _SearchCancelIntent(),
            },
            child: Actions(
              actions: {
                _SearchNavIntent: CallbackAction<_SearchNavIntent>(
                  onInvoke: (intent) {
                    if (filtered.isEmpty) return null;
                    selected = (selected + intent.delta) % filtered.length;
                    if (selected < 0) selected += filtered.length;
                    (ctx as Element).markNeedsBuild();
                    return null;
                  },
                ),
                _SearchSelectIntent: CallbackAction<_SearchSelectIntent>(
                  onInvoke: (_) {
                    if (filtered.isEmpty) return null;
                    Navigator.of(ctx).pop(filtered[selected].$1);
                    return null;
                  },
                ),
                _SearchCancelIntent: CallbackAction<_SearchCancelIntent>(
                  onInvoke: (_) {
                    Navigator.of(ctx).pop(null);
                    return null;
                  },
                ),
              },
              child: StatefulBuilder(
                builder: (context, setState) {
                  Widget arrowCell(bool active) => Container(
                    width: 18,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border(right: BorderSide(color: borderColor)),
                    ),
                    child: active
                        ? const Icon(
                            Icons.play_arrow,
                            size: 14,
                            color: Color(0xFF16A34A),
                          )
                        : const SizedBox.shrink(),
                  );

                  return ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxHeight: 520,
                      minWidth: 760,
                      maxWidth: 920,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.blueGrey.shade100),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                            child: TextField(
                              controller: filterCtrl,
                              autofocus: true,
                              decoration: InputDecoration(
                                labelText: 'Invoice Search',
                                hintText: 'Type invoice/date/amount',
                                isDense: true,
                                prefixIcon: const Icon(Icons.search, size: 18),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onChanged: (value) {
                                final q = value.trim().toLowerCase();
                                filtered = allItems
                                    .where(
                                      (item) =>
                                          q.isEmpty ||
                                          _matchesQuery(q, item.$2),
                                    )
                                    .toList();
                                if (filtered.isEmpty) {
                                  selected = 0;
                                } else if (selected >= filtered.length) {
                                  selected = filtered.length - 1;
                                }
                                setState(() {});
                              },
                              onSubmitted: (_) {
                                if (filtered.isNotEmpty) {
                                  Navigator.of(ctx).pop(filtered[selected].$1);
                                }
                              },
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(10),
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 18,
                                  decoration: BoxDecoration(
                                    border: Border(
                                      right: BorderSide(color: borderColor),
                                    ),
                                  ),
                                ),
                                _headerCell(
                                  'Invoice',
                                  flex: 3,
                                  borderColor: borderColor,
                                ),
                                _headerCell(
                                  'Date',
                                  flex: 2,
                                  borderColor: borderColor,
                                ),
                                _headerCell(
                                  'Total',
                                  flex: 2,
                                  borderColor: borderColor,
                                ),
                                _headerCell(
                                  'Paid',
                                  flex: 2,
                                  borderColor: borderColor,
                                ),
                                _headerCell('Due', flex: 2),
                              ],
                            ),
                          ),
                          const Divider(height: 1),
                          Expanded(
                            child: filtered.isEmpty
                                ? Center(
                                    child: Text(
                                      'No invoices found',
                                      style: GoogleFonts.manrope(
                                        fontWeight: FontWeight.w700,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    separatorBuilder: (_, _) => Divider(
                                      height: 1,
                                      color: Colors.grey.shade200,
                                    ),
                                    itemCount: filtered.length,
                                    itemBuilder: (_, i) {
                                      final active = i == selected;
                                      final inv = filtered[i].$2;
                                      return Material(
                                        color: active
                                            ? Colors.blue.shade50
                                            : Colors.white,
                                        child: InkWell(
                                          onTap: () => Navigator.of(
                                            ctx,
                                          ).pop(filtered[i].$1),
                                          onHover: (_) {
                                            selected = i;
                                            setState(() {});
                                          },
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 18,
                                              vertical: 8,
                                            ),
                                            child: Row(
                                              children: [
                                                arrowCell(active),
                                                _dataCell(
                                                  inv.$1,
                                                  flex: 3,
                                                  borderColor: borderColor,
                                                  bold: true,
                                                  active: active,
                                                ),
                                                _dataCell(
                                                  inv.$2,
                                                  flex: 2,
                                                  borderColor: borderColor,
                                                ),
                                                _dataCell(
                                                  inv.$3,
                                                  flex: 2,
                                                  borderColor: borderColor,
                                                  alignRight: true,
                                                ),
                                                _dataCell(
                                                  inv.$4,
                                                  flex: 2,
                                                  borderColor: borderColor,
                                                  alignRight: true,
                                                ),
                                                _dataCell(
                                                  inv.$5,
                                                  flex: 2,
                                                  alignRight: true,
                                                  color: Colors.red.shade700,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );

    if (picked != null && picked >= 0 && picked < invoices.length) {
      onSelect(picked);
    } else if (nextFocusOnEmpty != null) {
      nextFocusOnEmpty!.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveDecoration = decoration.copyWith(
      isDense: decoration.isDense ?? true,
      contentPadding:
          decoration.contentPadding ??
          const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      suffixIconConstraints:
          decoration.suffixIconConstraints ??
          const BoxConstraints(minHeight: 36, minWidth: 36),
      suffixIcon:
          decoration.suffixIcon ??
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _openDialog(context),
          ),
    );

    final field = TextFormField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      textInputAction: TextInputAction.search,
      validator: validator,
      decoration: effectiveDecoration,
      onFieldSubmitted: (_) => _openDialog(context),
    );

    return SizedBox(
      width: width ?? double.infinity,
      child: Focus(
        onKeyEvent: (_, event) {
          if (event is! KeyDownEvent) return KeyEventResult.ignored;
          final key = event.logicalKey;
          final isEnter =
              key == LogicalKeyboardKey.enter ||
              key == LogicalKeyboardKey.numpadEnter;
          if (!isEnter) return KeyEventResult.ignored;
          _openDialog(context);
          return KeyEventResult.handled;
        },
        child: field,
      ),
    );
  }

  static bool _matchesQuery(
    String query,
    (String, String, String, String, String) invoice,
  ) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final values = [invoice.$1, invoice.$2, invoice.$3, invoice.$4, invoice.$5];
    final haystack = values.join(' ').toLowerCase();
    final words = q.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    return words.every(haystack.contains);
  }

  static Widget _headerCell(
    String text, {
    required int flex,
    Color? borderColor,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        decoration: borderColor == null
            ? null
            : BoxDecoration(
                border: Border(right: BorderSide(color: borderColor)),
              ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          text,
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  static Widget _dataCell(
    String text, {
    required int flex,
    Color? borderColor,
    bool alignRight = false,
    bool bold = false,
    bool active = false,
    Color? color,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        decoration: borderColor == null
            ? null
            : BoxDecoration(
                border: Border(right: BorderSide(color: borderColor)),
              ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          text,
          textAlign: alignRight ? TextAlign.right : TextAlign.left,
          style: GoogleFonts.manrope(
            fontWeight: bold || active ? FontWeight.w800 : FontWeight.w700,
            color: color ?? Colors.black87,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

class _SearchNavIntent extends Intent {
  const _SearchNavIntent(this.delta);
  final int delta;
}

class _SearchSelectIntent extends Intent {
  const _SearchSelectIntent();
}

class _SearchCancelIntent extends Intent {
  const _SearchCancelIntent();
}
