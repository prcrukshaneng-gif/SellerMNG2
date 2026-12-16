import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/seller_repository.dart';
import '../domain/seller.dart';
import '../domain/seller_summary.dart';

final sellerRepositoryProvider = Provider<SellerRepository>(
  (ref) => MockSellerRepository(),
);

final sellerControllerProvider =
    AsyncNotifierProvider<SellerController, List<Seller>>(SellerController.new);

final sellerByIdProvider = FutureProvider.family<Seller?, String>(
  (ref, sellerId) => ref.watch(sellerRepositoryProvider).getSeller(sellerId),
);

final sellerLedgerProvider =
    FutureProvider.family<SellerFinancialLedger, String>(
      (ref, sellerId) =>
          ref.watch(sellerRepositoryProvider).getFinancialLedger(sellerId),
    );

class SellerController extends AsyncNotifier<List<Seller>> {
  late SellerRepository _repository;

  @override
  Future<List<Seller>> build() {
    _repository = ref.watch(sellerRepositoryProvider);
    return _repository.getSellers();
  }

  Future<AsyncValue<Seller>> addSeller(SellerDraft draft) async {
    final result = await AsyncValue.guard(() => _repository.addSeller(draft));
    if (result case AsyncData<Seller>(:final value)) {
      state = await AsyncValue.guard(() => _repository.getSellers());
      return AsyncData(value);
    }
    return result;
  }

  Future<AsyncValue<Seller>> updateSeller(Seller seller) async {
    final result = await AsyncValue.guard(
      () => _repository.updateSeller(seller),
    );
    if (result case AsyncData<Seller>()) {
      state = await AsyncValue.guard(() => _repository.getSellers());
    }
    return result;
  }
}

final sellerAssignmentsProvider = Provider<List<TicketAssignment>>(
  (ref) => ref.watch(sellerRepositoryProvider).getTicketAssignments(),
);

final businessDateProvider = NotifierProvider<BusinessDateController, DateTime>(
  BusinessDateController.new,
);

class BusinessDateController extends Notifier<DateTime> {
  @override
  DateTime build() => dateOnly(DateTime.now());

  void setDate(DateTime date) {
    state = dateOnly(date);
  }
}

SellerSummary buildSellerSummary({
  required List<Seller> sellers,
  required List<TicketAssignment> assignments,
  required DateTime businessDate,
}) {
  return SellerSummary.calculate(
    sellers: sellers,
    assignments: assignments,
    businessDate: businessDate,
  );
}
