import 'dart:typed_data';

class TicketIssue {
  const TicketIssue({
    required this.id,
    required this.sellerId,
    required this.issueDate,
    required this.drawDate,
    required this.lotteryType,
    required this.quantity,
    required this.ticketPriceCents,
    required this.commissionPerTicketCents,
    this.returnedQuantity = 0,
    this.isValid = true,
    this.notes = '',
  });

  final String id;
  final String sellerId;
  final DateTime issueDate;
  final DateTime drawDate;
  final String lotteryType;
  final int quantity;
  final int ticketPriceCents;
  final int commissionPerTicketCents;
  final int returnedQuantity;
  final bool isValid;
  final String notes;

  int get netQuantity => quantity - returnedQuantity;
  int get ticketValueCents => netQuantity * ticketPriceCents;
  int get commissionCents => netQuantity * commissionPerTicketCents;
  int get netPayableCents => ticketValueCents - commissionCents;
}

class TicketIssueDraft {
  const TicketIssueDraft({
    required this.issueDate,
    required this.drawDate,
    required this.lotteryType,
    required this.quantity,
    required this.ticketPriceCents,
    required this.commissionPerTicketCents,
    this.notes = '',
  });

  final DateTime issueDate;
  final DateTime drawDate;
  final String lotteryType;
  final int quantity;
  final int ticketPriceCents;
  final int commissionPerTicketCents;
  final String notes;
}

class SellerCollection {
  const SellerCollection({
    required this.id,
    required this.sellerId,
    required this.collectionDate,
    required this.amountCents,
    required this.paymentMethod,
    this.drawDate,
    this.referenceNumber = '',
    this.notes = '',
    this.isValid = true,
  });

  final String id;
  final String sellerId;
  final DateTime collectionDate;
  final int amountCents;
  final String paymentMethod;
  final DateTime? drawDate;
  final String referenceNumber;
  final String notes;
  final bool isValid;
}

class SellerCollectionDraft {
  const SellerCollectionDraft({
    required this.collectionDate,
    required this.amountCents,
    required this.paymentMethod,
    this.drawDate,
    this.referenceNumber = '',
    this.notes = '',
    this.proofBytes,
    this.proofFileName,
  });

  final DateTime collectionDate;
  final int amountCents;
  final String paymentMethod;
  final DateTime? drawDate;
  final String referenceNumber;
  final String notes;
  final Uint8List? proofBytes;
  final String? proofFileName;
}

class SellerCollectionAuditEntry {
  const SellerCollectionAuditEntry({
    required this.sellerId,
    required this.collectionId,
    required this.previousValue,
    required this.updatedValue,
    required this.changedAt,
  });

  final String sellerId;
  final String collectionId;
  final SellerCollection previousValue;
  final SellerCollection updatedValue;
  final DateTime changedAt;
}

class OwnerCashBack {
  const OwnerCashBack({
    required this.sellerId,
    required this.drawDate,
    required this.amountCents,
    required this.authorizedAt,
  });

  final String sellerId;
  final DateTime drawDate;
  final int amountCents;
  final DateTime authorizedAt;
}

class ApprovedTicketReturn {
  const ApprovedTicketReturn({
    required this.sellerId,
    required this.drawDate,
    required this.amountCents,
    required this.returnedAt,
    this.quantity = 0,
  });

  final String sellerId;
  final DateTime drawDate;
  final int amountCents;
  final DateTime returnedAt;
  final int quantity;
}

class SellerProof {
  const SellerProof({
    required this.id,
    required this.sellerId,
    required this.bytes,
    required this.fileName,
    required this.uploadedAt,
    this.drawDate,
    this.relatedTransactionId,
    this.status = ProofUploadStatus.uploaded,
  });

  final String id;
  final String sellerId;
  final Uint8List bytes;
  final String fileName;
  final DateTime uploadedAt;
  final DateTime? drawDate;
  final String? relatedTransactionId;
  final ProofUploadStatus status;
}

enum ProofUploadStatus { uploading, uploaded, failed }

class SellerDrawFinancials {
  const SellerDrawFinancials({
    required this.drawDate,
    required this.issues,
    required this.collections,
    required this.ownerCashBackCents,
    required this.returnsAmountCents,
    required this.priorCumulativeArrearsCents,
  });

  final DateTime drawDate;
  final List<TicketIssue> issues;
  final List<SellerCollection> collections;
  final int ownerCashBackCents;
  final int returnsAmountCents;
  final int priorCumulativeArrearsCents;

  int get totalTickets =>
      issues.fold(0, (total, issue) => total + issue.netQuantity);

  int get ticketValueCents =>
      issues.fold(0, (total, issue) => total + issue.ticketValueCents);

  int get commissionCents =>
      issues.fold(0, (total, issue) => total + issue.commissionCents);

  int get netPayableCents =>
      issues.fold(0, (total, issue) => total + issue.netPayableCents);

  int get cashCollectedCents => collections.fold(
    0,
    (total, collection) => total + collection.amountCents,
  );

  int get dailyArrearsCents =>
      netPayableCents - cashCollectedCents - returnsAmountCents;

  int get amountToGetCents {
    final sellerOwesBusiness = dailyArrearsCents > 0 ? dailyArrearsCents : 0;
    return ownerCashBackCents > sellerOwesBusiness
        ? ownerCashBackCents - sellerOwesBusiness
        : 0;
  }

  int get cumulativeArrearsCents =>
      priorCumulativeArrearsCents + dailyArrearsCents + ownerCashBackCents;

  int get sellerCreditCents => dailyArrearsCents < 0 ? -dailyArrearsCents : 0;
}

String formatLkrCents(int cents) {
  final isNegative = cents < 0;
  final absoluteCents = cents.abs();
  final rupees = absoluteCents ~/ 100;
  final remainder = absoluteCents % 100;
  final digits = rupees.toString();
  final grouped = StringBuffer();

  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) {
      grouped.write(',');
    }
    grouped.write(digits[index]);
  }

  final decimalPart = remainder == 0
      ? ''
      : '.${remainder.toString().padLeft(2, '0')}';
  return 'LKR ${isNegative ? '-' : ''}${grouped.toString()}$decimalPart';
}

int parseLkrCents(String input) {
  final normalized = input.trim().replaceAll(',', '');
  final amount = RegExp(r'^-?\d+(?:\.\d{1,2})?$');
  if (!amount.hasMatch(normalized)) {
    throw const FormatException(
      'Enter a valid LKR amount with up to 2 decimals.',
    );
  }

  final negative = normalized.startsWith('-');
  final unsigned = negative ? normalized.substring(1) : normalized;
  final parts = unsigned.split('.');
  final rupees = int.parse(parts.first);
  final cents = parts.length == 1 ? 0 : int.parse(parts.last.padRight(2, '0'));
  final total = rupees * 100 + cents;
  return negative ? -total : total;
}
