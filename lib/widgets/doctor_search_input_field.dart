import 'package:flutter/material.dart';

import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'patient_search_input_field.dart';

/// Doctor search input built on the generic [SearchInputField].
/// Expects tuples of (name, phone, code, department, designation).
class DoctorSearchInputField extends StatelessWidget {
  const DoctorSearchInputField({
    super.key,
    required this.controller,
    required this.decoration,
    required this.doctors,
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

  /// Tuple: (name, phone, code, department, title)
  final List<(String, String, String, String, String)> doctors;
  final void Function(int index) onSelect;
  final FocusNode? nextFocusOnEmpty;
  final double? width;
  final bool autofocus;
  final FormFieldValidator<String>? validator;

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
            tooltip: 'Search Doctor',
            onPressed: () => SearchInputField.openSearchDialog(
              context: context,
              controller: controller,
              items: doctors,
              onSelect: onSelect,
              dialogBuilder: _DoctorDialog.build,
            ),
          ),
    );

    return SearchInputField(
      controller: controller,
      decoration: effectiveDecoration,
      items: doctors,
      onSelect: onSelect,
      nextFocusOnEmpty: nextFocusOnEmpty,
      focusNode: focusNode,
      width: width,
      autofocus: autofocus,
      validator: validator,
      dialogBuilder: _DoctorDialog.build,
    );
  }
}

class _DoctorDialog {
  static Future<void> build({
    required BuildContext context,
    required TextEditingController controller,
    required List<(String, String, String, String, String)> items,
    required void Function(int index) onSelect,
    required List<(int, (String, String, String, String, String))> matches,
  }) async {
    int sel = 0;
    final filterCtrl = TextEditingController(text: controller.text.trim());
    final allItems = [for (var i = 0; i < items.length; i++) (i, items[i])];
    var filtered = List<(int, (String, String, String, String, String))>.from(
      matches,
    );
    final borderColor = Colors.grey.shade300;

    Widget arrowCell(bool active) => Container(
      width: 18,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border(right: BorderSide(color: borderColor)),
      ),
      child: active
          ? const Icon(Icons.play_arrow, size: 14, color: Color(0xFF16A34A))
          : const SizedBox.shrink(),
    );

    final picked = await showDialog<int>(
      context: context,
      builder: (ctx) {
        return Dialog(
          child: Shortcuts(
            shortcuts: {
              LogicalKeySet(LogicalKeyboardKey.arrowDown):
                  const _SearchNavIntent(1),
              LogicalKeySet(LogicalKeyboardKey.arrowUp): const _SearchNavIntent(
                -1,
              ),
              LogicalKeySet(LogicalKeyboardKey.enter):
                  const _SearchSelectIntent(),
              LogicalKeySet(LogicalKeyboardKey.escape):
                  const _SearchCancelIntent(),
            },
            child: Actions(
              actions: {
                _SearchNavIntent: CallbackAction<_SearchNavIntent>(
                  onInvoke: (intent) {
                    if (filtered.isEmpty) return null;
                    sel = (sel + intent.delta) % filtered.length;
                    if (sel < 0) sel += filtered.length;
                    (ctx as Element).markNeedsBuild();
                    return null;
                  },
                ),
                _SearchSelectIntent: CallbackAction<_SearchSelectIntent>(
                  onInvoke: (_) {
                    if (filtered.isEmpty) return null;
                    Navigator.of(ctx).pop(filtered[sel].$1);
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
                  return ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxHeight: 520,
                      minWidth: 700,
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
                              style: GoogleFonts.manrope(
                                fontSize: 13,
                                color: Colors.black,
                                fontWeight: FontWeight.w700,
                              ),
                              decoration: InputDecoration(
                                labelText: 'Search Doctor',
                                hintText:
                                    'Type code, doctor name, dept, phone or title',
                                isDense: true,
                                prefixIcon: const Icon(Icons.search, size: 18),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onChanged: (value) {
                                final q = value.trim().toLowerCase();
                                filtered = allItems.where((m) {
                                  final d = m.$2;
                                  return _matchesQuery(q, [
                                    d.$1,
                                    d.$2,
                                    d.$3,
                                    d.$4,
                                    d.$5,
                                  ]);
                                }).toList();
                                if (filtered.isEmpty) {
                                  sel = 0;
                                } else if (sel >= filtered.length) {
                                  sel = filtered.length - 1;
                                }
                                setState(() {});
                              },
                              onSubmitted: (_) {
                                if (filtered.isNotEmpty) {
                                  Navigator.of(ctx).pop(filtered[sel].$1);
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
                                Expanded(
                                  flex: 2,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      border: Border(
                                        right: BorderSide(color: borderColor),
                                      ),
                                    ),
                                    padding: const EdgeInsets.only(right: 12),
                                    child: Text(
                                      'Code',
                                      style: GoogleFonts.montserrat(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      border: Border(
                                        right: BorderSide(color: borderColor),
                                      ),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      'Name',
                                      style: GoogleFonts.montserrat(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      border: Border(
                                        right: BorderSide(color: borderColor),
                                      ),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      'Dept',
                                      style: GoogleFonts.montserrat(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      border: Border(
                                        right: BorderSide(color: borderColor),
                                      ),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      'Phone',
                                      style: GoogleFonts.montserrat(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 12),
                                    child: Text(
                                      'Title',
                                      style: GoogleFonts.montserrat(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 1),
                          Expanded(
                            child: filtered.isEmpty
                                ? Center(
                                    child: Text(
                                      'No doctors found',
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
                                      final active = i == sel;
                                      final d = filtered[i].$2;
                                      return Material(
                                        color: active
                                            ? Colors.blue.shade50
                                            : Colors.white,
                                        child: InkWell(
                                          onTap: () => Navigator.of(
                                            context,
                                          ).pop(filtered[i].$1),
                                          onHover: (_) {
                                            sel = i;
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
                                                Expanded(
                                                  flex: 2,
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      border: Border(
                                                        right: BorderSide(
                                                          color: borderColor,
                                                        ),
                                                      ),
                                                    ),
                                                    padding:
                                                        const EdgeInsets.only(
                                                          right: 12,
                                                        ),
                                                    child: Text(
                                                      d.$3,
                                                      style:
                                                          GoogleFonts.manrope(
                                                            fontWeight: active
                                                                ? FontWeight
                                                                      .w800
                                                                : FontWeight
                                                                      .w700,
                                                            color:
                                                                Colors.black87,
                                                          ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  flex: 3,
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      border: Border(
                                                        right: BorderSide(
                                                          color: borderColor,
                                                        ),
                                                      ),
                                                    ),
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 12,
                                                        ),
                                                    child: Text(
                                                      d.$1,
                                                      style:
                                                          GoogleFonts.manrope(
                                                            fontWeight: active
                                                                ? FontWeight
                                                                      .w800
                                                                : FontWeight
                                                                      .w700,
                                                            color:
                                                                Colors.black87,
                                                          ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  flex: 2,
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      border: Border(
                                                        right: BorderSide(
                                                          color: borderColor,
                                                        ),
                                                      ),
                                                    ),
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 12,
                                                        ),
                                                    child: Text(
                                                      d.$4,
                                                      style:
                                                          GoogleFonts.manrope(
                                                            color: Colors
                                                                .grey
                                                                .shade800,
                                                          ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  flex: 2,
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      border: Border(
                                                        right: BorderSide(
                                                          color: borderColor,
                                                        ),
                                                      ),
                                                    ),
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 12,
                                                        ),
                                                    child: Text(
                                                      d.$2,
                                                      style:
                                                          GoogleFonts.manrope(
                                                            color: Colors
                                                                .grey
                                                                .shade800,
                                                          ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  flex: 2,
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                          left: 12,
                                                        ),
                                                    child: Text(
                                                      d.$5,
                                                      style:
                                                          GoogleFonts.manrope(
                                                            color: Colors
                                                                .grey
                                                                .shade800,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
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

    if (picked != null && picked >= 0 && picked < items.length) {
      onSelect(picked);
    }
  }

  static bool _matchesQuery(String query, List<String> fields) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;

    final words = q.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return true;

    final haystack = fields.join(' ').toLowerCase();
    return words.every(haystack.contains);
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
