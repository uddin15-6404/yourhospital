import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'date_input_field.dart';

/// Specialized search input for Invoices with built-in results dialog.
class InvoiceSearchInputField extends StatelessWidget {
  const InvoiceSearchInputField({
    super.key,
    required this.controller,
    required this.decoration,
    required this.invoices,
    required this.onSelect,
    this.focusNode,
    this.nextFocusOnEmpty,
    this.width,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final InputDecoration decoration;
  final List<Map<String, dynamic>> invoices;
  final void Function(Map<String, dynamic> invoice) onSelect;
  final FocusNode? nextFocusOnEmpty;
  final double? width;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    void submitSearch() {
      if (controller.text.trim().isEmpty) {
        if (nextFocusOnEmpty != null) {
          FocusScope.of(context).requestFocus(nextFocusOnEmpty);
        }
        return;
      }
      _openSearchDialog(context);
    }

    return Focus(
      onKeyEvent: (_, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;
        if (event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.numpadEnter) {
          submitSearch();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        textInputAction: TextInputAction.search,
        decoration: decoration.copyWith(
          suffixIconConstraints: const BoxConstraints(
            minWidth: 0,
            minHeight: 0,
          ),
          suffixIcon: const SizedBox.shrink(),
        ),
        onFieldSubmitted: (_) => submitSearch(),
      ),
    );
  }

  void _openSearchDialog(BuildContext context) {
    final query = controller.text.trim().toLowerCase();
    final filtered = invoices.where((inv) {
      return inv['invoice'].toString().toLowerCase().contains(query) ||
          inv['patient'].toString().toLowerCase().contains(query) ||
          inv['pid'].toString().toLowerCase().contains(query);
    }).toList();

    if (filtered.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No matching invoices found')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => _InvoiceSearchDialog(
        initialQuery: controller.text,
        allInvoices: invoices,
        onSelect: (selected) {
          Navigator.pop(ctx);
          onSelect(selected);
        },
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

class _InvoiceSearchDialog extends StatefulWidget {
  const _InvoiceSearchDialog({
    required this.initialQuery,
    required this.allInvoices,
    required this.onSelect,
  });

  final String initialQuery;
  final List<Map<String, dynamic>> allInvoices;
  final void Function(Map<String, dynamic> selected) onSelect;

  @override
  State<_InvoiceSearchDialog> createState() => _InvoiceSearchDialogState();
}

class _InvoiceSearchDialogState extends State<_InvoiceSearchDialog> {
  late TextEditingController _searchCtrl;
  late TextEditingController _dateCtrl;
  late List<Map<String, dynamic>> _filtered;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.initialQuery);
    _dateCtrl = TextEditingController(); // Empty date initially means all dates
    _performSearch();
  }

  void _performSearch() {
    final q = _searchCtrl.text.trim().toLowerCase();
    final d = _dateCtrl.text.trim();

    setState(() {
      _filtered = widget.allInvoices.where((inv) {
        final matchesQuery =
            inv['invoice'].toString().toLowerCase().contains(q) ||
            inv['patient'].toString().toLowerCase().contains(q) ||
            inv['pid'].toString().toLowerCase().contains(q);
        final matchesDate = d.isEmpty || inv['date'].toString().contains(d);
        return matchesQuery && matchesDate;
      }).toList();
      if (_selectedIndex >= _filtered.length) {
        _selectedIndex = _filtered.isEmpty ? 0 : _filtered.length - 1;
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _dateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 840, maxHeight: 520),
        child: Shortcuts(
          shortcuts: {
            LogicalKeySet(LogicalKeyboardKey.arrowDown): const _SearchNavIntent(
              1,
            ),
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
                  if (_filtered.isEmpty) return null;
                  setState(() {
                    _selectedIndex =
                        (_selectedIndex + intent.delta) % _filtered.length;
                    if (_selectedIndex < 0) _selectedIndex += _filtered.length;
                  });
                  return null;
                },
              ),
              _SearchSelectIntent: CallbackAction<_SearchSelectIntent>(
                onInvoke: (_) {
                  if (_filtered.isEmpty) return null;
                  widget.onSelect(_filtered[_selectedIndex]);
                  return null;
                },
              ),
              _SearchCancelIntent: CallbackAction<_SearchCancelIntent>(
                onInvoke: (_) {
                  Navigator.of(context).pop();
                  return null;
                },
              ),
            },
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blueGrey.shade100),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  // Search Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: _searchCtrl,
                            autofocus: true,
                            style: GoogleFonts.manrope(
                              fontSize: 13,
                              color: Colors.black,
                              fontWeight: FontWeight.w700,
                            ),
                            decoration: InputDecoration(
                              labelText: 'Invoice Search',
                              hintText: 'Search by Invoice, Patient, or PID',
                              prefixIcon: const Icon(Icons.search, size: 20),
                              isDense: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onChanged: (_) => _performSearch(),
                            onSubmitted: (_) {
                              if (_filtered.isNotEmpty) {
                                widget.onSelect(_filtered[_selectedIndex]);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: DateInputField(
                            label: 'Date',
                            controller: _dateCtrl,
                            initialDate: DateTime.now(),
                            onChanged: (_) => _performSearch(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Results Table Header
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(0),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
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
                        _buildHeaderCell(
                          'Invoice',
                          flex: 2,
                          borderColor: borderColor,
                        ),
                        _buildHeaderCell(
                          'Patient Name',
                          flex: 3,
                          borderColor: borderColor,
                        ),
                        _buildHeaderCell(
                          'PID',
                          flex: 2,
                          borderColor: borderColor,
                        ),
                        _buildHeaderCell(
                          'Date',
                          flex: 2,
                          borderColor: borderColor,
                          isLast: true,
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  // Results List
                  Expanded(
                    child: ListView.separated(
                      itemCount: _filtered.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final inv = _filtered[index];
                        final isSelected = index == _selectedIndex;
                        return InkWell(
                          onTap: () => widget.onSelect(inv),
                          onHover: (hovering) {
                            if (hovering) {
                              setState(() => _selectedIndex = index);
                            }
                          },
                          child: Container(
                            color: isSelected ? Colors.blue.shade50 : null,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                arrowCell(isSelected),
                                _buildDataCell(
                                  inv['invoice'],
                                  flex: 2,
                                  bold: true,
                                  borderColor: borderColor,
                                ),
                                _buildDataCell(
                                  inv['patient'],
                                  flex: 3,
                                  borderColor: borderColor,
                                ),
                                _buildDataCell(
                                  inv['pid'],
                                  flex: 2,
                                  borderColor: borderColor,
                                ),
                                _buildDataCell(
                                  inv['date'],
                                  flex: 2,
                                  borderColor: borderColor,
                                  isLast: true,
                                ),
                              ],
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

  Widget _buildHeaderCell(
    String text, {
    int flex = 1,
    required Color borderColor,
    bool isLast = false,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        decoration: BoxDecoration(
          border: isLast ? null : Border(right: BorderSide(color: borderColor)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          text,
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.w800,
            fontSize: 13,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildDataCell(
    String text, {
    int flex = 1,
    bool bold = false,
    required Color borderColor,
    bool isLast = false,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        decoration: BoxDecoration(
          border: isLast ? null : Border(right: BorderSide(color: borderColor)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          text,
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }
}
