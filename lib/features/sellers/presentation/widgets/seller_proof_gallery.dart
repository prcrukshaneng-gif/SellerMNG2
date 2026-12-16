import 'package:material_ui/material_ui.dart';

import '../../domain/seller_financials.dart';

class SellerProofGallery extends StatelessWidget {
  const SellerProofGallery({
    required this.proofs,
    required this.isUploading,
    required this.onAddPhotos,
    required this.onDeleteProof,
    super.key,
  });

  final List<SellerProof> proofs;
  final bool isUploading;
  final VoidCallback onAddPhotos;
  final ValueChanged<SellerProof> onDeleteProof;

  @override
  Widget build(BuildContext context) {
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.photo_library_outlined,
                  color: Color(0xFF17324D),
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Bills / Proofs',
                    style: TextStyle(
                      color: Color(0xFF203449),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: isUploading ? null : onAddPhotos,
                  icon: isUploading
                      ? const SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add, size: 17),
                  label: Text(isUploading ? 'Uploading' : 'Add Photos'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF426FC3),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Seller bills or payment evidence · JPG / PNG, max 5 MB. Mock uploads are temporary.',
              style: TextStyle(color: Color(0xFF8794A2), fontSize: 11),
            ),
            const SizedBox(height: 13),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 620
                    ? 3
                    : constraints.maxWidth >= 390
                    ? 2
                    : 1;
                const spacing = 10.0;
                final width =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;
                final visibleProofs = proofs.take(6).toList();
                final slotCount = visibleProofs.length < 2
                    ? 2
                    : visibleProofs.length + (visibleProofs.length < 6 ? 1 : 0);

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: List.generate(slotCount, (index) {
                    if (index < visibleProofs.length) {
                      return SizedBox(
                        width: width,
                        height: 156,
                        child: _ProofImage(
                          proof: visibleProofs[index],
                          onDelete: () => onDeleteProof(visibleProofs[index]),
                        ),
                      );
                    }
                    return SizedBox(
                      width: width,
                      height: 156,
                      child: _EmptyProofSlot(onAddPhotos: onAddPhotos),
                    );
                  }),
                );
              },
            ),
            if (proofs.isEmpty) ...[
              const SizedBox(height: 9),
              const Text(
                'No proof images have been added yet.',
                style: TextStyle(color: Color(0xFF8794A2), fontSize: 11),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProofImage extends StatelessWidget {
  const _ProofImage({required this.proof, required this.onDelete});

  final SellerProof proof;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(11),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Material(
            color: const Color(0xFFE9EFF4),
            child: InkWell(
              onTap: () => showDialog<void>(
                context: context,
                builder: (context) => Dialog(
                  backgroundColor: Colors.transparent,
                  child: Stack(
                    children: [
                      InteractiveViewer(
                        child: Image.memory(proof.bytes, fit: BoxFit.contain),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: IconButton.filled(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              child: Image.memory(
                proof.bytes,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Center(
                  child: Icon(Icons.broken_image_outlined, size: 36),
                ),
              ),
            ),
          ),
          Positioned(
            top: 5,
            right: 5,
            child: IconButton.filledTonal(
              tooltip: 'Delete proof (authorized users only)',
              onPressed: () => _confirmDelete(context),
              icon: const Icon(Icons.delete_outline, size: 18),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.94),
                foregroundColor: const Color(0xFFCC3027),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              color: const Color(0xD917324D),
              child: Text(
                'Uploaded · ${proof.fileName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete proof?'),
        content: const Text(
          'Only an authorized user should delete evidence. This removes the proof from this temporary mock session.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFCC3027),
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) onDelete();
  }
}

class _EmptyProofSlot extends StatelessWidget {
  const _EmptyProofSlot({required this.onAddPhotos});

  final VoidCallback onAddPhotos;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onAddPhotos,
      style: OutlinedButton.styleFrom(
        side: const BorderSide(
          color: Color(0xFFB9C9D8),
          style: BorderStyle.solid,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
        foregroundColor: const Color(0xFF426FC3),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_photo_alternate_outlined, size: 31),
          SizedBox(height: 7),
          Text('Add Photo', style: TextStyle(fontWeight: FontWeight.w700)),
          SizedBox(height: 2),
          Text('JPG, PNG (Max 5 MB)', style: TextStyle(fontSize: 10)),
        ],
      ),
    );
  }
}
