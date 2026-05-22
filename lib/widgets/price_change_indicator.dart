import 'package:flutter/material.dart';

/// StatelessWidget untuk menampilkan perubahan harga harian
/// Menerima parameter change (nilai absolut) dan changePercent (persentase)
/// Warna dan icon menyesuaikan otomatis (hijau = naik, merah = turun)
class PriceChangeIndicator extends StatelessWidget {
  final double change;
  final double changePercent;

  const PriceChangeIndicator({
    super.key,
    required this.change,
    required this.changePercent,
  });

  @override
  Widget build(BuildContext context) {
    final bool isPositive = change >= 0;
    final Color color = isPositive ? Colors.green : Colors.red;
    final IconData icon = isPositive ? Icons.arrow_upward : Icons.arrow_downward;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            // Icon dengan background lingkaran
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Perubahan Harian',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${isPositive ? '+' : ''}${change.toStringAsFixed(0)} (${changePercent.toStringAsFixed(2)}%)',
                    style: TextStyle(
                      color: color,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}