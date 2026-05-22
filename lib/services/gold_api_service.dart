import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/gold_price.dart';
import 'storage_service.dart';

/// Urutan prioritas:
/// 1. metals.live  — harga spot emas (USD/troy ounce)
/// 2. Yahoo Finance — gold futures GC=F sebagai fallback
/// 3. Mock data    — jika semua API gagal (offline, dll)
class GoldApiService {
  static const String _metalsApi = 'https://api.metals.live/v1/spot';

  // Gold futures ticker GC=F di Yahoo Finance — gratis, tanpa API key
  static const String _yahooApi =
      'https://query1.finance.yahoo.com/v8/finance/chart/GC=F?interval=1d&range=1d';

  static const String _exchangeApi =
      'https://api.exchangerate-api.com/v4/latest/USD';
  static const double _fallbackUsdToIdr = 16300.0;

  static Future<GoldPrice> fetchGoldPrice() async {
    try {
      double pricePerOunce = await _fetchFromMetalsLive() ?? 0.0;
      if (pricePerOunce <= 0) {
        pricePerOunce = await _fetchFromYahoo() ?? 0.0;
      }

      if (pricePerOunce <= 0) {
        throw Exception('Semua sumber harga emas tidak dapat diakses');
      }

      // Step 2: Ambil kurs USD -> IDR
      final double usdToIdr =
          await _fetchExchangeRate() ?? _fallbackUsdToIdr;

      // Step 3: Hitung harga per gram IDR
      final double? lastPrice = await StorageService.getLastPrice();
      final goldPrice = GoldPrice.fromApiData(
        pricePerOunceUsd: pricePerOunce,
        usdToIdr: usdToIdr,
        lastPrice: lastPrice,
        timestamp: DateTime.now(),
      );

      await StorageService.saveLastPrice(goldPrice.pricePerGram);
      // Simpan ke histori harga untuk grafik (hanya data real dari API)
      await StorageService.addPriceDataPoint(goldPrice.pricePerGram);
      return goldPrice;
    } catch (_) {
      final double? lastPrice = await StorageService.getLastPrice();
      return GoldPrice.mock(lastPrice);
    }
  }

  /// Ambil harga dari metals.live
  /// Response format: [{"gold": 3320.50}, {"silver": ...}] atau {"gold": 3320.50}
  static Future<double?> _fetchFromMetalsLive() async {
    try {
      final response = await http
          .get(Uri.parse(_metalsApi))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);

      if (decoded is List) {
        for (final item in decoded) {
          if (item is Map && item.containsKey('gold')) {
            return (item['gold'] as num).toDouble();
          }
        }
      } else if (decoded is Map && decoded.containsKey('gold')) {
        return (decoded['gold'] as num).toDouble();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Ambil harga dari Yahoo Finance (gold futures GC=F)
  /// Tidak perlu API key, gratis
  static Future<double?> _fetchFromYahoo() async {
    try {
      final response = await http
          .get(
            Uri.parse(_yahooApi),
            headers: {
              'User-Agent': 'Mozilla/5.0 (compatible; GoldPriceApp/1.0)',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body);
      final results = data['chart']?['result'] as List?;
      if (results == null || results.isEmpty) return null;

      final price = results[0]['meta']?['regularMarketPrice'];
      if (price == null) return null;

      return (price as num).toDouble();
    } catch (_) {
      return null;
    }
  }

  /// Ambil kurs USD -> IDR dari exchangerate-api.com
  static Future<double?> _fetchExchangeRate() async {
    try {
      final response = await http
          .get(Uri.parse(_exchangeApi))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body);
      return (data['rates']['IDR'] as num).toDouble();
    } catch (_) {
      return null;
    }
  }
}
