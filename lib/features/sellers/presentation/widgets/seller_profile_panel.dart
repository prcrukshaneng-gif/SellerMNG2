import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/date_format.dart';
import '../../application/seller_providers.dart';
import '../../domain/seller.dart';

class SellerProfilePanel extends ConsumerWidget {
  const SellerProfilePanel({required this.seller, super.key});

  final Seller seller;

  Future<void> _editSeller(BuildContext context, WidgetRef ref) async {
    final updatedSeller = await showDialog<Seller>(
      context: context,
      builder: (context) => _EditSellerDialog(seller: seller),
    );
    if (updatedSeller == null || !context.mounted) return;

    final result = await ref
        .read(sellerControllerProvider.notifier)
        .updateSeller(updatedSeller);
    if (!context.mounted) return;
    if (result.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update seller: ${result.error}')),
      );
      return;
    }

    ref.invalidate(sellerByIdProvider(seller.id));
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Seller details updated.')));
  }

  void _viewDetails(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Seller details'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailLine(label: 'Seller ID', value: seller.id),
              _DetailLine(label: 'Phone', value: seller.phoneNumber),
              _DetailLine(label: 'Address', value: seller.address),
              _DetailLine(label: 'Method', value: seller.sellingMethod),
              _DetailLine(
                label: 'Commission',
                value:
                    'LKR ${seller.commissionPerTicket.toStringAsFixed(2)} / ticket',
              ),
              _DetailLine(
                label: 'Registered',
                value: formatAppDate(seller.registeredAt),
              ),
              if (seller.additionalInformation.isNotEmpty)
                _DetailLine(
                  label: 'Additional information',
                  value: seller.additionalInformation,
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isActive = seller.status == SellerStatus.active;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: Color(0xFFE7EBEF)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 410;
                final photo = _ProfilePhoto(seller: seller);
                final information = Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 9,
                        runSpacing: 4,
                        children: [
                          Text(
                            seller.fullName,
                            style: const TextStyle(
                              color: Color(0xFF203449),
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? const Color(0xFFE2F8E9)
                                  : const Color(0xFFFFE9E7),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              isActive ? 'Active' : 'Inactive',
                              style: TextStyle(
                                color: isActive
                                    ? const Color(0xFF21894B)
                                    : const Color(0xFFBC4038),
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Seller ID: ${seller.id}',
                        style: const TextStyle(
                          color: Color(0xFF526477),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 9),
                      _ProfileDetail(
                        icon: Icons.phone_outlined,
                        text: seller.phoneNumber,
                      ),
                      _ProfileDetail(
                        icon: Icons.location_on_outlined,
                        text: seller.address,
                      ),
                      _ProfileDetail(
                        icon: Icons.storefront_outlined,
                        text: 'Selling Method: ${seller.sellingMethod}',
                      ),
                      _ProfileDetail(
                        icon: Icons.percent,
                        text:
                            'Commission: LKR ${seller.commissionPerTicket.toStringAsFixed(2)} / Ticket',
                      ),
                      _ProfileDetail(
                        icon: Icons.calendar_month_outlined,
                        text: 'Joined: ${formatAppDate(seller.registeredAt)}',
                      ),
                    ],
                  ),
                );

                if (compact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(width: 92, height: 112, child: photo),
                          const SizedBox(width: 12),
                          information,
                        ],
                      ),
                      const SizedBox(height: 12),
                      _profileActions(context, ref),
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 126, height: 164, child: photo),
                    const SizedBox(width: 16),
                    information,
                  ],
                );
              },
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 410) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: _profileActions(context, ref),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileActions(BuildContext context, WidgetRef ref) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            onPressed: () => _editSeller(context, ref),
            icon: const Icon(Icons.edit_outlined, size: 15),
            label: const Text('Edit Seller'),
            style: OutlinedButton.styleFrom(
              visualDensity: VisualDensity.compact,
              foregroundColor: const Color(0xFF426FC3),
            ),
          ),
          OutlinedButton.icon(
            onPressed: () => _viewDetails(context),
            icon: const Icon(Icons.visibility_outlined, size: 15),
            label: const Text('View Details'),
            style: OutlinedButton.styleFrom(
              visualDensity: VisualDensity.compact,
              foregroundColor: const Color(0xFF426FC3),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfilePhoto extends StatelessWidget {
  const _ProfilePhoto({required this.seller});

  final Seller seller;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: seller.photoBytes == null
          ? Container(
              color: const Color(0xFFE9EFF4),
              alignment: Alignment.center,
              child: Text(
                seller.fullName
                    .split(' ')
                    .map((part) => part.isNotEmpty ? part[0] : '')
                    .take(2)
                    .join()
                    .toUpperCase(),
                style: const TextStyle(
                  color: Color(0xFF607184),
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          : Image.memory(
              seller.photoBytes!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: const Color(0xFFE9EFF4),
                alignment: Alignment.center,
                child: const Icon(Icons.person_outline, size: 48),
              ),
            ),
    );
  }
}

class _ProfileDetail extends StatelessWidget {
  const _ProfileDetail({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          Icon(icon, size: 15, color: const Color(0xFF65798D)),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFF405367), fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 142,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF718096),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _EditSellerDialog extends StatefulWidget {
  const _EditSellerDialog({required this.seller});

  final Seller seller;

  @override
  State<_EditSellerDialog> createState() => _EditSellerDialogState();
}

class _EditSellerDialogState extends State<_EditSellerDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _address;
  late final TextEditingController _phone;
  late final TextEditingController _commission;
  late String _method;
  late SellerStatus _status;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.seller.fullName);
    _address = TextEditingController(text: widget.seller.address);
    _phone = TextEditingController(text: widget.seller.phoneNumber);
    _commission = TextEditingController(
      text: widget.seller.commissionPerTicket.toStringAsFixed(2),
    );
    _method = widget.seller.sellingMethod;
    _status = widget.seller.status;
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _phone.dispose();
    _commission.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit seller'),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(_name, 'Full name'),
                _field(_address, 'Address'),
                _field(_phone, 'Phone number'),
                TextFormField(
                  controller: _commission,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Commission per ticket (LKR)',
                  ),
                  validator: (value) {
                    final parsed = double.tryParse(value ?? '');
                    if (parsed == null || !parsed.isFinite || parsed < 0) {
                      return 'Enter a valid commission';
                    }
                    return null;
                  },
                ),
                DropdownButtonFormField<String>(
                  initialValue: _method,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Selling method',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Street sales',
                      child: Text('Street sales'),
                    ),
                    DropdownMenuItem(value: 'Shop', child: Text('Shop')),
                    DropdownMenuItem(
                      value: 'Shop / kiosk',
                      child: Text('Shop / kiosk'),
                    ),
                    DropdownMenuItem(
                      value: 'Home delivery',
                      child: Text('Home delivery'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _method = value);
                  },
                ),
                DropdownButtonFormField<SellerStatus>(
                  initialValue: _status,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Status'),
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
                    if (value != null) setState(() => _status = value);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              Seller(
                id: widget.seller.id,
                fullName: _name.text.trim(),
                address: _address.text.trim(),
                phoneNumber: _phone.text.trim(),
                sellingMethod: _method,
                commissionPerTicket: double.parse(_commission.text),
                status: _status,
                registeredAt: widget.seller.registeredAt,
                photoBytes: widget.seller.photoBytes,
                frontIdBytes: widget.seller.frontIdBytes,
                backIdBytes: widget.seller.backIdBytes,
                additionalInformation: widget.seller.additionalInformation,
              ),
            );
          },
          child: const Text('Save changes'),
        ),
      ],
    );
  }

  Widget _field(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      validator: (value) =>
          value == null || value.trim().isEmpty ? 'Required' : null,
    );
  }
}
