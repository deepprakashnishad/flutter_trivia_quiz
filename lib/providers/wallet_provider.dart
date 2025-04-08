import 'package:flash_trivia_quiz/utils/config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/wallet_service.dart';

final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  // final authToken = ref.watch(authProvider).token!;
  final token = authToken;
  return WalletRepository(
    authToken: token,
  );
});