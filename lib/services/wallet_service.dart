import 'dart:convert';
import 'package:http/http.dart' as http;

import '../utils/config.dart';

class PersonGameProfileRepository {
  final String authToken;

  PersonGameProfileRepository({required this.authToken});

  Future<Map<String, dynamic>> getUserGameProfile() async{
    final response = await http.get(
      Uri.parse(epPersonGameDetails),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $authToken',
      }
    );

    if(response.statusCode==200){
      Map<String, dynamic> profile = jsonDecode(response.body);
      return profile;
    }
    throw Exception("Error: Could not fetch balance");
  }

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
      final raw = data['newBalance'];
      return raw is int ? raw.toDouble() : raw as double;
    } else {
      throw Exception('Failed to add funds: ${response.body}');
    }
  }
}