import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/gold_price.dart';

class GoldPriceCard extends StatelessWidget {
  final GoldPrice goldPrice;

  const GoldPriceCard({super.key, required this.goldPrice});

  @override
  Widget build(BuildContext context) {
    final NumberFormat currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Card(
      elevation: 4,
      color: const Color(0xFF1A1A2E), 
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.monetization_on, color: Colors.amber[600], size: 28),
                const SizedBox(width: 8),
                const Text(
                  'Harga Emas Hari Ini',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              currencyFormat.format(goldPrice.pricePerGram),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'per 1 gram',
              style: TextStyle(color: Colors.amber[600], fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}