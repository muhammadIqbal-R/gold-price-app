/// Model untuk menyimpan informasi harga emas
/// Menggunakan null safety (Dart 3.x) - semua field required harus diisi
class GoldPrice {
  final double pricePerGram;
  final double pricePerOunce;
  final double change;
  final double changePercent;
  final DateTime lastUpdated;
  final String currency;
  final bool isLiveData; // true = dari API nyata, false = data estimasi/mock

  GoldPrice({
    required this.pricePerGram,
    required this.pricePerOunce,
    required this.change,
    required this.changePercent,
    required this.lastUpdated,
    this.currency = 'IDR',
    this.isLiveData = true,
  });

  /// Factory constructor untuk membuat object dari data API
  /// Parameter:
  /// - pricePerOunceUsd: harga dari API (USD per troy ounce)
  /// - usdToIdr: kurs konversi USD ke IDR
  /// - lastPrice: harga terakhir yang tersimpan (untuk hitung perubahan)
  factory GoldPrice.fromApiData({
    required double pricePerOunceUsd,
    required double usdToIdr,
    required double? lastPrice,
    required DateTime timestamp,
  }) {
    // 1 troy ounce = 31.1034768 gram (standar internasional)
    const double gramsPerOunce = 31.1034768;
    
    // Konversi ke IDR per gram
    double pricePerGramUsd = pricePerOunceUsd / gramsPerOunce;
    double pricePerGramIdr = pricePerGramUsd * usdToIdr;

    // Hitung perubahan jika ada data sebelumnya
    double change = 0.0;
    double changePercent = 0.0;
    
    if (lastPrice != null && lastPrice > 0) {
      change = pricePerGramIdr - lastPrice;
      changePercent = (change / lastPrice) * 100;
    }

    return GoldPrice(
      pricePerGram: pricePerGramIdr,
      pricePerOunce: pricePerOunceUsd,
      change: change,
      changePercent: changePercent,
      lastUpdated: timestamp,
      currency: 'IDR',
      isLiveData: true,
    );
  }

  /// Factory untuk mock data jika API gagal (fallback)
  factory GoldPrice.mock(double? lastPrice) {
    // Perkiraan harga emas Mei 2026: ~$4.500/oz × Rp 16.300 ÷ 31.1034768 gram/oz ≈ Rp 2.360.000
    double pricePerGram = 2360000.0;
    double change = 0.0;
    double changePercent = 0.0;

    if (lastPrice != null && lastPrice > 0) {
      change = pricePerGram - lastPrice;
      changePercent = (change / lastPrice) * 100;
    }

    return GoldPrice(
      pricePerGram: pricePerGram,
      pricePerOunce: 4500.0,
      change: change,
      changePercent: changePercent,
      lastUpdated: DateTime.now(),
      currency: 'IDR',
      isLiveData: false,
    );
  }
}