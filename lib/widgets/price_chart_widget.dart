import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/price_data_point.dart';

/// StatelessWidget untuk menampilkan grafik tren harga emas
/// Menerima list PriceDataPoint dari parent (StatefulWidget)
/// dan merender LineChart menggunakan fl_chart
class PriceChartWidget extends StatelessWidget {
  final List<PriceDataPoint> history;

  const PriceChartWidget({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.show_chart, color: Color(0xFFD4AF37), size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Tren Harga Emas',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                if (history.length >= 2)
                  Text(
                    '${history.length} data',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (history.length < 2)
              _buildEmptyState()
            else ...[
              SizedBox(height: 180, child: _buildChart()),
              const SizedBox(height: 12),
              _buildMinMax(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SizedBox(
      height: 120,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.insert_chart_outlined, size: 48, color: Colors.grey[300]),
            const SizedBox(height: 8),
            Text(
              'Buka aplikasi beberapa kali\nuntuk melihat grafik tren harga',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[500], fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  // Row kecil di bawah grafik: harga tertinggi dan terendah
  Widget _buildMinMax() {
    final prices = history.map((p) => p.price).toList();
    final minPrice = prices.reduce((a, b) => a < b ? a : b);
    final maxPrice = prices.reduce((a, b) => a > b ? a : b);

    final fmt = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _statChip(Icons.arrow_downward, Colors.red, 'Terendah', fmt.format(minPrice)),
        _statChip(Icons.arrow_upward, Colors.green, 'Tertinggi', fmt.format(maxPrice)),
      ],
    );
  }

  Widget _statChip(IconData icon, Color color, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
            Text(value,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: color,
                )),
          ],
        ),
      ],
    );
  }

  Widget _buildChart() {
    // Konversi histori ke FlSpot (x = indeks, y = harga)
    final spots = history
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.price))
        .toList();

    final prices = history.map((p) => p.price).toList();
    final minPrice = prices.reduce((a, b) => a < b ? a : b);
    final maxPrice = prices.reduce((a, b) => a > b ? a : b);
    final range = maxPrice - minPrice;
    // Padding Y agar garis tidak terlalu mepet atas/bawah
    final yPadding = range < 10000 ? 40000.0 : range * 0.2;

    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    // Interval untuk label sumbu X agar tidak terlalu padat
    final xInterval = history.length <= 7
        ? 1.0
        : (history.length / 5).ceilToDouble();

    return LineChart(
      LineChartData(
        minY: minPrice - yPadding,
        maxY: maxPrice + yPadding,
        clipData: const FlClipData.all(),
        // ---- Grid horizontal tipis ----
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: Colors.grey.withValues(alpha: 0.15),
            strokeWidth: 1,
          ),
        ),
        // ---- Label sumbu ----
        titlesData: FlTitlesData(
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          // Sumbu kiri: harga dalam format "Rp 2.4jt"
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 60,
              getTitlesWidget: (value, meta) {
                if (value == meta.min || value == meta.max) {
                  return const SizedBox();
                }
                return Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(
                    'Rp ${(value / 1000000).toStringAsFixed(1)}jt',
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                    textAlign: TextAlign.right,
                  ),
                );
              },
            ),
          ),
          // Sumbu bawah: tanggal/bulan
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              interval: xInterval,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= history.length) {
                  return const SizedBox();
                }
                final date = history[index].timestamp;
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  child: Text(
                    '${date.day}/${date.month}',
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border(
            bottom: BorderSide(
                color: Colors.grey.withValues(alpha: 0.3), width: 1),
            left: BorderSide(
                color: Colors.grey.withValues(alpha: 0.3), width: 1),
          ),
        ),
        // ---- Tooltip saat disentuh ----
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => const Color(0xFF1A1A2E),
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final index = spot.x.toInt();
                if (index < 0 || index >= history.length) return null;
                final point = history[index];
                final dateStr =
                    '${point.timestamp.day}/${point.timestamp.month}/${point.timestamp.year} '
                    '${point.timestamp.hour.toString().padLeft(2, '0')}:'
                    '${point.timestamp.minute.toString().padLeft(2, '0')}';
                return LineTooltipItem(
                  '$dateStr\n${currencyFormat.format(point.price)}',
                  const TextStyle(color: Colors.white, fontSize: 11),
                );
              }).toList();
            },
          ),
        ),
        // ---- Garis dan area fill ----
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: const Color(0xFFD4AF37),
            barWidth: 2,
            isStrokeCapRound: true,
            // Titik data tampil jika jumlah data sedikit
            dotData: FlDotData(
              show: history.length <= 20,
              getDotPainter: (spot, percent, barData, index) =>
                  FlDotCirclePainter(
                radius: 3,
                color: const Color(0xFFD4AF37),
                strokeWidth: 1.5,
                strokeColor: Colors.white,
              ),
            ),
            // Area gradient di bawah garis
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFD4AF37).withValues(alpha: 0.25),
                  const Color(0xFFD4AF37).withValues(alpha: 0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
