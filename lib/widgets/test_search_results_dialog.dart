import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

typedef TestItem = (String, String, String, String, String);
typedef IndexedTestItem = (int, TestItem);

class TestSearchResultsDialog extends StatefulWidget {
  const TestSearchResultsDialog({
    super.key,
    required this.controller,
    required this.items,
    required this.matches,
    required this.priceByServiceId,
  });

  final TextEditingController controller;
  final List<TestItem> items;
  final List<IndexedTestItem> matches;
  final Map<String, String> priceByServiceId;

  @override
  State<TestSearchResultsDialog> createState() =>
      _TestSearchResultsDialogState();
}

class _TestSearchResultsDialogState extends State<TestSearchResultsDialog> {
  late final TextEditingController _filterCtrl;
  late final FocusNode _filterFocusNode;
  late final List<IndexedTestItem> _allItems;
  late List<IndexedTestItem> _filtered;
  int _selected = 0;

  @override
  void initState() {
    super.initState();
    _filterCtrl = TextEditingController(text: widget.controller.text.trim());
    _filterFocusNode = FocusNode();
    _allItems = [
      for (var i = 0; i < widget.items.length; i++) (i, widget.items[i]),
    ];
    _filtered = List<IndexedTestItem>.from(widget.matches);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _filterFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _filterCtrl.dispose();
    _filterFocusNode.dispose();
    super.dispose();
  }

  void _onFilterChanged(String value) {
    final query = value.trim().toLowerCase();
    _filtered = _allItems.where((match) {
      final test = match.$2;
      return _matchesQuery(
        query,
        [
          test.$1,
          test.$2,
          test.$3,
          test.$4,
          widget.priceByServiceId[test.$3] ?? '',
        ],
      );
    }).toList();

    if (_filtered.isEmpty) {
      _selected = 0;
    } else if (_selected >= _filtered.length) {
      _selected = _filtered.length - 1;
    }

    setState(() {});
  }

  bool _matchesQuery(String query, List<String> fields) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;

    final words = q.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return true;

    final haystack = fields.join(' ').toLowerCase();
    return words.every(haystack.contains);
  }

  void _submitSelectedResult() {
    if (_filtered.isEmpty) return;
    Navigator.of(context).pop(_filtered[_selected].$1);
  }

  void _moveSelection(int delta) {
    if (_filtered.isEmpty) return;
    var next = (_selected + delta) % _filtered.length;
    if (next < 0) next += _filtered.length;
    setState(() => _selected = next);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Shortcuts(
        shortcuts: {
          LogicalKeySet(LogicalKeyboardKey.arrowDown): const _TestNavIntent(1),
          LogicalKeySet(LogicalKeyboardKey.arrowUp): const _TestNavIntent(-1),
          LogicalKeySet(LogicalKeyboardKey.enter): const _TestSelectIntent(),
          LogicalKeySet(LogicalKeyboardKey.escape): const _TestCancelIntent(),
        },
        child: Actions(
          actions: {
            _TestNavIntent: CallbackAction<_TestNavIntent>(
              onInvoke: (intent) {
                _moveSelection(intent.delta);
                return null;
              },
            ),
            _TestSelectIntent: CallbackAction<_TestSelectIntent>(
              onInvoke: (_) {
                _submitSelectedResult();
                return null;
              },
            ),
            _TestCancelIntent: CallbackAction<_TestCancelIntent>(
              onInvoke: (_) {
                Navigator.of(context).pop(null);
                return null;
              },
            ),
          },
          child: Focus(
            autofocus: true,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: 640,
                maxWidth: 860,
                maxHeight: 500,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                    child: TextField(
                      controller: _filterCtrl,
                      focusNode: _filterFocusNode,
                      autofocus: true,
                      decoration: InputDecoration(
                        labelText: 'Search Test',
                        hintText: 'Type test name or service ID',
                        isDense: true,
                        prefixIcon: const Icon(Icons.search, size: 18),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onChanged: _onFilterChanged,
                      onSubmitted: (_) => _submitSelectedResult(),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    color: const Color(0xFFF2F5FA),
                    child: Row(
                      children: [
                        const SizedBox(width: 22),
                        Expanded(
                          flex: 2,
                          child: Text(
                            'Service ID',
                            style: GoogleFonts.manrope(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 4,
                          child: Text(
                            'Service Name',
                            style: GoogleFonts.manrope(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            'Department',
                            style: GoogleFonts.manrope(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            'Price',
                            textAlign: TextAlign.right,
                            style: GoogleFonts.manrope(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: _filtered.isEmpty
                        ? Center(
                            child: Text(
                              'No tests found',
                              style: GoogleFonts.manrope(
                                fontWeight: FontWeight.w700,
                                color: Colors.black54,
                              ),
                            ),
                          )
                        : ListView.separated(
                            itemCount: _filtered.length,
                            separatorBuilder: (_, _) => const Divider(height: 1),
                            itemBuilder: (_, index) {
                              final active = index == _selected;
                              final test = _filtered[index].$2;
                              final price =
                                  widget.priceByServiceId[test.$3] ?? '0';
                              return Material(
                                color: active
                                    ? const Color(0xFFEFF4FF)
                                    : Colors.white,
                                child: InkWell(
                                  onTap: () => Navigator.of(
                                    context,
                                  ).pop(_filtered[index].$1),
                                  onHover: (_) =>
                                      setState(() => _selected = index),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 9,
                                    ),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 22,
                                          child: active
                                              ? const Icon(
                                                  Icons.play_arrow,
                                                  size: 16,
                                                  color: Color(0xFF16A34A),
                                                )
                                              : null,
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            test.$3,
                                            style: GoogleFonts.manrope(
                                              fontWeight: active
                                                  ? FontWeight.w800
                                                  : FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 4,
                                          child: Text(
                                            test.$1,
                                            style: GoogleFonts.manrope(
                                              fontWeight: active
                                                  ? FontWeight.w800
                                                  : FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 3,
                                          child: Text(
                                            test.$2,
                                            style: GoogleFonts.manrope(
                                              color: Colors.black87,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            price,
                                            textAlign: TextAlign.right,
                                            style: GoogleFonts.manrope(
                                              fontWeight: active
                                                  ? FontWeight.w800
                                                  : FontWeight.w700,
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
          ),
        ),
      ),
    );
  }
}

class _TestNavIntent extends Intent {
  const _TestNavIntent(this.delta);
  final int delta;
}

class _TestSelectIntent extends Intent {
  const _TestSelectIntent();
}

class _TestCancelIntent extends Intent {
  const _TestCancelIntent();
}
