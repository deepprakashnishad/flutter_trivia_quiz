import 'dart:convert';
import 'package:http/http.dart' as http;

import '../utils/config.dart';

class WalletRepository {
  final String authToken;

  WalletRepository({required this.authToken});

  Future<double> addFunds(double amount, String paymentMethodId) async {
    final response = await http.post(
      Uri.parse(epTriviaAddFunds),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $authToken',
      },
      body: jsonEncode({
        'amount': amount,
        'paymentMethodId': paymentMethodId,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['newBalance'] as double;
    } else {
      throw Exception('Failed to add funds: ${response.body}');
    }
  }
}