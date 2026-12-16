import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/seller.dart';

Future<SellerDraft?> showAddSellerDialog(BuildContext context) {
  return showDialog<SellerDraft>(
    context: context,
    builder: (context) => const AddSellerDialog(),
  );
}

class AddSellerDialog extends StatefulWidget {
  const AddSellerDialog({super.key});

  @override
  State<AddSellerDialog> createState() => _AddSellerDialogState();
}

class _AddSellerDialogState extends State<AddSellerDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _commissionController = TextEditingController(text: '5.00');
  final _additionalInformationController = TextEditingController();
  final _imagePicker = ImagePicker();

  String? _sellingMethod;
  SellerStatus _status = SellerStatus.active;
  Uint8List? _photoBytes;
  Uint8List? _frontIdBytes;
  Uint8List? _backIdBytes;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _commissionController.dispose();
    _additionalInformationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(_ImageKind kind) async {
    try {
      final file = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (file == null) return;

      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.lengthInBytes > 10 * 1024 * 1024) {
        _showMessage('Choose an image smaller than 10 MB.');
        return;
      }

      setState(() {
        switch (kind) {
          case _ImageKind.photo:
            _photoBytes = bytes;
          case _ImageKind.frontId:
            _frontIdBytes = bytes;
          case _ImageKind.backId:
            _backIdBytes = bytes;
        }
      });
    } on PlatformException catch (error) {
      if (mounted) {
        _showMessage(
          'Could not select the image: ${error.message ?? error.code}',
        );
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final commission = double.parse(_commissionController.text.trim());
    Navigator.of(context).pop(
      SellerDraft(
        fullName: _nameController.text,
        address: _addressController.text,
        phoneNumber: _phoneController.text,
        sellingMethod: _sellingMethod!,
        commissionPerTicket: commission,
        status: _status,
        photoBytes: _photoBytes,
        frontIdBytes: _frontIdBytes,
        backIdBytes: _backIdBytes,
        additionalInformation: _additionalInformationController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 720, maxHeight: maxHeight),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Add seller',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF203449),
                                ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Enter the seller details and supporting documents.',
                            style: TextStyle(
                              color: Color(0xFF718096),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFE7EBEF)),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _FormSectionTitle('Personal information'),
                      const SizedBox(height: 14),
                      _buildTextField(
                        controller: _nameController,
                        label: 'Full name',
                        hint: 'Enter the seller’s full name',
                        validator: (value) => _required(value, 'Full name'),
                        textCapitalization: TextCapitalization.words,
                      ),
                      const SizedBox(height: 14),
                      _buildTextField(
                        controller: _addressController,
                        label: 'Address',
                        hint: 'Enter the seller’s address',
                        validator: (value) => _required(value, 'Address'),
                        textCapitalization: TextCapitalization.sentences,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 14),
                      _buildTextField(
                        controller: _phoneController,
                        label: 'Phone number',
                        hint: 'e.g. +94 77 123 4567',
                        keyboardType: TextInputType.phone,
                        validator: _validatePhone,
                      ),
                      const SizedBox(height: 22),
                      const _FormSectionTitle('Business information'),
                      const SizedBox(height: 14),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final fieldWidth = constraints.maxWidth > 500
                              ? (constraints.maxWidth - 14) / 2
                              : constraints.maxWidth;
                          return Wrap(
                            spacing: 14,
                            runSpacing: 14,
                            children: [
                              SizedBox(
                                width: fieldWidth,
                                child: DropdownButtonFormField<String>(
                                  initialValue: _sellingMethod,
                                  isExpanded: true,
                                  decoration: _inputDecoration(
                                    'Selling method',
                                  ),
                                  hint: const Text('Select selling method'),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'Street sales',
                                      child: Text('Street sales'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'Shop / kiosk',
                                      child: Text('Shop / kiosk'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'Home delivery',
                                      child: Text('Home delivery'),
                                    ),
                                  ],
                                  validator: (value) =>
                                      value == null ? 'Select a method' : null,
                                  onChanged: (value) {
                                    setState(() => _sellingMethod = value);
                                  },
                                ),
                              ),
                              SizedBox(
                                width: fieldWidth,
                                child: _buildTextField(
                                  controller: _commissionController,
                                  label: 'Commission per ticket (LKR)',
                                  hint: '0.00',
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  validator: _validateCommission,
                                ),
                              ),
                              SizedBox(
                                width: fieldWidth,
                                child: DropdownButtonFormField<SellerStatus>(
                                  initialValue: _status,
                                  isExpanded: true,
                                  decoration: _inputDecoration('Seller status'),
                                  items: const [
                                    DropdownMenuItem(
                                      value: SellerStatus.active,
                                      child: Text('Active'),
                                    ),
                                    DropdownMenuItem(
                                      value: SellerStatus.inactive,
                                      child: Text('Inactive'),
                                    ),
                                  ],
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() => _status = value);
                                    }
                                  },
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 22),
                      const _FormSectionTitle('Document uploads'),
                      const SizedBox(height: 5),
                      const Text(
                        'Images stay in this browser session until a backend is connected.',
                        style: TextStyle(
                          color: Color(0xFF8794A2),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          _ImageUploadField(
                            title: 'Seller photograph',
                            bytes: _photoBytes,
                            onUpload: () => _pickImage(_ImageKind.photo),
                            onRemove: () => setState(() => _photoBytes = null),
                          ),
                          _ImageUploadField(
                            title: 'National ID · front',
                            bytes: _frontIdBytes,
                            onUpload: () => _pickImage(_ImageKind.frontId),
                            onRemove: () =>
                                setState(() => _frontIdBytes = null),
                          ),
                          _ImageUploadField(
                            title: 'National ID · back',
                            bytes: _backIdBytes,
                            onUpload: () => _pickImage(_ImageKind.backId),
                            onRemove: () => setState(() => _backIdBytes = null),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      const _FormSectionTitle('Additional information'),
                      const SizedBox(height: 14),
                      _buildTextField(
                        controller: _additionalInformationController,
                        label: 'Extra details (optional)',
                        hint: 'Add any notes about this seller',
                        maxLines: 3,
                        textCapitalization: TextCapitalization.sentences,
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1, color: Color(0xFFE7EBEF)),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.person_add_alt_1, size: 18),
                      label: const Text('Save Seller'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF426FC3),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      maxLines: maxLines,
      decoration: _inputDecoration(label, hint: hint),
    );
  }

  InputDecoration _inputDecoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFFBFCFD),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE1E7EC)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE1E7EC)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF4F72C8), width: 1.5),
      ),
    );
  }

  String? _required(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    final requiredError = _required(value, 'Phone number');
    if (requiredError != null) return requiredError;
    final digitCount = value!.replaceAll(RegExp(r'\D'), '').length;
    if (digitCount < 7 || digitCount > 15) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  String? _validateCommission(String? value) {
    final requiredError = _required(value, 'Commission');
    if (requiredError != null) return requiredError;
    final commission = double.tryParse(value!.trim());
    if (commission == null || !commission.isFinite || commission < 0) {
      return 'Enter a valid non-negative amount';
    }
    return null;
  }
}

class _FormSectionTitle extends StatelessWidget {
  const _FormSectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF203449),
        fontWeight: FontWeight.w700,
        fontSize: 14,
      ),
    );
  }
}

enum _ImageKind { photo, frontId, backId }

class _ImageUploadField extends StatelessWidget {
  const _ImageUploadField({
    required this.title,
    required this.bytes,
    required this.onUpload,
    required this.onRemove,
  });

  final String title;
  final Uint8List? bytes;
  final VoidCallback onUpload;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 190,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF526477),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          AspectRatio(
            aspectRatio: 1.45,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (bytes == null)
                    Container(
                      color: const Color(0xFFF1F4F7),
                      child: const Icon(
                        Icons.image_outlined,
                        size: 36,
                        color: Color(0xFF9AA6B2),
                      ),
                    )
                  else
                    Image.memory(
                      bytes!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: const Color(0xFFF1F4F7),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.broken_image_outlined,
                          color: Color(0xFF9AA6B2),
                        ),
                      ),
                    ),
                  if (bytes != null)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: IconButton.filledTonal(
                        tooltip: 'Remove image',
                        onPressed: onRemove,
                        icon: const Icon(Icons.close, size: 17),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.9),
                          foregroundColor: const Color(0xFF45576A),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onUpload,
              icon: const Icon(Icons.upload_outlined, size: 17),
              label: Text(bytes == null ? 'Upload image' : 'Replace image'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF426FC3),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
