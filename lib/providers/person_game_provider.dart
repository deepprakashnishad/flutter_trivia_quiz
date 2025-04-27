import 'package:flash_trivia_quiz/providers/auth_provider.dart';
import 'package:flash_trivia_quiz/utils/config.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/wallet_service.dart';

final personGameProfileRepositoryProvider = Provider<PersonGameProfileRepository>((ref) {
  final String? authToken = ref.watch(authTokenProvider); // you should have this already
  if(authToken == null){
    throw Exception("Please login to access wallet");
  }
  return PersonGameProfileRepository(authToken: authToken);
});

final userGameProfileProvider = FutureProvider<Map<String, dynamic>>((ref){
  final userGameProfileRepo = ref.watch(personGameProfileRepositoryProvider);
  return userGameProfileRepo.getUserGameProfile();
});

final walletBalanceProvider = FutureProvider<double>((ref) async {
  final userProfile = await ref.watch(userGameProfileProvider.future);
  return userProfile['walletBalance'];
});

final userGameProfileIdProvider = FutureProvider<String>((ref) async {
  final userProfile = await ref.watch(userGameProfileProvider.future);
  return userProfile['id'];
});

final addFundsProvider = FutureProvider.family<double, double>((ref, amount) async {
  final repo = ref.watch(personGameProfileRepositoryProvider);
  // 'dummy_method' is a placeholder
  return await repo.addFunds(amount, dummyPaymentMethod);
});

final walletNotifierProvider = StateNotifierProvider<WalletStateNotifier, bool>((ref) {
  final repository = ref.watch(personGameProfileRepositoryProvider);
  return WalletStateNotifier(repository);
});


class WalletStateNotifier extends StateNotifier<bool> {
  final PersonGameProfileRepository repository;
  WalletStateNotifier(this.repository) : super(false);

  Future<double?> addFunds(double amount, String paymentMethodId) async {
    try {
      state = true;
      final newBalance = await repository.addFunds(amount, paymentMethodId);
      return newBalance;
    } catch (e) {
      debugPrint("Wallet error: $e");
      return null;
    } finally {
      state = false;
    }
  }
}
