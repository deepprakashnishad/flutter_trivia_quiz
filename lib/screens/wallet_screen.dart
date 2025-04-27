import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getwidget/getwidget.dart';

import '../providers/person_game_provider.dart';

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  final TextEditingController _amountController = TextEditingController();
  String? _status;

  @override
  Widget build(BuildContext context) {
    final balanceAsync = ref.watch(walletBalanceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Wallet")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Balance
            balanceAsync.when(
              data: (balance) => Text(
                "Balance: ₹${balance.toStringAsFixed(2)}",
                style: const TextStyle(fontSize: 20),
              ),
              loading: () => const CircularProgressIndicator(),
              error: (e, _) => Text("Failed to load balance: $e"),
            ),
            const SizedBox(height: 20),

            // Amount input
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Enter amount",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            // Add Funds button
            GFButton(
              onPressed: () async {
                final amount = double.tryParse(_amountController.text);
                if (amount == null || amount <= 0) {
                  setState(() => _status = "Enter a valid amount");
                  return;
                }

                try {
                  final newBalance = await ref
                      .read(addFundsProvider(amount).future);

                  // Refresh balance
                  ref.invalidate(walletBalanceProvider);
                  _amountController.text="";
                  setState(() => _status = "Funds added! New balance: ₹$newBalance");
                } catch (e) {
                  setState(() => _status = "Error: $e");
                }
              },
              text: "Add Funds",
              type: GFButtonType.solid,
              color: Colors.green,
            ),

            const SizedBox(height: 20),

            if (_status != null)
              Text(
                _status!,
                style: TextStyle(
                  color: _status!.startsWith("Error") ? Colors.red : Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
