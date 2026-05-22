import 'package:flutter/material.dart';
import 'calculator_screen.dart';
import 'history_screen.dart';
import 'target_screen.dart';
import '../models/gold_price.dart';
import '../models/price_data_point.dart';
import '../services/gold_api_service.dart';
import '../services/storage_service.dart';
import '../widgets/gold_price_card.dart';
import '../widgets/price_change_indicator.dart';
import '../widgets/price_chart_widget.dart';

/// HomeScreen sebagai container utama dengan BottomNavigationBar
/// Menggunakan StatefulWidget karena index tab bisa berubah
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  // Key untuk memaksa HomeContent dan HistoryScreen rebuild & reload data
  Key _homeContentKey = UniqueKey();
  Key _historyKey = UniqueKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aplikasi Harga Emas'),
        backgroundColor: const Color(0xFFD4AF37),
        foregroundColor: Colors.black,
        elevation: 0,
        actions: _currentIndex == 0
            ? [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  // Mengubah key memaksa HomeContent rebuild → initState dipanggil ulang → data di-reload
                  onPressed: () => setState(() => _homeContentKey = UniqueKey()),
                ),
              ]
            : null,
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeContent(key: _homeContentKey),
          const CalculatorScreen(),
          HistoryScreen(key: _historyKey),
          const TargetScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            // Setiap kali user buka tab Riwayat, paksa reload data terbaru
            if (index == 2) _historyKey = UniqueKey();
            _currentIndex = index;
          });
        },
        selectedItemColor: const Color(0xFFD4AF37),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(icon: Icon(Icons.calculate), label: 'Kalkulator'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Riwayat'),
          BottomNavigationBarItem(icon: Icon(Icons.track_changes), label: 'Target'),
        ],
      ),
    );
  }
}

/// StatefulWidget untuk konten beranda (harga emas + info)
/// Stateful karena data harga berubah-ubah (fetch dari API)
class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  GoldPrice? _goldPrice;
  List<PriceDataPoint> _priceHistory = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    // Fetch harga API dan histori penyimpanan secara bersamaan
    final results = await Future.wait([
      GoldApiService.fetchGoldPrice(),
      StorageService.getPriceHistory(),
    ]);
    setState(() {
      _goldPrice = results[0] as GoldPrice;
      _priceHistory = results[1] as List<PriceDataPoint>;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFD4AF37)),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: const Color(0xFFD4AF37),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Badge status data (live / estimasi)
            _buildDataSourceBadge(),
            const SizedBox(height: 8),
            // Card harga emas (StatelessWidget)
            GoldPriceCard(goldPrice: _goldPrice!),
            const SizedBox(height: 16),
            // Indikator perubahan (StatelessWidget)
            PriceChangeIndicator(
              change: _goldPrice!.change,
              changePercent: _goldPrice!.changePercent,
            ),
            const SizedBox(height: 16),
            // Grafik tren harga (StatelessWidget)
            PriceChartWidget(history: _priceHistory),
            const SizedBox(height: 16),
            _buildInfoSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildDataSourceBadge() {
    final bool isLive = _goldPrice?.isLiveData ?? false;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isLive ? Colors.green.shade100 : Colors.orange.shade100,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isLive ? Colors.green : Colors.orange,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isLive ? Icons.wifi : Icons.wifi_off,
                size: 14,
                color: isLive ? Colors.green : Colors.orange,
              ),
              const SizedBox(width: 4),
              Text(
                isLive ? 'Data Langsung (API)' : 'Data Estimasi (Offline)',
                style: TextStyle(
                  fontSize: 12,
                  color: isLive ? Colors.green.shade800 : Colors.orange.shade800,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informasi',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildInfoItem('Harga per Troy Ounce', '\$${_goldPrice?.pricePerOunce.toStringAsFixed(2) ?? '-'}'),
            _buildInfoItem('Mata Uang', 'Rupiah (IDR)'),
            _buildInfoItem('Satuan', '1 Gram'),
            _buildInfoItem('Update Terakhir', _formatDate(_goldPrice?.lastUpdated)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}