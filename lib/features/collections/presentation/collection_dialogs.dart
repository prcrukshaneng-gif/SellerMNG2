import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/date_format.dart';
import '../../sellers/domain/seller.dart';
import '../../sellers/domain/seller_financials.dart';
import '../application/collection_report_service.dart';

class CollectionFormResult {
  const CollectionFormResult({required this.seller, required this.draft});

  final Seller seller;
  final SellerCollectionDraft draft;
}

Future<CollectionFormResult?> showCollectionEditor({
  required BuildContext context,
  required List<Seller> sellers,
  required DateTime initialCollectionDate,
  required List<DateTime> availableDrawDates,
  CollectionReportRow? existing,
}) => showDialog<CollectionFormResult>(
  context: context,
  builder: (context) => _CollectionEditorDialog(
    sellers: sellers,
    initialCollectionDate: initialCollectionDate,
    availableDrawDates: availableDrawDates,
    existing: existing,
  ),
);

Future<void> showCollectionDetails({
  required BuildContext context,
  required CollectionReportRow row,
}) => showDialog<void>(
  context: context,
  builder: (context) => _CollectionDetailsDialog(row: row),
);

class _CollectionEditorDialog extends StatefulWidget {
  const _CollectionEditorDialog({
    required this.sellers,
    required this.initialCollectionDate,
    required this.availableDrawDates,
    this.existing,
  });

  final List<Seller> sellers;
  final DateTime initialCollectionDate;
  final List<DateTime> availableDrawDates;
  final CollectionReportRow? existing;

  @override
  State<_CollectionEditorDialog> createState() =>
      _CollectionEditorDialogState();
}

class _CollectionEditorDialogState extends State<_CollectionEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;
  Seller? _seller;
  DateTime? _collectionDate;
  DateTime? _drawDate;
  Uint8List? _proofBytes;
  String? _proofFileName;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _seller = existing?.seller;
    _collectionDate = dateOnly(
      existing?.collection.collectionDate ?? widget.initialCollectionDate,
    );
    _drawDate = existing?.collection.drawDate == null
        ? (widget.availableDrawDates.isEmpty
              ? null
              : widget.availableDrawDates.last)
        : dateOnly(existing!.collection.drawDate!);
    _amountController = TextEditingController(
      text: existing == null
          ? ''
          : (existing.collection.amountCents / 100).toStringAsFixed(2),
    );
    _notesController = TextEditingController(
      text: existing?.collection.notes ?? '',
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _chooseSeller() async {
    final activeSellers = widget.sellers
        .where((seller) => seller.status == SellerStatus.active)
        .toList();
    final result = await showDialog<Seller>(
      context: context,
      builder: (context) => _SellerPickerDialog(sellers: activeSellers),
    );
    if (result != null && mounted) setState(() => _seller = result);
  }

  Future<void> _pickDate({required bool drawDate}) async {
    final current = drawDate
        ? (_drawDate ?? DateTime.now())
        : (_collectionDate ?? widget.initialCollectionDate);
    final selected = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: drawDate
          ? 'Select related draw date'
          : 'Select collection date',
    );
    if (selected == null || !mounted) return;
    setState(() {
      if (drawDate) {
        _drawDate = dateOnly(selected);
      } else {
        _collectionDate = dateOnly(selected);
      }
    });
  }

  Future<void> _pickProof() async {
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (image == null) return;
      final extension = image.name.split('.').last.toLowerCase();
      if (!{'jpg', 'jpeg', 'png'}.contains(extension)) {
        _showError('Choose a JPG or PNG image.');
        return;
      }
      final bytes = await image.readAsBytes();
      if (bytes.lengthInBytes > 5 * 1024 * 1024) {
        _showError('The proof image must be 5 MB or smaller.');
        return;
      }
      setState(() {
        _proofBytes = bytes;
        _proofFileName = image.name;
      });
    } on PlatformException catch (error) {
      _showError('Could not select image: ${error.message ?? error.code}');
    }
  }

  void _save() {
    if (_saving || !_formKey.currentState!.validate()) return;
    final seller = _seller;
    final collectionDate = _collectionDate;
    if (seller == null) {
      _showError('Select a seller before saving the collection.');
      return;
    }
    if (collectionDate == null) return;
    if (_drawDate == null) {
      _showError('Select the draw date this collection belongs to.');
      return;
    }
    try {
      final draft = SellerCollectionDraft(
        collectionDate: collectionDate,
        drawDate: _drawDate,
        amountCents: parseLkrCents(_amountController.text),
        paymentMethod: 'Cash',
        notes: _notesController.text.trim(),
        proofBytes: _proofBytes,
        proofFileName: _proofFileName,
      );
      if (draft.amountCents <= 0) {
        _showError('Collection amount must be greater than zero.');
        return;
      }
      setState(() => _saving = true);
      Navigator.of(context)
          .pop(CollectionFormResult(seller: seller, draft: draft));
    } on FormatException catch (error) {
      _showError(error.message);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 620,
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: Column(
          children: [
            _DialogHeader(
              title: _isEditing ? 'Edit Collection' : 'Add Collection',
              subtitle: _isEditing
                  ? 'Update this cash collection record.'
                  : 'Record money received from a seller.',
            ),
            const Divider(height: 1),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const Text(
                      'Seller',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    OutlinedButton.icon(
                      key: const ValueKey('collection-seller-picker'),
                      onPressed: _isEditing ? null : _chooseSeller,
                      icon: const Icon(Icons.person_search_outlined),
                      label: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _seller == null
                              ? 'Search and select seller'
                              : '${_seller!.fullName} · ${_seller!.id}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        alignment: Alignment.centerLeft,
                      ),
                    ),
                    if (!_isEditing && _seller == null)
                      const Padding(
                        padding: EdgeInsets.only(top: 4, left: 12),
                        child: Text(
                          'Select a seller to continue.',
                          style: TextStyle(
                            color: Color(0xFFB63D35),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        _DateChoice(
                          label: 'Collection Date',
                          date: _collectionDate!,
                          onPressed: () => _pickDate(drawDate: false),
                        ),
                        _DateChoice(
                          label: 'Related Draw Date',
                          date: _drawDate,
                          onPressed: () => _pickDate(drawDate: true),
                        ),
                      ],
                    ),
                    if (_drawDate == null &&
                        widget.availableDrawDates.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Wrap(
                          spacing: 6,
                          children: widget.availableDrawDates.map((date) {
                            return ActionChip(
                              label: Text(_formatDate(date)),
                              onPressed: () => setState(() => _drawDate = date),
                            );
                          }).toList(),
                        ),
                      ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const ValueKey('collection-amount-input'),
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Collection Amount',
                        prefixText: 'LKR ',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        try {
                          if (parseLkrCents(value ?? '') <= 0) {
                            return 'Enter an amount greater than zero.';
                          }
                        } on FormatException {
                          return 'Enter a valid LKR amount.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Notes (optional)',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _pickProof,
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: Text(
                        _proofFileName ?? 'Add proof photo (JPG / PNG)',
                      ),
                    ),
                    if (_proofBytes != null) ...[
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.memory(
                          _proofBytes!,
                          height: 160,
                          fit: BoxFit.contain,
                          alignment: Alignment.centerLeft,
                        ),
                      ),
                    ] else if (widget.existing?.proof != null) ...[
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.memory(
                          widget.existing!.proof!.bytes,
                          height: 160,
                          fit: BoxFit.contain,
                          alignment: Alignment.centerLeft,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox.square(
                            dimension: 15,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check, size: 18),
                    label: Text(
                      _isEditing ? 'Save Changes' : 'Save Collection',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SellerPickerDialog extends StatefulWidget {
  const _SellerPickerDialog({required this.sellers});

  final List<Seller> sellers;

  @override
  State<_SellerPickerDialog> createState() => _SellerPickerDialogState();
}

class _SellerPickerDialogState extends State<_SellerPickerDialog> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final sellers = widget.sellers
        .where(
          (seller) =>
              seller.fullName.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();
    return AlertDialog(
      title: const Text('Select seller'),
      content: SizedBox(
        width: 420,
        height: 420,
        child: Column(
          children: [
            TextField(
              autofocus: true,
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                hintText: 'Search seller name...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: sellers
                    .map(
                      (seller) => ListTile(
                        leading: _SellerPhoto(seller: seller),
                        title: Text(seller.fullName),
                        subtitle: Text(seller.id),
                        onTap: () => Navigator.pop(context, seller),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}

class _CollectionDetailsDialog extends StatelessWidget {
  const _CollectionDetailsDialog({required this.row});

  final CollectionReportRow row;

  @override
  Widget build(BuildContext context) {
    final collection = row.collection;
    return AlertDialog(
      title: const Text('Collection Details'),
      content: SizedBox(
        width: 430,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _SellerPhoto(seller: row.seller, radius: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          row.seller.fullName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          row.seller.id,
                          style: const TextStyle(color: Color(0xFF718096)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _DetailLine(
                label: 'Collection Date',
                value: _formatDate(collection.collectionDate),
              ),
              _DetailLine(
                label: 'Related Draw Date',
                value: collection.drawDate == null
                    ? 'Not allocated'
                    : _formatDate(collection.drawDate!),
              ),
              _DetailLine(
                label: 'Amount Collected',
                value: formatLkrCents(collection.amountCents),
              ),
              _DetailLine(
                label: 'Notes',
                value: collection.notes.isEmpty ? '—' : collection.notes,
              ),
              if (row.proof != null) ...[
                const SizedBox(height: 14),
                Text(
                  row.proof!.fileName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 7),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.memory(
                    row.proof!.bytes,
                    fit: BoxFit.contain,
                    height: 210,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

class _DateChoice extends StatelessWidget {
  const _DateChoice({
    required this.label,
    required this.date,
    required this.onPressed,
  });

  final String label;
  final DateTime? date;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    icon: const Icon(Icons.calendar_month_outlined, size: 17),
    label: Text('$label · ${date == null ? 'Select' : _formatDate(date!)}'),
  );
}

class _SellerPhoto extends StatelessWidget {
  const _SellerPhoto({required this.seller, this.radius = 19});

  final Seller seller;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final photo = seller.photoBytes;
    final initials = seller.fullName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFE1EAF1),
      foregroundImage: photo == null ? null : MemoryImage(photo),
      child: photo == null
          ? Text(
              initials,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            )
          : null,
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 145,
          child: Text(label, style: const TextStyle(color: Color(0xFF718096))),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class _DialogHeader extends StatelessWidget {
  const _DialogHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
    child: Row(
      children: [
        const CircleAvatar(
          backgroundColor: Color(0xFFEAF1FF),
          child: Icon(Icons.payments_outlined, color: Color(0xFF2463EB)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: Color(0xFF718096)),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close),
        ),
      ],
    ),
  );
}

String _formatDate(DateTime date) => formatAppDate(date);
