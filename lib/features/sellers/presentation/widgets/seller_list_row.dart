import 'package:material_ui/material_ui.dart';

import '../../domain/seller.dart';

class SellerListRow extends StatelessWidget {
  const SellerListRow({required this.seller, required this.onTap, super.key});

  final Seller seller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE7EBEF)),
      ),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          radius: 23,
          backgroundColor: const Color(0xFFE9EFF4),
          foregroundImage: seller.photoBytes == null
              ? null
              : MemoryImage(seller.photoBytes!),
          child: seller.photoBytes == null
              ? const Icon(Icons.person_outline, color: Color(0xFF718096))
              : null,
        ),
        title: Text(
          seller.fullName,
          style: const TextStyle(
            color: Color(0xFF203449),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: Color(0xFF8794A2)),
      ),
    );
  }
}
