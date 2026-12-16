import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/date_format.dart';
import '../domain/seller.dart';
import '../domain/seller_financials.dart';

Future<List<TicketIssueDraft>?> showTicketIssueDialog({
  required BuildContext context,
  required Seller seller,
  required DateTime initialDrawDate,
}) {
  return showDialog<List<TicketIssueDraft>>(
    context: context,
    builder: (context) =>
        _TicketIssueDialog(seller: seller, initialDrawDate: initialDrawDate),
  );
}

Future<SellerCollectionDraft?> showCollectionDialog({
  required BuildContext context,
  required Seller seller,
  required DateTime initialCollectionDate,
  required List<DateTime> availableDrawDates,
  bool requireDrawDate = false,
}) {
  return showDialog<SellerCollectionDraft>(
    context: context,
    builder: (context) => _CollectionDialog(
      seller: seller,
      initialCollectionDate: initialCollectionDate,
      availableDrawDates: availableDrawDates,
      requireDrawDate: requireDrawDate,
    ),
  );
}

class _TicketLineFields {
  _TicketLineFields({
    String lotteryType = '',
    String quantity = '',
    String price = '40.00',
    required String commission,
  }) : lotteryType = TextEditingController(text: lotteryType),
       quantity = TextEditingController(text: quantity),
       price = TextEditingController(text: price),
       commission = TextEditingController(text: commission);

  final TextEditingController lotteryType;
  final TextEditingController quantity;
  final TextEditingController price;
  final TextEditingController commission;

  void dispose() {
    lotteryType.dispose();
    quantity.dispose();
    price.dispose();
    commission.dispose();
  }
}

class _TicketIssueDialog extends StatefulWidget {
  const _TicketIssueDialog({
    required this.seller,
    required this.initialDrawDate,
  });

  final Seller seller;
  final DateTime initialDrawDate;

  @override
  State<_TicketIssueDialog> createState() => _TicketIssueDialogState();
}

class _TicketIssueDialogState extends State<_TicketIssueDialog> {
  final _formKey = GlobalKey<FormState>();
  final _notes = TextEditingController();
  late DateTime _issueDate;
  late DateTime _drawDate;
  late final List<_TicketLineFields> _lines;

  @override
  void initState() {
    super.initState();
    _issueDate = dateOnly(DateTime.now());
    _drawDate = dateOnly(widget.initialDrawDate);
    _lines = [
      _TicketLineFields(
        commission: widget.seller.commissionPerTicket.toStringAsFixed(2),
      ),
    ];
  }

  @override
  void dispose() {
    _notes.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  Future<void> _selectDate({required bool drawDate}) async {
    final current = drawDate ? _drawDate : _issueDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: drawDate ? 'Select lottery draw date' : 'Select issue date',
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (drawDate) {
        _drawDate = dateOnly(picked);
      } else {
        _issueDate = dateOnly(picked);
      }
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final drafts = <TicketIssueDraft>[];
    try {
      for (final line in _lines) {
        drafts.add(
          TicketIssueDraft(
            issueDate: _issueDate,
            drawDate: _drawDate,
            lotteryType: line.lotteryType.text.trim(),
            quantity: int.parse(line.quantity.text.trim()),
            ticketPriceCents: parseLkrCents(line.price.text),
            commissionPerTicketCents: parseLkrCents(line.commission.text),
            notes: _notes.text.trim(),
          ),
        );
      }
    } on FormatException catch (error) {
      _showError(error.message);
      return;
    }
    Navigator.of(context).pop(drafts);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 760,
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: Column(
          children: [
            _DialogHeader(
              title: 'Add Tickets (Issue to Seller)',
              subtitle:
                  'Seller: ${widget.seller.fullName} · ${widget.seller.id}',
            ),
            const Divider(height: 1),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        _DateButton(
                          label: 'Issue date',
                          date: _issueDate,
                          onPressed: () => _selectDate(drawDate: false),
                        ),
                        _DateButton(
                          label: 'Draw date',
                          date: _drawDate,
                          onPressed: () => _selectDate(drawDate: true),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Lottery issue lines',
                      style: TextStyle(
                        color: Color(0xFF203449),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ..._lines.asMap().entries.map((entry) {
                      return _TicketLineEditor(
                        key: ObjectKey(entry.value),
                        index: entry.key,
                        fields: entry.value,
                        onChanged: () => setState(() {}),
                        onRemove: _lines.length <= 1
                            ? null
                            : () {
                                setState(() {
                                  final line = _lines.removeAt(entry.key);
                                  line.dispose();
                                });
                              },
                      );
                    }),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () {
                          setState(() {
                            _lines.add(
                              _TicketLineFields(
                                commission: widget.seller.commissionPerTicket
                                    .toStringAsFixed(2),
                              ),
                            );
                          });
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add lottery type'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _IssueTotals(lines: _lines),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _notes,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Notes (optional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            _DialogActions(
              onCancel: () => Navigator.of(context).pop(),
              onSave: _save,
              saveLabel: 'Save Ticket Issue',
            ),
          ],
        ),
      ),
    );
  }
}

class _TicketLineEditor extends StatelessWidget {
  const _TicketLineEditor({
    required this.index,
    required this.fields,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  final int index;
  final _TicketLineFields fields;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      color: const Color(0xFFFAFBFC),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(11),
        side: const BorderSide(color: Color(0xFFE5EAF0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Lottery ${index + 1}',
                    style: const TextStyle(
                      color: Color(0xFF526477),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
                if (onRemove != null)
                  IconButton(
                    tooltip: 'Remove line',
                    onPressed: onRemove,
                    icon: const Icon(Icons.delete_outline, size: 18),
                  ),
              ],
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth > 500 ? 4 : 2;
                const gap = 9.0;
                final width =
                    (constraints.maxWidth - gap * (columns - 1)) / columns;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    SizedBox(
                      width: width,
                      child: _formField(
                        fields.lotteryType,
                        'Lottery type',
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Required'
                            : null,
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: _formField(
                        fields.quantity,
                        'Ticket quantity',
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          final quantity = int.tryParse(value ?? '');
                          return quantity == null || quantity <= 0
                              ? 'Enter quantity'
                              : null;
                        },
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: _formField(
                        fields.price,
                        'Price per ticket (LKR)',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (value) =>
                            _validateAmount(value, allowZero: false),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: _formField(
                        fields.commission,
                        'Commission / ticket (LKR)',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (value) {
                          final validation = _validateAmount(value);
                          if (validation != null) return validation;
                          try {
                            if (parseLkrCents(value!) >
                                parseLkrCents(fields.price.text)) {
                              return 'Commission cannot exceed ticket price';
                            }
                          } on FormatException {
                            return 'Enter a valid LKR amount';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _formField(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      onChanged: (_) => onChanged(),
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        border: const OutlineInputBorder(),
      ),
    );
  }

  String? _validateAmount(String? value, {bool allowZero = true}) {
    try {
      final cents = parseLkrCents(value ?? '');
      if (cents < 0 || (!allowZero && cents == 0)) {
        return 'Enter a valid amount';
      }
      return null;
    } on FormatException {
      return 'Enter a valid LKR amount';
    }
  }
}

class _IssueTotals extends StatelessWidget {
  const _IssueTotals({required this.lines});

  final List<_TicketLineFields> lines;

  @override
  Widget build(BuildContext context) {
    var ticketValueCents = 0;
    var commissionCents = 0;
    for (final line in lines) {
      final quantity = int.tryParse(line.quantity.text) ?? 0;
      try {
        ticketValueCents += quantity * parseLkrCents(line.price.text);
        commissionCents += quantity * parseLkrCents(line.commission.text);
      } on FormatException {
        continue;
      }
    }
    final payable = ticketValueCents - commissionCents;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F5FB),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Wrap(
        spacing: 18,
        runSpacing: 8,
        children: [
          _TotalLine(label: 'Total ticket value', value: ticketValueCents),
          _TotalLine(label: 'Total commission', value: commissionCents),
          _TotalLine(label: 'Net payable', value: payable, strong: true),
        ],
      ),
    );
  }
}

class _TotalLine extends StatelessWidget {
  const _TotalLine({
    required this.label,
    required this.value,
    this.strong = false,
  });

  final String label;
  final int value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: '$label: ',
        style: TextStyle(
          color: const Color(0xFF526477),
          fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
          fontSize: 12,
        ),
        children: [
          TextSpan(
            text: formatLkrCents(value),
            style: const TextStyle(color: Color(0xFF203449)),
          ),
        ],
      ),
    );
  }
}

class _CollectionDialog extends StatefulWidget {
  const _CollectionDialog({
    required this.seller,
    required this.initialCollectionDate,
    required this.availableDrawDates,
    required this.requireDrawDate,
  });

  final Seller seller;
  final DateTime initialCollectionDate;
  final List<DateTime> availableDrawDates;
  final bool requireDrawDate;

  @override
  State<_CollectionDialog> createState() => _CollectionDialogState();
}

class _CollectionDialogState extends State<_CollectionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _reference = TextEditingController();
  final _notes = TextEditingController();
  final _imagePicker = ImagePicker();
  late DateTime _collectionDate;
  DateTime? _drawDate;
  String _paymentMethod = 'Cash';
  Uint8List? _proofBytes;
  String? _proofName;

  @override
  void initState() {
    super.initState();
    _collectionDate = dateOnly(widget.initialCollectionDate);
    _drawDate = widget.requireDrawDate && widget.availableDrawDates.isNotEmpty
        ? widget.availableDrawDates.first
        : null;
  }

  @override
  void dispose() {
    _amount.dispose();
    _reference.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _selectDate({required bool forDraw}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: forDraw ? (_drawDate ?? DateTime.now()) : _collectionDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: forDraw ? 'Payment relates to draw date' : 'Collection date',
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (forDraw) {
        _drawDate = dateOnly(picked);
      } else {
        _collectionDate = dateOnly(picked);
      }
    });
  }

  Future<void> _pickProof() async {
    try {
      final file = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (file == null) return;
      final extension = file.name.split('.').last.toLowerCase();
      if (!{'jpg', 'jpeg', 'png'}.contains(extension)) {
        _showError('Choose a JPG or PNG image.');
        return;
      }
      final bytes = await file.readAsBytes();
      if (bytes.lengthInBytes > 5 * 1024 * 1024) {
        _showError('Choose an image smaller than 5 MB.');
        return;
      }
      if (!mounted) return;
      setState(() {
        _proofBytes = bytes;
        _proofName = file.name;
      });
    } on PlatformException catch (error) {
      if (mounted) {
        _showError('Could not select proof: ${error.message ?? error.code}');
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final amountCents = parseLkrCents(_amount.text);
    Navigator.of(context).pop(
      SellerCollectionDraft(
        collectionDate: _collectionDate,
        amountCents: amountCents,
        paymentMethod: _paymentMethod,
        drawDate: _drawDate,
        referenceNumber: _reference.text,
        notes: _notes.text,
        proofBytes: _proofBytes,
        proofFileName: _proofName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 580,
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: Column(
          children: [
            _DialogHeader(
              title: 'Receive Money (Cash Collection)',
              subtitle:
                  'Seller: ${widget.seller.fullName} · Partial payments allowed',
            ),
            const Divider(height: 1),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _DateButton(
                          label: 'Collection date',
                          date: _collectionDate,
                          onPressed: () => _selectDate(forDraw: false),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _selectDate(forDraw: true),
                          icon: const Icon(
                            Icons.event_available_outlined,
                            size: 17,
                          ),
                          label: Text(
                            _drawDate == null
                                ? widget.requireDrawDate
                                      ? 'Select related draw date'
                                      : 'No draw allocation'
                                : 'Draw: ${formatAppDate(_drawDate!)}',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _amount,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Collection amount (LKR)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        try {
                          if (parseLkrCents(value ?? '') <= 0) {
                            return 'Amount must be greater than zero';
                          }
                        } on FormatException {
                          return 'Enter a valid LKR amount';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _paymentMethod,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Payment method',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Cash', child: Text('Cash')),
                        DropdownMenuItem(
                          value: 'Bank transfer',
                          child: Text('Bank transfer'),
                        ),
                        DropdownMenuItem(
                          value: 'Cheque',
                          child: Text('Cheque'),
                        ),
                        DropdownMenuItem(value: 'Other', child: Text('Other')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _paymentMethod = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _reference,
                      decoration: const InputDecoration(
                        labelText: 'Reference number (optional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _notes,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Notes (optional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _pickProof,
                      icon: const Icon(Icons.upload_file_outlined),
                      label: Text(
                        _proofName ?? 'Receipt / payment proof (optional)',
                      ),
                    ),
                    if (_proofBytes != null) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: Image.memory(
                          _proofBytes!,
                          height: 130,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    const Text(
                      'The collection date and related draw date are recorded separately. Payments may be partial.',
                      style: TextStyle(color: Color(0xFF718096), fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            _DialogActions(
              onCancel: () => Navigator.of(context).pop(),
              onSave: _save,
              saveLabel: 'Save Collection',
            ),
          ],
        ),
      ),
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({
    required this.label,
    required this.date,
    required this.onPressed,
  });

  final String label;
  final DateTime date;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.calendar_today_outlined, size: 16),
      label: Text('$label · ${formatAppDate(date)}'),
    );
  }
}

class _DialogHeader extends StatelessWidget {
  const _DialogHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 17, 20, 15),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF203449),
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF718096),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}

class _DialogActions extends StatelessWidget {
  const _DialogActions({
    required this.onCancel,
    required this.onSave,
    required this.saveLabel,
  });

  final VoidCallback onCancel;
  final VoidCallback onSave;
  final String saveLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 11, 20, 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(onPressed: onCancel, child: const Text('Cancel')),
          const SizedBox(width: 8),
          FilledButton(onPressed: onSave, child: Text(saveLabel)),
        ],
      ),
    );
  }
}
