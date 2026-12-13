import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Generic search input with built-in dialog and keyboard navigation.
class SearchInputField extends StatelessWidget {
  const SearchInputField({
    super.key,
    required this.controller,
    required this.decoration,
    required this.items,
    required this.onSelect,
    this.nextFocusOnEmpty,
    this.focusNode,
    this.width,
    this.autofocus = false,
    this.validator,
    this.dialogBuilder,
    this.openDialogOnEmptySubmit = false,
    this.onNonEmptySubmit,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final InputDecoration decoration;
  final List<(String, String, String, String, String)> items;
  final void Function(int index) onSelect;
  final FocusNode? nextFocusOnEmpty;
  final double? width;
  final bool autofocus;
  final FormFieldValidator<String>? validator;
  final bool openDialogOnEmptySubmit;
  final VoidCallback? onNonEmptySubmit;
  final Future<void> Function({
    required BuildContext context,
    required TextEditingController controller,
    required List<(String, String, String, String, String)> items,
    required void Function(int index) onSelect,
    required List<(int, (String, String, String, String, String))> matches,
  })?
  dialogBuilder;

  @override
  Widget build(BuildContext context) {
    void submitSearch() {
      if (controller.text.trim().isEmpty) {
        if (openDialogOnEmptySubmit) {
          _open(
            context: context,
            controller: controller,
            items: items,
            onSelect: onSelect,
            fieldFocusNode: focusNode,
            dialogBuilder: dialogBuilder,
            allowEmptyQuery: true,
          );
          return;
        }
        if (nextFocusOnEmpty != null) {
          FocusScope.of(context).requestFocus(nextFocusOnEmpty);
        }
        return;
      }
      if (onNonEmptySubmit != null) {
        onNonEmptySubmit!();
        return;
      }
      _open(
        context: context,
        controller: controller,
        items: items,
        onSelect: onSelect,
        fieldFocusNode: focusNode,
        dialogBuilder: dialogBuilder,
      );
    }

    final effectiveDecoration = decoration.copyWith(
      isDense: decoration.isDense ?? true,
      contentPadding:
          decoration.contentPadding ??
          const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      suffixIconConstraints:
          decoration.suffixIconConstraints ??
          const BoxConstraints(minHeight: 30, minWidth: 30),
    );

    final field = TextFormField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      textInputAction: TextInputAction.search,
      validator: validator,
      decoration: effectiveDecoration,
      onFieldSubmitted: (_) => submitSearch(),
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
          submitSearch();
          return KeyEventResult.handled;
        },
        child: field,
      ),
    );
  }

  static Future<void> _open({
    required BuildContext context,
    required TextEditingController controller,
    required List<(String, String, String, String, String)> items,
    required void Function(int index) onSelect,
    FocusNode? fieldFocusNode,
    Future<void> Function({
      required BuildContext context,
      required TextEditingController controller,
      required List<(String, String, String, String, String)> items,
      required void Function(int index) onSelect,
      required List<(int, (String, String, String, String, String))> matches,
    })?
    dialogBuilder,
    bool allowEmptyQuery = false,
  }) async {
    final query = controller.text.trim().toLowerCase();
    if (query.isEmpty && !allowEmptyQuery) return;
    final matches = <(int, (String, String, String, String, String))>[];
    for (var i = 0; i < items.length; i++) {
      final p = items[i];
      if (query.isEmpty ||
          _matchesQuery(query, [p.$1, p.$2, p.$3, p.$4, p.$5])) {
        matches.add((i, p));
      }
    }
    if (matches.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No matches found')));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (fieldFocusNode != null && fieldFocusNode.canRequestFocus) {
          fieldFocusNode.requestFocus();
          return;
        }
        FocusScope.of(context).requestFocus();
      });
      return;
    }

    if (dialogBuilder != null) {
      await dialogBuilder(
        context: context,
        controller: controller,
        items: items,
        onSelect: onSelect,
        matches: matches,
      );
      return;
    }

    int sel = 0;
    final detailCtrl = TextEditingController(text: controller.text.trim());
    final allItems = [for (var i = 0; i < items.length; i++) (i, items[i])];
    var filtered = List<(int, (String, String, String, String, String))>.from(
      matches,
    );
    int calcAge(String date) {
      try {
        final cleaned = date.replaceAll(',', '');
        final parts = cleaned.split(' ');
        if (parts.length != 3) return -1;
        const months = {
          'Jan': 1,
          'Feb': 2,
          'Mar': 3,
          'Apr': 4,
          'May': 5,
          'Jun': 6,
          'Jul': 7,
          'Aug': 8,
          'Sep': 9,
          'Oct': 10,
          'Nov': 11,
          'Dec': 12,
        };
        final month = months[parts[0]];
        if (month == null) return -1;
        final day = int.tryParse(parts[1]);
        final year = int.tryParse(parts[2]);
        if (day == null || year == null) return -1;
        final parsed = DateTime(year, month, day);
        final now = DateTime.now();
        var years = now.year - parsed.year;
        if (now.month < parsed.month ||
            (now.month == parsed.month && now.day < parsed.day)) {
          years--;
        }
        if (years < 0) years = 0;
        return years;
      } catch (_) {
        return -1;
      }
    }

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
                  final borderColor = Colors.grey.shade300;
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
                      minWidth: 840,
                      maxWidth: 980,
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
                              controller: detailCtrl,
                              autofocus: true,
                              style: GoogleFonts.manrope(
                                fontSize: 13,
                                color: Colors.black,
                                fontWeight: FontWeight.w700,
                              ),
                              decoration: InputDecoration(
                                labelText: 'Detail Search',
                                hintText:
                                    'Filter by code, name, contact, age/date, address',
                                isDense: true,
                                prefixIcon: const Icon(Icons.search, size: 18),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onChanged: (value) {
                                final q = value.trim().toLowerCase();
                                filtered = allItems.where((m) {
                                  final p = m.$2;
                                  return _matchesQuery(q, [
                                    p.$1,
                                    p.$2,
                                    p.$3,
                                    p.$4,
                                    p.$5,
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
                                      'Code/ID',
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
                                      'Contact',
                                      style: GoogleFonts.montserrat(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 1,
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
                                      'Age',
                                      style: GoogleFonts.montserrat(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 12),
                                    child: Text(
                                      'Address',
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
                            child: ListView.separated(
                              separatorBuilder: (_, _) => Divider(
                                height: 1,
                                color: Colors.grey.shade200,
                              ),
                              itemCount: filtered.length,
                              itemBuilder: (_, i) {
                                final active = i == sel;
                                final p = filtered[i].$2;
                                final ageVal = calcAge(p.$5);
                                final ageText = ageVal >= 0 ? '$ageVal' : 'N/A';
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
                                              padding: const EdgeInsets.only(
                                                right: 12,
                                              ),
                                              child: Text(
                                                p.$3,
                                                style: GoogleFonts.manrope(
                                                  fontWeight: active
                                                      ? FontWeight.w800
                                                      : FontWeight.w700,
                                                  color: Colors.black87,
                                                ),
                                                overflow: TextOverflow.ellipsis,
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
                                                p.$1,
                                                style: GoogleFonts.manrope(
                                                  fontWeight: active
                                                      ? FontWeight.w800
                                                      : FontWeight.w700,
                                                  color: Colors.black87,
                                                ),
                                                overflow: TextOverflow.ellipsis,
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
                                                p.$2,
                                                style: GoogleFonts.manrope(
                                                  color: Colors.grey.shade800,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 1,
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
                                                ageText,
                                                textAlign: TextAlign.center,
                                                style: GoogleFonts.manrope(
                                                  fontSize: 13,
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 3,
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                left: 12,
                                              ),
                                              child: Text(
                                                p.$4,
                                                style: GoogleFonts.manrope(
                                                  color: Colors.grey.shade800,
                                                ),
                                                overflow: TextOverflow.ellipsis,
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

  static Future<void> openSearchDialog({
    required BuildContext context,
    required TextEditingController controller,
    required List<(String, String, String, String, String)> items,
    required void Function(int index) onSelect,
    FocusNode? fieldFocusNode,
    Future<void> Function({
      required BuildContext context,
      required TextEditingController controller,
      required List<(String, String, String, String, String)> items,
      required void Function(int index) onSelect,
      required List<(int, (String, String, String, String, String))> matches,
    })?
    dialogBuilder,
    bool allowEmptyQuery = false,
  }) {
    return _open(
      context: context,
      controller: controller,
      items: items,
      onSelect: onSelect,
      fieldFocusNode: fieldFocusNode,
      dialogBuilder: dialogBuilder,
      allowEmptyQuery: allowEmptyQuery,
    );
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

/// Convenience wrapper for patient searching.
class PatientSearchInputField extends StatelessWidget {
  const PatientSearchInputField({
    super.key,
    required this.controller,
    required this.decoration,
    required this.patients,
    required this.onSelect,
    this.nextFocusOnEmpty,
    this.focusNode,
    this.width,
    this.autofocus = false,
    this.validator,
    this.onNonEmptySubmit,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final InputDecoration decoration;
  final List<(String, String, String, String, String)> patients;
  final void Function(int index) onSelect;
  final FocusNode? nextFocusOnEmpty;
  final double? width;
  final bool autofocus;
  final FormFieldValidator<String>? validator;
  final VoidCallback? onNonEmptySubmit;

  @override
  Widget build(BuildContext context) {
    return SearchInputField(
      controller: controller,
      decoration: decoration,
      items: patients,
      onSelect: onSelect,
      nextFocusOnEmpty: nextFocusOnEmpty,
      focusNode: focusNode,
      width: width,
      autofocus: autofocus,
      validator: validator,
      onNonEmptySubmit: onNonEmptySubmit,
    );
  }
}
