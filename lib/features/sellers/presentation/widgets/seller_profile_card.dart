import 'package:material_ui/material_ui.dart';

import '../../domain/seller.dart';

class SellerProfileCard extends StatefulWidget {
  const SellerProfileCard({
    required this.seller,
    required this.onTap,
    super.key,
  });

  final Seller seller;
  final VoidCallback onTap;

  @override
  State<SellerProfileCard> createState() => _SellerProfileCardState();
}

class _SellerProfileCardState extends State<SellerProfileCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF17324D)
                  .withValues(alpha: _isHovered ? 0.12 : 0.04),
              blurRadius: _isHovered ? 18 : 8,
              offset: Offset(0, _isHovered ? 7 : 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: _SellerPhoto(seller: widget.seller),
                    ),
                  ),
                  const SizedBox(height: 9),
                  SizedBox(
                    height: 36,
                    child: Center(
                      child: Text(
                        widget.seller.fullName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF203449),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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

class _SellerPhoto extends StatelessWidget {
  const _SellerPhoto({required this.seller});

  final Seller seller;

  @override
  Widget build(BuildContext context) {
    final photo = seller.photoBytes;
    if (photo == null) {
      return Container(
        color: const Color(0xFFE9EFF4),
        alignment: Alignment.center,
        child: const Icon(
          Icons.person_outline,
          size: 76,
          color: Color(0xFF8DA0B0),
        ),
      );
    }

    return Image.memory(
      photo,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        color: const Color(0xFFE9EFF4),
        alignment: Alignment.center,
        child: const Icon(
          Icons.broken_image_outlined,
          size: 48,
          color: Color(0xFF8DA0B0),
        ),
      ),
    );
  }
}
