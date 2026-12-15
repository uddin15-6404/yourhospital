import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Look of the diagnostic invoice page, shared by the hospital billing pages.

const invoiceLine = Color(0xFF5F6368);
const invoiceBlue = Color(0xFF0F6DDC);
const invoiceBackground = Color(0xFFEFF6FF);
const invoiceHeaderGreen = Color.fromARGB(255, 0, 222, 103);

OutlineInputBorder _border(Color color, double width) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(10),
  borderSide: BorderSide(color: color, width: width),
);

InputDecoration invoiceDecoration(String label, {Widget? suffix}) {
  final border = _border(const Color(0xFF9BB9E4), 1.1);
  return InputDecoration(
    labelText: label,
    labelStyle: TextStyle(
      color: Colors.blue.shade600,
      fontSize: 11,
      fontWeight: FontWeight.w700,
    ),
    filled: true,
    fillColor: const Color(0xFFF1F4F8),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
    border: border,
    enabledBorder: border,
    focusedBorder: _border(const Color(0xFF2F6FED), 1.3),
    suffixIcon: suffix,
  );
}

/// Read-only detail shown like a field. Place inside an [InvoiceRow].
class InvoiceInfo extends StatelessWidget {
  const InvoiceInfo(this.label, this.value, {super.key, this.flex = 1});

  final String label;
  final String? value;
  final int flex;

  @override
  Widget build(BuildContext context) => Expanded(
    flex: flex,
    child: InputDecorator(
      decoration: invoiceDecoration(label),
      isEmpty: value == null,
      child: Text(
        value ?? '',
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.manrope(fontWeight: FontWeight.w700, fontSize: 13),
      ),
    ),
  );
}

/// Fields side by side with even gaps.
class InvoiceRow extends StatelessWidget {
  const InvoiceRow(this.children, {super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0) const SizedBox(width: 8),
        children[i],
      ],
    ],
  );
}

/// Centered page with the white rounded card and blue title.
class InvoicePage extends StatelessWidget {
  const InvoicePage({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1024),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 20,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.w800,
                    color: invoiceBlue,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 10),
                ...children,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class InvoiceCell extends StatelessWidget {
  const InvoiceCell(
    this.text, {
    super.key,
    this.header = false,
    this.right = false,
  });

  final String text;
  final bool header;
  final bool right;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    child: Text(
      text,
      textAlign: right ? TextAlign.right : TextAlign.left,
      overflow: TextOverflow.ellipsis,
      style: GoogleFonts.manrope(
        fontWeight: header ? FontWeight.w900 : FontWeight.w700,
        fontSize: header ? 14 : 15,
      ),
    ),
  );
}

/// Bordered table with a fixed green header and a scrolling body.
class InvoiceTable extends StatelessWidget {
  const InvoiceTable({
    super.key,
    required this.columnWidths,
    required this.header,
    required this.rows,
  });

  final Map<int, TableColumnWidth> columnWidths;
  final TableRow header;
  final List<TableRow> rows;

  @override
  Widget build(BuildContext context) {
    const border = TableBorder(
      horizontalInside: BorderSide(color: invoiceLine),
      verticalInside: BorderSide(color: invoiceLine),
      bottom: BorderSide(color: invoiceLine),
    );
    return Container(
      height: 340,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: invoiceLine),
      ),
      child: Column(
        children: [
          Container(
            color: invoiceHeaderGreen,
            child: Table(
              border: border,
              columnWidths: columnWidths,
              children: [header],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Table(
                border: border,
                columnWidths: columnWidths,
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: rows,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The narrow column of totals and buttons on the right.
class InvoiceSummaryPanel extends StatelessWidget {
  const InvoiceSummaryPanel({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    width: 210,
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: const Color(0xFFF8FAFF),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: invoiceLine),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

class InvoiceSummaryRow extends StatelessWidget {
  const InvoiceSummaryRow(this.label, this.box, {super.key});

  final String label;
  final Widget box;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.right,
            style: GoogleFonts.manrope(
              fontWeight: FontWeight.w900,
              fontSize: 17,
              color: Colors.black,
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(width: 90, child: box),
      ],
    ),
  );
}

class InvoiceValueBox extends StatelessWidget {
  const InvoiceValueBox(this.value, {super.key, this.background});

  final String value;
  final Color? background;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    decoration: BoxDecoration(
      color: background ?? Colors.white,
      border: Border.all(color: invoiceLine),
      borderRadius: BorderRadius.circular(2),
    ),
    child: Text(
      value,
      textAlign: TextAlign.right,
      style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 15),
    ),
  );
}

/// Save & Print, Save & Continue and Exit, stacked.
class InvoiceActions extends StatelessWidget {
  const InvoiceActions({
    super.key,
    required this.onSaveAndPrint,
    required this.onSaveAndContinue,
    required this.onExit,
  });

  final VoidCallback onSaveAndPrint;
  final VoidCallback onSaveAndContinue;
  final VoidCallback onExit;

  ButtonStyle _filled(Color color) => ElevatedButton.styleFrom(
    backgroundColor: color,
    foregroundColor: Colors.white,
    minimumSize: const Size.fromHeight(40),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ElevatedButton.icon(
        onPressed: onSaveAndPrint,
        icon: const Icon(Icons.print, size: 16),
        label: const Text('Save & Print'),
        style: _filled(invoiceBlue),
      ),
      const SizedBox(height: 6),
      ElevatedButton.icon(
        onPressed: onSaveAndContinue,
        icon: const Icon(Icons.save_alt, size: 16),
        label: const Text('Save & Continue'),
        style: _filled(const Color(0xFF10B981)),
      ),
      const SizedBox(height: 6),
      OutlinedButton.icon(
        onPressed: onExit,
        icon: const Icon(Icons.exit_to_app, size: 16),
        label: const Text('Exit'),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFEF4444),
          side: const BorderSide(color: Color(0xFFEF4444)),
          minimumSize: const Size.fromHeight(40),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    ],
  );
}

/// Number typed straight into a table cell.
class InvoiceNumberCell extends StatefulWidget {
  const InvoiceNumberCell({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final int value;
  final ValueChanged<int> onChanged;

  @override
  State<InvoiceNumberCell> createState() => _InvoiceNumberCellState();
}

class _InvoiceNumberCellState extends State<InvoiceNumberCell> {
  late final _controller = TextEditingController(text: '${widget.value}');

  @override
  void didUpdateWidget(covariant InvoiceNumberCell oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Leave an empty box alone while the user is retyping.
    final typed = int.tryParse(_controller.text) ?? 0;
    if (typed != widget.value) _controller.text = '${widget.value}';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    textAlign: TextAlign.right,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    style: GoogleFonts.manrope(fontWeight: FontWeight.w700, fontSize: 15),
    // Borderless cell, so the theme's field size is off.
    decoration: const InputDecoration(
      isCollapsed: true,
      filled: false,
      contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      constraints: BoxConstraints(),
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
    ),
    onChanged: (v) => widget.onChanged(int.tryParse(v) ?? 0),
  );
}

/// Green box in the summary column where an amount is typed.
class InvoiceAmountBox extends StatelessWidget {
  const InvoiceAmountBox({
    super.key,
    required this.controller,
    required this.onChanged,
    this.focusNode,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final VoidCallback onChanged;
  final FocusNode? focusNode;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) => Container(
    height: 30,
    alignment: Alignment.centerRight,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    decoration: BoxDecoration(
      color: const Color(0xFFD7F5D7),
      border: Border.all(color: invoiceLine),
      borderRadius: BorderRadius.circular(2),
    ),
    child: TextField(
      controller: controller,
      focusNode: focusNode,
      textAlign: TextAlign.right,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 15),
      // Borderless cell inside the box, so the theme's field size is off.
      decoration: const InputDecoration(
        isCollapsed: true,
        filled: false,
        contentPadding: EdgeInsets.zero,
        constraints: BoxConstraints(),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
      ),
      onChanged: (_) => onChanged(),
      onSubmitted: (_) => onSubmitted?.call(),
    ),
  );
}
