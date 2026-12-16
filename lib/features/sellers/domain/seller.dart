import 'dart:typed_data';

enum SellerStatus { active, inactive }

class Seller {
  const Seller({
    required this.id,
    required this.fullName,
    required this.address,
    required this.phoneNumber,
    required this.sellingMethod,
    required this.commissionPerTicket,
    required this.status,
    required this.registeredAt,
    this.photoBytes,
    this.frontIdBytes,
    this.backIdBytes,
    this.additionalInformation = '',
  });

  final String id;
  final String fullName;
  final String address;
  final String phoneNumber;
  final String sellingMethod;
  final double commissionPerTicket;
  final SellerStatus status;
  final DateTime registeredAt;
  final Uint8List? photoBytes;
  final Uint8List? frontIdBytes;
  final Uint8List? backIdBytes;
  final String additionalInformation;
}

class SellerDraft {
  const SellerDraft({
    required this.fullName,
    required this.address,
    required this.phoneNumber,
    required this.sellingMethod,
    required this.commissionPerTicket,
    required this.status,
    this.photoBytes,
    this.frontIdBytes,
    this.backIdBytes,
    this.additionalInformation = '',
  });

  final String fullName;
  final String address;
  final String phoneNumber;
  final String sellingMethod;
  final double commissionPerTicket;
  final SellerStatus status;
  final Uint8List? photoBytes;
  final Uint8List? frontIdBytes;
  final Uint8List? backIdBytes;
  final String additionalInformation;
}

class TicketAssignment {
  const TicketAssignment({
    required this.sellerId,
    required this.drawDate,
    this.isValid = true,
  });

  final String sellerId;
  final DateTime drawDate;
  final bool isValid;
}

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

bool sameCalendarDate(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;
