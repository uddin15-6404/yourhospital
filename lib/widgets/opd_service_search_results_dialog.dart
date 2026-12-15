import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

typedef OpdServiceItem = (String, String, String, String, String);
typedef IndexedOpdServiceItem = (int, OpdServiceItem);

class OpdServiceSearchResultsDialog extends StatefulWidget {
  const OpdServiceSearchResultsDialog({
    super.key,
    required this.controller,
    required this.items,
    required this.matches,
    required this.priceByServiceId,
    this.category = 'OPD',
  });

  final TextEditingController controller;
  final List<OpdServiceItem> items;
  final List<IndexedOpdServiceItem> matches;
  final Map<String, String> priceByServiceId;
  final String category;

  @override
  State<OpdServiceSearchResultsDialog> createState() =>
      _OpdServiceSearchResultsDialogState();
}

class _OpdServiceSearchResultsDialogState
    extends State<OpdServiceSearchResultsDialog> {
  late final TextEditingController _filterCtrl;
  late final FocusNode _filterFocusNode;
  late final List<IndexedOpdServiceItem> _allItems;
  late List<IndexedOpdServiceItem> _filtered;
  int _selected = 0;

  @override
  void initState() {
    super.initState();
    _filterCtrl = TextEditingController(text: widget.controller.text.trim());
    _filterFocusNode = FocusNode();
    _allItems = [
      for (var i = 0; i < widget.items.length; i++) (i, widget.items[i]),
    ];
    _filtered = List<IndexedOpdServiceItem>.from(widget.matches);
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
      final service = match.$2;
      return _matchesQuery(query, [
        service.$1,
        service.$2,
        service.$3,
        service.$4,
        widget.priceByServiceId[service.$3] ?? '',
      ]);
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
          LogicalKeySet(LogicalKeyboardKey.arrowDown): const _OpdNavIntent(1),
          LogicalKeySet(LogicalKeyboardKey.arrowUp): const _OpdNavIntent(-1),
          LogicalKeySet(LogicalKeyboardKey.enter): const _OpdSelectIntent(),
          LogicalKeySet(LogicalKeyboardKey.escape): const _OpdCancelIntent(),
        },
        child: Actions(
          actions: {
            _OpdNavIntent: CallbackAction<_OpdNavIntent>(
              onInvoke: (intent) {
                _moveSelection(intent.delta);
                return null;
              },
            ),
            _OpdSelectIntent: CallbackAction<_OpdSelectIntent>(
              onInvoke: (_) {
                _submitSelectedResult();
                return null;
              },
            ),
            _OpdCancelIntent: CallbackAction<_OpdCancelIntent>(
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
                        labelText: 'Search ${widget.category} Service',
                        hintText:
                            'Type ${widget.category} service name or service ID',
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
                              'No ${widget.category} services found',
                              style: GoogleFonts.manrope(
                                fontWeight: FontWeight.w700,
                                color: Colors.black54,
                              ),
                            ),
                          )
                        : ListView.separated(
                            itemCount: _filtered.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 1),
                            itemBuilder: (_, index) {
                              final active = index == _selected;
                              final service = _filtered[index].$2;
                              final price =
                                  widget.priceByServiceId[service.$3] ?? '0';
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
                                            service.$3,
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
                                            service.$1,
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
                                            service.$2,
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

class _OpdNavIntent extends Intent {
  const _OpdNavIntent(this.delta);
  final int delta;
}

class _OpdSelectIntent extends Intent {
  const _OpdSelectIntent();
}

class _OpdCancelIntent extends Intent {
  const _OpdCancelIntent();
}
