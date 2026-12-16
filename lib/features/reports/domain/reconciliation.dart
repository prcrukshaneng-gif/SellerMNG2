import 'dart:typed_data';

class BoardTicketReceipt {
  const BoardTicketReceipt({
    required this.id,
    required this.drawDate,
    required this.issueDate,
    required this.lotteryType,
    required this.quantity,
    required this.createdAt,
    this.notes = '',
    this.createdBy = 'Owner account',
  });

  final String id;
  final DateTime drawDate;
  final DateTime issueDate;
  final String lotteryType;
  final int quantity;
  final DateTime createdAt;
  final String notes;
  final String createdBy;
}

class BoardProof {
  const BoardProof({
    required this.id,
    required this.drawDate,
    required this.kind,
    required this.fileName,
    required this.bytes,
    required this.uploadedAt,
  });

  final String id;
  final DateTime drawDate;
  final BoardProofKind kind;
  final String fileName;
  final Uint8List bytes;
  final DateTime uploadedAt;
}

enum BoardProofKind { ticketIssueStatement, cashStatement }

class LotteryPrice {
  const LotteryPrice({
    required this.ticketPriceCents,
    required this.commissionCents,
  });

  final int ticketPriceCents;
  final int commissionCents;

  int get netAmountPerTicketCents => ticketPriceCents - commissionCents;
}

class LotteryPricingSettings {
  const LotteryPricingSettings({
    this.defaultTicketPriceCents = 4000,
    this.defaultCommissionCents = 500,
    this.lotteryOverrides = const {},
  });

  final int defaultTicketPriceCents;
  final int defaultCommissionCents;
  final Map<String, LotteryPrice> lotteryOverrides;

  LotteryPrice forLottery(String lotteryType) =>
      lotteryOverrides[_normalizeLottery(lotteryType)] ??
      LotteryPrice(
        ticketPriceCents: defaultTicketPriceCents,
        commissionCents: defaultCommissionCents,
      );
}

String _normalizeLottery(String value) => value.trim().toLowerCase();
