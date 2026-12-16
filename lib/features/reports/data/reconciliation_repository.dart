import 'dart:typed_data';

import '../../sellers/domain/seller.dart';
import '../domain/reconciliation.dart';

abstract interface class ReconciliationRepository {
  Future<List<BoardTicketReceipt>> getBoardReceipts();

  Future<List<BoardProof>> getBoardProofs(DateTime drawDate);

  Future<BoardTicketReceipt> addBoardReceipt({
    required DateTime drawDate,
    required DateTime issueDate,
    required String lotteryType,
    required int quantity,
    String notes = '',
  });

  Future<BoardProof> addBoardProof({
    required DateTime drawDate,
    required BoardProofKind kind,
    required String fileName,
    required Uint8List bytes,
  });

  Future<void> deleteBoardProof(String proofId);
}

class MockReconciliationRepository implements ReconciliationRepository {
  MockReconciliationRepository() {
    final now = DateTime.now();
    final draw = DateTime(2026, 12, 13);
    _boardReceipts = [
      BoardTicketReceipt(
        id: 'BRD-1301',
        drawDate: draw,
        issueDate: DateTime(2026, 12, 10),
        lotteryType: 'Weekly Draw',
        quantity: 100,
        createdAt: now,
      ),
      BoardTicketReceipt(
        id: 'BRD-1302',
        drawDate: draw,
        issueDate: DateTime(2026, 12, 11),
        lotteryType: 'Weekly Draw',
        quantity: 150,
        createdAt: now,
      ),
      BoardTicketReceipt(
        id: 'BRD-1303',
        drawDate: draw,
        issueDate: DateTime(2026, 12, 10),
        lotteryType: 'Daily Draw',
        quantity: 300,
        createdAt: now,
      ),
      BoardTicketReceipt(
        id: 'BRD-1304',
        drawDate: draw,
        issueDate: DateTime(2026, 12, 11),
        lotteryType: 'Daily Draw',
        quantity: 250,
        createdAt: now,
      ),
      BoardTicketReceipt(
        id: 'BRD-1305',
        drawDate: draw,
        issueDate: DateTime(2026, 12, 12),
        lotteryType: 'Daily Draw',
        quantity: 250,
        createdAt: now,
      ),
      BoardTicketReceipt(
        id: 'BRD-1306',
        drawDate: draw,
        issueDate: DateTime(2026, 12, 13),
        lotteryType: 'Daily Draw',
        quantity: 250,
        createdAt: now,
      ),
    ];
    _proofs = <BoardProof>[];
  }

  late final List<BoardTicketReceipt> _boardReceipts;
  late final List<BoardProof> _proofs;

  @override
  Future<List<BoardTicketReceipt>> getBoardReceipts() async =>
      List.unmodifiable(_boardReceipts);

  @override
  Future<List<BoardProof>> getBoardProofs(DateTime drawDate) async =>
      List.unmodifiable(
        _proofs.where((proof) => sameCalendarDate(proof.drawDate, drawDate)),
      );

  @override
  Future<BoardTicketReceipt> addBoardReceipt({
    required DateTime drawDate,
    required DateTime issueDate,
    required String lotteryType,
    required int quantity,
    String notes = '',
  }) async {
    if (quantity <= 0 || lotteryType.trim().isEmpty) {
      throw ArgumentError(
        'Enter a lottery type and a quantity greater than zero.',
      );
    }
    final receipt = BoardTicketReceipt(
      id: 'BRD-${DateTime.now().microsecondsSinceEpoch}',
      drawDate: dateOnly(drawDate),
      issueDate: dateOnly(issueDate),
      lotteryType: lotteryType.trim(),
      quantity: quantity,
      createdAt: DateTime.now(),
      notes: notes.trim(),
    );
    _boardReceipts.add(receipt);
    return receipt;
  }

  @override
  Future<BoardProof> addBoardProof({
    required DateTime drawDate,
    required BoardProofKind kind,
    required String fileName,
    required Uint8List bytes,
  }) async {
    if (bytes.isEmpty || bytes.lengthInBytes > 5 * 1024 * 1024) {
      throw ArgumentError('The proof image must be between 1 byte and 5 MB.');
    }
    final proof = BoardProof(
      id: 'BPF-${DateTime.now().microsecondsSinceEpoch}',
      drawDate: dateOnly(drawDate),
      kind: kind,
      fileName: fileName,
      bytes: Uint8List.fromList(bytes),
      uploadedAt: DateTime.now(),
    );
    _proofs.add(proof);
    return proof;
  }

  @override
  Future<void> deleteBoardProof(String proofId) async {
    _proofs.removeWhere((proof) => proof.id == proofId);
  }
}
