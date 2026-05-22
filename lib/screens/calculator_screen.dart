import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/calculation_history.dart';
import '../services/gold_api_service.dart';
import '../services/storage_service.dart';

/// StatefulWidget untuk halaman kalkulator
/// Stateful karena memiliki 2 mode: Estimasi Harga & Simulasi Profit
/// Masing-masing mode punya input user dan hasil perhitungan yang berbeda
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  // === MODE (0 = Estimasi Harga, 1 = Simulasi Profit) ===
  int _mode = 0;

  // === STATE BERSAMA ===
  double? _currentPricePerGram;
  bool _isLoading = true;

  // === STATE ESTIMASI HARGA ===
  final TextEditingController _weightController = TextEditingController();
  double? _estimatedPrice;

  // === STATE SIMULASI PROFIT ===
  final TextEditingController _profitWeightController = TextEditingController();
  final TextEditingController _buyPriceController = TextEditingController();
  double? _profitModal;
  double? _profitNilaiSekarang;
  double? _profitUntungRugi;
  double? _profitPersentase;

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadCurrentPrice();
  }

  Future<void> _loadCurrentPrice() async {
    final price = await GoldApiService.fetchGoldPrice();
    setState(() {
      _currentPricePerGram = price.pricePerGram;
      _isLoading = false;
    });
  }

  // ---- Logika Estimasi Harga ----
  void _calculate() {
    final double weight = double.tryParse(_weightController.text) ?? 0;
    if (weight <= 0 || _currentPricePerGram == null) return;

    final double total = _currentPricePerGram! * weight;

    StorageService.addHistory(CalculationHistory(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      weight: weight,
      pricePerGram: _currentPricePerGram!,
      totalPrice: total,
      calculatedAt: DateTime.now(),
    ));

    setState(() => _estimatedPrice = total);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Perhitungan disimpan ke riwayat'),
        backgroundColor: Color(0xFFD4AF37),
      ),
    );
  }

  // ---- Logika Simulasi Profit ----
  void _calculateProfit() {
    final double weight = double.tryParse(_profitWeightController.text) ?? 0;
    final double buyPrice = double.tryParse(_buyPriceController.text) ?? 0;
    if (weight <= 0 || buyPrice <= 0 || _currentPricePerGram == null) return;

    final double modal = weight * buyPrice;
    final double nilaiSekarang = weight * _currentPricePerGram!;
    final double untungRugi = nilaiSekarang - modal;
    final double persentase = (untungRugi / modal) * 100;

    setState(() {
      _profitModal = modal;
      _profitNilaiSekarang = nilaiSekarang;
      _profitUntungRugi = untungRugi;
      _profitPersentase = persentase;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFD4AF37)),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Toggle mode Estimasi / Simulasi
          _buildModeToggle(),
          const SizedBox(height: 16),
          // Harga saat ini (selalu tampil di atas)
          _buildCurrentPriceChip(),
          const SizedBox(height: 16),
          // Konten sesuai mode yang dipilih
          _mode == 0 ? _buildEstimasiSection() : _buildProfitSection(),
        ],
      ),
    );
  }

  // ---- Widget toggle mode ----
  Widget _buildModeToggle() {
    return SegmentedButton<int>(
      segments: const [
        ButtonSegment(
          value: 0,
          icon: Icon(Icons.calculate_outlined),
          label: Text('Estimasi Harga'),
        ),
        ButtonSegment(
          value: 1,
          icon: Icon(Icons.trending_up),
          label: Text('Simulasi Profit'),
        ),
      ],
      selected: {_mode},
      onSelectionChanged: (val) => setState(() {
        _mode = val.first;
        // Reset hasil saat ganti mode
        _estimatedPrice = null;
        _profitModal = null;
      }),
      style: ButtonStyle(
        iconColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? Colors.black
                : Colors.grey),
      ),
    );
  }

  // ---- Chip harga saat ini ----
  Widget _buildCurrentPriceChip() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.monetization_on, color: Colors.amber[600], size: 18),
          const SizedBox(width: 8),
          Text(
            'Harga saat ini: ${_currencyFormat.format(_currentPricePerGram)}/gram',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ==================== MODE 0: ESTIMASI HARGA ====================

  Widget _buildEstimasiSection() {
    return Column(
      children: [
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Estimasi Harga Emas',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Hitung total harga berdasarkan berat emas',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  controller: _weightController,
                  label: 'Berat Emas (gram)',
                  hint: 'Contoh: 5.5',
                  icon: Icons.scale,
                ),
                const SizedBox(height: 20),
                _buildPrimaryButton('HITUNG ESTIMASI', _calculate),
              ],
            ),
          ),
        ),
        if (_estimatedPrice != null) ...[
          const SizedBox(height: 16),
          _buildEstimasiResult(),
        ],
      ],
    );
  }

  Widget _buildEstimasiResult() {
    return Card(
      elevation: 4,
      color: const Color(0xFF1A1A2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Estimasi Harga',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              _currencyFormat.format(_estimatedPrice),
              style: const TextStyle(
                color: Color(0xFFD4AF37),
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${_weightController.text} gram × ${_currencyFormat.format(_currentPricePerGram)}/gram',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== MODE 1: SIMULASI PROFIT ====================

  Widget _buildProfitSection() {
    return Column(
      children: [
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Simulasi Keuntungan Investasi',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Masukkan data pembelian emas Anda untuk\nmelihat untung/rugi vs harga sekarang',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  controller: _profitWeightController,
                  label: 'Berat Emas yang Dimiliki (gram)',
                  hint: 'Contoh: 10',
                  icon: Icons.scale,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _buyPriceController,
                  label: 'Harga Beli per Gram (IDR)',
                  hint: 'Contoh: 950000',
                  icon: Icons.sell,
                ),
                const SizedBox(height: 20),
                _buildPrimaryButton('HITUNG PROFIT', _calculateProfit),
              ],
            ),
          ),
        ),
        if (_profitModal != null) ...[
          const SizedBox(height: 16),
          _buildProfitResult(),
        ],
      ],
    );
  }

  Widget _buildProfitResult() {
    final bool isProfit = (_profitUntungRugi ?? 0) >= 0;
    final Color statusColor = isProfit ? Colors.green : Colors.red;
    final IconData statusIcon =
        isProfit ? Icons.trending_up : Icons.trending_down;

    return Card(
      elevation: 4,
      color: const Color(0xFF1A1A2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Status banner (UNTUNG / RUGI)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: statusColor.withValues(alpha: 0.5)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(statusIcon, color: statusColor, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    isProfit ? 'UNTUNG' : 'RUGI',
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Nilai keuntungan/kerugian besar
            Text(
              '${isProfit ? '+' : ''}${_currencyFormat.format(_profitUntungRugi)}',
              style: TextStyle(
                color: statusColor,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${isProfit ? '+' : ''}${_profitPersentase!.toStringAsFixed(2)}%',
              style: TextStyle(color: statusColor, fontSize: 16),
            ),
            const Divider(color: Colors.white24, height: 28),
            // Rincian
            _buildProfitRow('Modal Awal', _currencyFormat.format(_profitModal), Colors.white70),
            const SizedBox(height: 8),
            _buildProfitRow('Nilai Sekarang', _currencyFormat.format(_profitNilaiSekarang), Colors.white70),
            const SizedBox(height: 8),
            _buildProfitRow(
              isProfit ? 'Keuntungan' : 'Kerugian',
              '${isProfit ? '+' : ''}${_currencyFormat.format(_profitUntungRugi)}',
              statusColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfitRow(String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13)),
        Text(value,
            style: TextStyle(
              color: valueColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            )),
      ],
    );
  }

  // ---- Helper widget yang dipakai di kedua mode ----

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFFD4AF37)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD4AF37), width: 2),
        ),
      ),
    );
  }

  Widget _buildPrimaryButton(String label, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _currentPricePerGram != null ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFD4AF37),
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  @override
  void dispose() {
    _weightController.dispose();
    _profitWeightController.dispose();
    _buyPriceController.dispose();
    super.dispose();
  }
}
