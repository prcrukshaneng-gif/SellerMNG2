import 'dart:typed_data';

import '../domain/seller.dart';
import '../domain/seller_financials.dart';

abstract interface class SellerRepository {
  Future<List<Seller>> getSellers();

  List<TicketAssignment> getTicketAssignments();

  Future<Seller> addSeller(SellerDraft draft);

  Future<Seller?> getSeller(String sellerId);

  Future<Seller> updateSeller(Seller seller);

  Future<SellerFinancialLedger> getFinancialLedger(String sellerId);

  Future<void> addTicketIssue(String sellerId, List<TicketIssueDraft> issues);

  Future<String> addCollection(
    String sellerId,
    SellerCollectionDraft collection,
  );

  Future<void> updateCollection({
    required String sellerId,
    required String collectionId,
    required SellerCollectionDraft collection,
  });

  List<SellerCollectionAuditEntry> getCollectionAuditTrail();

  Future<SellerProof> addProof({
    required String sellerId,
    required String fileName,
    required List<int> bytes,
    DateTime? drawDate,
    String? relatedTransactionId,
  });

  Future<void> deleteProof(String sellerId, String proofId);

  Future<void> recordOwnerCashBack({
    required String sellerId,
    required DateTime drawDate,
    required int amountCents,
  });
}

class MockSellerRepository implements SellerRepository {
  MockSellerRepository() {
    final today = dateOnly(DateTime.now());
    final sampleDraw = DateTime(2026, 12, 13);
    _sellers = [
      Seller(
        id: 'SEL-0001',
        fullName: 'Nimal Perera',
        address: '123, Main Street, Kandy',
        phoneNumber: '071 234 5678',
        sellingMethod: 'Shop',
        commissionPerTicket: 10,
        status: SellerStatus.active,
        registeredAt: today.subtract(const Duration(days: 430)),
      ),
      Seller(
        id: 'SEL-0002',
        fullName: 'Kumari Fernando',
        address: 'Dehiwala',
        phoneNumber: '+94 71 438 2102',
        sellingMethod: 'Shop / kiosk',
        commissionPerTicket: 4.5,
        status: SellerStatus.active,
        registeredAt: today.subtract(const Duration(days: 280)),
      ),
      Seller(
        id: 'SEL-0003',
        fullName: 'Saman Jayasuriya',
        address: 'Maharagama',
        phoneNumber: '+94 76 129 3103',
        sellingMethod: 'Street sales',
        commissionPerTicket: 5,
        status: SellerStatus.active,
        registeredAt: today.subtract(const Duration(days: 195)),
      ),
      Seller(
        id: 'SEL-0004',
        fullName: 'Anusha Silva',
        address: 'Kotte',
        phoneNumber: '+94 72 583 4104',
        sellingMethod: 'Home delivery',
        commissionPerTicket: 4,
        status: SellerStatus.active,
        registeredAt: today.subtract(const Duration(days: 112)),
      ),
      Seller(
        id: 'SEL-0005',
        fullName: 'Ruwan De Silva',
        address: 'Nugegoda',
        phoneNumber: '+94 75 692 5105',
        sellingMethod: 'Shop / kiosk',
        commissionPerTicket: 5,
        status: SellerStatus.active,
        registeredAt: today.subtract(const Duration(days: 74)),
      ),
      Seller(
        id: 'SEL-0006',
        fullName: 'Ishara Wijesinghe',
        address: 'Moratuwa',
        phoneNumber: '+94 70 427 6106',
        sellingMethod: 'Street sales',
        commissionPerTicket: 4.5,
        status: SellerStatus.inactive,
        registeredAt: today.subtract(const Duration(days: 620)),
      ),
    ];
    _ticketAssignments = [
      TicketAssignment(
        sellerId: 'SEL-0001',
        drawDate: today.subtract(const Duration(days: 1)),
      ),
      TicketAssignment(sellerId: 'SEL-0001', drawDate: today),
      TicketAssignment(sellerId: 'SEL-0001', drawDate: today),
      TicketAssignment(sellerId: 'SEL-0002', drawDate: today),
      TicketAssignment(
        sellerId: 'SEL-0002',
        drawDate: today.add(const Duration(days: 1)),
      ),
      TicketAssignment(
        sellerId: 'SEL-0003',
        drawDate: today.add(const Duration(days: 1)),
      ),
      TicketAssignment(
        sellerId: 'SEL-0004',
        drawDate: today.subtract(const Duration(days: 1)),
      ),
      TicketAssignment(sellerId: 'SEL-0005', drawDate: today, isValid: false),
      TicketAssignment(sellerId: 'SEL-0006', drawDate: today),
    ];
    _ticketIssues = [
      TicketIssue(
        id: 'ISS-1001',
        sellerId: 'SEL-0001',
        issueDate: DateTime(2026, 12, 11),
        drawDate: sampleDraw,
        lotteryType: 'Weekly Draw',
        quantity: 100,
        ticketPriceCents: 4000,
        commissionPerTicketCents: 1000,
      ),
      TicketIssue(
        id: 'ISS-1002',
        sellerId: 'SEL-0001',
        issueDate: DateTime(2026, 12, 12),
        drawDate: sampleDraw,
        lotteryType: 'Weekly Draw',
        quantity: 120,
        ticketPriceCents: 4000,
        commissionPerTicketCents: 1000,
      ),
      TicketIssue(
        id: 'ISS-1003',
        sellerId: 'SEL-0001',
        issueDate: sampleDraw,
        drawDate: sampleDraw,
        lotteryType: 'Daily Draw',
        quantity: 120,
        ticketPriceCents: 4000,
        commissionPerTicketCents: 1000,
        returnedQuantity: 10,
      ),
      TicketIssue(
        id: 'ISS-1005',
        sellerId: 'SEL-0001',
        issueDate: DateTime(2026, 12, 11),
        drawDate: DateTime(2026, 12, 12),
        lotteryType: 'Weekly Draw',
        quantity: 600,
        ticketPriceCents: 4000,
        commissionPerTicketCents: 1000,
      ),
      TicketIssue(
        id: 'ISS-2001',
        sellerId: 'SEL-0002',
        issueDate: DateTime(2026, 12, 12),
        drawDate: sampleDraw,
        lotteryType: 'Daily Draw',
        quantity: 265,
        ticketPriceCents: 4000,
        commissionPerTicketCents: 1000,
        returnedQuantity: 15,
      ),
      TicketIssue(
        id: 'ISS-3001',
        sellerId: 'SEL-0003',
        issueDate: DateTime(2026, 12, 12),
        drawDate: sampleDraw,
        lotteryType: 'Daily Draw',
        quantity: 205,
        ticketPriceCents: 4000,
        commissionPerTicketCents: 1000,
        returnedQuantity: 5,
      ),
      TicketIssue(
        id: 'ISS-4001',
        sellerId: 'SEL-0004',
        issueDate: DateTime(2026, 12, 12),
        drawDate: sampleDraw,
        lotteryType: 'Daily Draw',
        quantity: 188,
        ticketPriceCents: 4000,
        commissionPerTicketCents: 1000,
        returnedQuantity: 8,
      ),
      TicketIssue(
        id: 'ISS-5001',
        sellerId: 'SEL-0005',
        issueDate: DateTime(2026, 12, 12),
        drawDate: sampleDraw,
        lotteryType: 'Daily Draw',
        quantity: 167,
        ticketPriceCents: 4000,
        commissionPerTicketCents: 1000,
        returnedQuantity: 7,
      ),
      TicketIssue(
        id: 'ISS-6001',
        sellerId: 'SEL-0006',
        issueDate: DateTime(2026, 12, 12),
        drawDate: sampleDraw,
        lotteryType: 'Daily Draw',
        quantity: 135,
        ticketPriceCents: 4000,
        commissionPerTicketCents: 1000,
        returnedQuantity: 5,
      ),
    ];
    _collections = [
      SellerCollection(
        id: 'COL-1001',
        sellerId: 'SEL-0001',
        collectionDate: sampleDraw,
        amountCents: 400000,
        paymentMethod: 'Cash',
        drawDate: sampleDraw,
      ),
      SellerCollection(
        id: 'COL-1002',
        sellerId: 'SEL-0001',
        collectionDate: DateTime(2026, 12, 14),
        amountCents: 500000,
        paymentMethod: 'Bank transfer',
        drawDate: sampleDraw,
      ),
      SellerCollection(
        id: 'COL-1003',
        sellerId: 'SEL-0001',
        collectionDate: DateTime(2026, 12, 15),
        amountCents: 300000,
        paymentMethod: 'Cash',
        drawDate: sampleDraw,
      ),
      SellerCollection(
        id: 'COL-2001',
        sellerId: 'SEL-0002',
        collectionDate: DateTime(2026, 12, 15),
        amountCents: 500000,
        paymentMethod: 'Cash',
        drawDate: sampleDraw,
      ),
      SellerCollection(
        id: 'COL-2002',
        sellerId: 'SEL-0002',
        collectionDate: DateTime(2026, 12, 14),
        amountCents: 500000,
        paymentMethod: 'Cash',
        drawDate: sampleDraw,
      ),
      SellerCollection(
        id: 'COL-1004',
        sellerId: 'SEL-0001',
        collectionDate: DateTime(2026, 12, 12),
        amountCents: 260000,
        paymentMethod: 'Cash',
        drawDate: DateTime(2026, 12, 12),
      ),
      SellerCollection(
        id: 'COL-3001',
        sellerId: 'SEL-0003',
        collectionDate: DateTime(2026, 12, 15),
        amountCents: 400000,
        paymentMethod: 'Cash',
        drawDate: sampleDraw,
      ),
      SellerCollection(
        id: 'COL-3002',
        sellerId: 'SEL-0003',
        collectionDate: DateTime(2026, 12, 14),
        amountCents: 400000,
        paymentMethod: 'Cash',
        drawDate: sampleDraw,
      ),
      SellerCollection(
        id: 'COL-4001',
        sellerId: 'SEL-0004',
        collectionDate: DateTime(2026, 12, 15),
        amountCents: 450000,
        paymentMethod: 'Cash',
        drawDate: sampleDraw,
      ),
      SellerCollection(
        id: 'COL-4002',
        sellerId: 'SEL-0004',
        collectionDate: DateTime(2026, 12, 14),
        amountCents: 270000,
        paymentMethod: 'Cash',
        drawDate: sampleDraw,
      ),
      SellerCollection(
        id: 'COL-5001',
        sellerId: 'SEL-0005',
        collectionDate: DateTime(2026, 12, 15),
        amountCents: 350000,
        paymentMethod: 'Cash',
        drawDate: sampleDraw,
      ),
      SellerCollection(
        id: 'COL-5002',
        sellerId: 'SEL-0005',
        collectionDate: DateTime(2026, 12, 14),
        amountCents: 290000,
        paymentMethod: 'Cash',
        drawDate: sampleDraw,
      ),
      SellerCollection(
        id: 'COL-6001',
        sellerId: 'SEL-0006',
        collectionDate: DateTime(2026, 12, 15),
        amountCents: 400000,
        paymentMethod: 'Cash',
        drawDate: sampleDraw,
      ),
      SellerCollection(
        id: 'COL-6002',
        sellerId: 'SEL-0006',
        collectionDate: DateTime(2026, 12, 14),
        amountCents: 140000,
        paymentMethod: 'Cash',
        drawDate: sampleDraw,
      ),
    ];
    _ownerCashBacks = [
      OwnerCashBack(
        sellerId: 'SEL-0001',
        drawDate: sampleDraw,
        amountCents: 100000,
        authorizedAt: DateTime(2026, 12, 15),
      ),
    ];
    _returns = [
      for (final entry in const <(String, int)>[
        ('SEL-0001', 10),
        ('SEL-0002', 15),
        ('SEL-0003', 5),
        ('SEL-0004', 8),
        ('SEL-0005', 7),
        ('SEL-0006', 5),
      ])
        ApprovedTicketReturn(
          sellerId: entry.$1,
          drawDate: sampleDraw,
          quantity: entry.$2,
          amountCents: 0,
          returnedAt: sampleDraw,
        ),
    ];
    _collectionAuditTrail = <SellerCollectionAuditEntry>[];
    _proofs = <SellerProof>[];
  }

  late final List<Seller> _sellers;
  late final List<TicketAssignment> _ticketAssignments;
  late final List<TicketIssue> _ticketIssues;
  late final List<SellerCollection> _collections;
  late final List<OwnerCashBack> _ownerCashBacks;
  late final List<ApprovedTicketReturn> _returns;
  late final List<SellerCollectionAuditEntry> _collectionAuditTrail;
  late final List<SellerProof> _proofs;

  @override
  Future<List<Seller>> getSellers() async => List.unmodifiable(_sellers);

  @override
  List<TicketAssignment> getTicketAssignments() =>
      List.unmodifiable(_ticketAssignments);

  @override
  Future<Seller> addSeller(SellerDraft draft) async {
    final nextNumber =
        _sellers.fold<int>(0, (highest, seller) {
          final parsed = int.tryParse(seller.id.replaceFirst('SEL-', '')) ?? 0;
          return parsed > highest ? parsed : highest;
        }) +
        1;
    final seller = Seller(
      id: 'SEL-${nextNumber.toString().padLeft(4, '0')}',
      fullName: draft.fullName.trim(),
      address: draft.address.trim(),
      phoneNumber: draft.phoneNumber.trim(),
      sellingMethod: draft.sellingMethod,
      commissionPerTicket: draft.commissionPerTicket,
      status: draft.status,
      registeredAt: dateOnly(DateTime.now()),
      photoBytes: draft.photoBytes,
      frontIdBytes: draft.frontIdBytes,
      backIdBytes: draft.backIdBytes,
      additionalInformation: draft.additionalInformation.trim(),
    );
    _sellers.add(seller);
    return seller;
  }

  @override
  Future<Seller?> getSeller(String sellerId) async {
    for (final seller in _sellers) {
      if (seller.id == sellerId) return seller;
    }
    return null;
  }

  @override
  Future<Seller> updateSeller(Seller updatedSeller) async {
    final index = _sellers.indexWhere(
      (seller) => seller.id == updatedSeller.id,
    );
    if (index < 0) {
      throw StateError('Seller ${updatedSeller.id} does not exist.');
    }
    _sellers[index] = updatedSeller;
    return updatedSeller;
  }

  @override
  Future<SellerFinancialLedger> getFinancialLedger(String sellerId) async {
    if (await getSeller(sellerId) == null) {
      return SellerFinancialLedger.empty(sellerId);
    }
    return SellerFinancialLedger(
      sellerId: sellerId,
      issues: List.unmodifiable(
        _ticketIssues.where((issue) => issue.sellerId == sellerId),
      ),
      collections: List.unmodifiable(
        _collections.where((collection) => collection.sellerId == sellerId),
      ),
      ownerCashBacks: List.unmodifiable(
        _ownerCashBacks.where((record) => record.sellerId == sellerId),
      ),
      returns: List.unmodifiable(
        _returns.where((record) => record.sellerId == sellerId),
      ),
      proofs: List.unmodifiable(
        _proofs.where((proof) => proof.sellerId == sellerId),
      ),
    );
  }

  @override
  Future<void> addTicketIssue(
    String sellerId,
    List<TicketIssueDraft> issues,
  ) async {
    if (await getSeller(sellerId) == null) {
      throw StateError('Seller $sellerId does not exist.');
    }
    if (issues.isEmpty) {
      throw ArgumentError('At least one issue line is required.');
    }
    for (final issue in issues) {
      if (issue.quantity <= 0 ||
          issue.ticketPriceCents <= 0 ||
          issue.commissionPerTicketCents < 0 ||
          issue.commissionPerTicketCents > issue.ticketPriceCents ||
          issue.lotteryType.trim().isEmpty) {
        throw ArgumentError('Ticket issue contains invalid values.');
      }
    }

    final transactionId = 'ISS-${DateTime.now().microsecondsSinceEpoch}';
    for (final entry in issues.asMap().entries) {
      final issue = entry.value;
      _ticketIssues.add(
        TicketIssue(
          id: '$transactionId-${entry.key + 1}',
          sellerId: sellerId,
          issueDate: dateOnly(issue.issueDate),
          drawDate: dateOnly(issue.drawDate),
          lotteryType: issue.lotteryType.trim(),
          quantity: issue.quantity,
          ticketPriceCents: issue.ticketPriceCents,
          commissionPerTicketCents: issue.commissionPerTicketCents,
          notes: issue.notes,
        ),
      );
    }
    _ticketAssignments.addAll(
      issues.map(
        (issue) => TicketAssignment(
          sellerId: sellerId,
          drawDate: dateOnly(issue.drawDate),
        ),
      ),
    );
  }

  @override
  Future<String> addCollection(
    String sellerId,
    SellerCollectionDraft collection,
  ) async {
    if (await getSeller(sellerId) == null) {
      throw StateError('Seller $sellerId does not exist.');
    }
    if (collection.amountCents <= 0) {
      throw ArgumentError('Collection amount must be greater than zero.');
    }
    if (collection.paymentMethod.trim().isEmpty) {
      throw ArgumentError('Select a payment method.');
    }
    final collectionId = 'COL-${DateTime.now().microsecondsSinceEpoch}';
    _collections.add(
      SellerCollection(
        id: collectionId,
        sellerId: sellerId,
        collectionDate: dateOnly(collection.collectionDate),
        amountCents: collection.amountCents,
        paymentMethod: collection.paymentMethod,
        drawDate: collection.drawDate == null
            ? null
            : dateOnly(collection.drawDate!),
        referenceNumber: collection.referenceNumber.trim(),
        notes: collection.notes.trim(),
      ),
    );
    if (collection.proofBytes != null && collection.proofFileName != null) {
      await addProof(
        sellerId: sellerId,
        fileName: collection.proofFileName!,
        bytes: collection.proofBytes!,
        drawDate: collection.drawDate,
        relatedTransactionId: collectionId,
      );
    }
    return collectionId;
  }

  @override
  Future<void> updateCollection({
    required String sellerId,
    required String collectionId,
    required SellerCollectionDraft collection,
  }) async {
    final index = _collections.indexWhere(
      (record) => record.sellerId == sellerId && record.id == collectionId,
    );
    if (index < 0) throw StateError('The selected collection was not found.');
    if (collection.amountCents <= 0) {
      throw ArgumentError('Collection amount must be greater than zero.');
    }

    final previous = _collections[index];
    final updated = SellerCollection(
      id: previous.id,
      sellerId: previous.sellerId,
      collectionDate: dateOnly(collection.collectionDate),
      amountCents: collection.amountCents,
      paymentMethod: previous.paymentMethod,
      drawDate: collection.drawDate == null
          ? null
          : dateOnly(collection.drawDate!),
      referenceNumber: previous.referenceNumber,
      notes: collection.notes.trim(),
      isValid: previous.isValid,
    );
    _collections[index] = updated;
    _collectionAuditTrail.add(
      SellerCollectionAuditEntry(
        sellerId: sellerId,
        collectionId: collectionId,
        previousValue: previous,
        updatedValue: updated,
        changedAt: DateTime.now(),
      ),
    );

    if (collection.proofBytes != null && collection.proofFileName != null) {
      await addProof(
        sellerId: sellerId,
        fileName: collection.proofFileName!,
        bytes: collection.proofBytes!,
        drawDate: collection.drawDate,
        relatedTransactionId: collectionId,
      );
    }
  }

  @override
  List<SellerCollectionAuditEntry> getCollectionAuditTrail() =>
      List.unmodifiable(_collectionAuditTrail);

  @override
  Future<SellerProof> addProof({
    required String sellerId,
    required String fileName,
    required List<int> bytes,
    DateTime? drawDate,
    String? relatedTransactionId,
  }) async {
    if (await getSeller(sellerId) == null) {
      throw StateError('Seller $sellerId does not exist.');
    }
    final proof = SellerProof(
      id: 'PRF-${DateTime.now().microsecondsSinceEpoch}',
      sellerId: sellerId,
      bytes: Uint8List.fromList(bytes),
      fileName: fileName,
      uploadedAt: DateTime.now(),
      drawDate: drawDate == null ? null : dateOnly(drawDate),
      relatedTransactionId: relatedTransactionId,
    );
    _proofs.add(proof);
    return proof;
  }

  @override
  Future<void> deleteProof(String sellerId, String proofId) async {
    final index = _proofs.indexWhere(
      (proof) => proof.sellerId == sellerId && proof.id == proofId,
    );
    if (index < 0) throw StateError('The selected proof was not found.');
    _proofs.removeAt(index);
  }

  @override
  Future<void> recordOwnerCashBack({
    required String sellerId,
    required DateTime drawDate,
    required int amountCents,
  }) async {
    if (await getSeller(sellerId) == null) {
      throw StateError('Seller $sellerId does not exist.');
    }
    if (amountCents <= 0) {
      throw ArgumentError('Owner cash back must be greater than zero.');
    }
    _ownerCashBacks.add(
      OwnerCashBack(
        sellerId: sellerId,
        drawDate: dateOnly(drawDate),
        amountCents: amountCents,
        authorizedAt: DateTime.now(),
      ),
    );
  }
}

class SellerFinancialLedger {
  const SellerFinancialLedger({
    required this.sellerId,
    required this.issues,
    required this.collections,
    required this.ownerCashBacks,
    required this.returns,
    required this.proofs,
  });

  const SellerFinancialLedger.empty(this.sellerId)
    : issues = const [],
      collections = const [],
      ownerCashBacks = const [],
      returns = const [],
      proofs = const [];

  final String sellerId;
  final List<TicketIssue> issues;
  final List<SellerCollection> collections;
  final List<OwnerCashBack> ownerCashBacks;
  final List<ApprovedTicketReturn> returns;
  final List<SellerProof> proofs;
}
