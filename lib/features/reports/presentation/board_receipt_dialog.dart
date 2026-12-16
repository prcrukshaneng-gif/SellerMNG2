import 'package:material_ui/material_ui.dart';

import '../../../core/date_format.dart';

class BoardReceiptDraft {
  const BoardReceiptDraft({
    required this.drawDate,
    required this.issueDate,
    required this.lotteryType,
    required this.quantity,
    required this.notes,
  });

  final DateTime drawDate;
  final DateTime issueDate;
  final String lotteryType;
  final int quantity;
  final String notes;
}

Future<BoardReceiptDraft?> showBoardReceiptDialog({
  required BuildContext context,
  required DateTime drawDate,
  required List<String> lotteryTypes,
}) => showDialog<BoardReceiptDraft>(
  context: context,
  builder: (context) => _BoardReceiptDialog(
    drawDate: drawDate,
    lotteryTypes: lotteryTypes.isEmpty
        ? const ['Daily Draw', 'Weekly Draw']
        : lotteryTypes,
  ),
);

class _BoardReceiptDialog extends StatefulWidget {
  const _BoardReceiptDialog({
    required this.drawDate,
    required this.lotteryTypes,
  });

  final DateTime drawDate;
  final List<String> lotteryTypes;

  @override
  State<_BoardReceiptDialog> createState() => _BoardReceiptDialogState();
}

class _BoardReceiptDialogState extends State<_BoardReceiptDialog> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _notesController = TextEditingController();
  late DateTime _issueDate;
  late String _lotteryType;

  @override
  void initState() {
    super.initState();
    _issueDate = _dateOnly(widget.drawDate);
    _lotteryType = widget.lotteryTypes.first;
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickIssueDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _issueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Select date tickets were received from the board',
    );
    if (date != null && mounted) setState(() => _issueDate = _dateOnly(date));
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      BoardReceiptDraft(
        drawDate: _dateOnly(widget.drawDate),
        issueDate: _issueDate,
        lotteryType: _lotteryType,
        quantity: int.parse(_quantityController.text.trim()),
        notes: _notesController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Record Board Ticket Receipt'),
    content: SizedBox(
      width: 420,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_available_outlined),
              title: const Text('Draw Date'),
              subtitle: Text(_reportDate(widget.drawDate)),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_month_outlined),
              title: const Text('Board Issue Date'),
              subtitle: Text(_reportDate(_issueDate)),
              trailing: IconButton(
                tooltip: 'Choose board issue date',
                onPressed: _pickIssueDate,
                icon: const Icon(Icons.edit_calendar_outlined),
              ),
            ),
            DropdownButtonFormField<String>(
              initialValue: _lotteryType,
              decoration: const InputDecoration(
                labelText: 'Lottery Type',
                border: OutlineInputBorder(),
              ),
              items: widget.lotteryTypes
                  .map(
                    (type) => DropdownMenuItem(value: type, child: Text(type)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _lotteryType = value);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _quantityController,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: const [],
              decoration: const InputDecoration(
                labelText: 'Board Tickets Received',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final quantity = int.tryParse(value?.trim() ?? '');
                if (quantity == null || quantity <= 0) {
                  return 'Enter a whole number greater than zero.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Owner remarks (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Board cash is calculated from ticket quantity and the configured ticket price and commission.',
              style: TextStyle(color: Color(0xFF718096), fontSize: 11),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton.icon(
        onPressed: _save,
        icon: const Icon(Icons.save_outlined, size: 18),
        label: const Text('Save Board Receipt'),
      ),
    ],
  );
}

String _reportDate(DateTime date) => formatAppDate(date);

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);
