import 'dart:convert';
import '../models/calculation_history.dart';
import '../models/price_data_point.dart';
import '../models/price_target.dart';
import '../storage/local_storage.dart';

/// Service untuk mengelola penyimpanan data lokal
/// Menggunakan JSON encoding untuk menyimpan list object ke SharedPreferences
class StorageService {
  static const String _historyKey = 'calculation_history';
  static const String _targetKey = 'price_targets';
  static const String _lastPriceKey = 'last_gold_price';
  static Future<List<CalculationHistory>> getHistory() async {
    final String? jsonString = await LocalStorage.getString(_historyKey);
    if (jsonString == null) return [];
    
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((e) => CalculationHistory.fromJson(e)).toList();
  }

  static Future<void> addHistory(CalculationHistory history) async {
    final List<CalculationHistory> current = await getHistory();
    current.insert(0, history); // Tambah di awal list (terbaru di atas)
    
    // Batasi maksimal 50 item agar storage tidak membengkak
    if (current.length > 50) current.removeLast();
    
    final String jsonString = jsonEncode(
      current.map((e) => e.toJson()).toList(),
    );
    await LocalStorage.setString(_historyKey, jsonString);
  }

  static Future<void> clearHistory() async {
    await LocalStorage.remove(_historyKey);
  }

  // ==================== TARGET HARGA ====================

  static Future<List<PriceTarget>> getTargets() async {
    final String? jsonString = await LocalStorage.getString(_targetKey);
    if (jsonString == null) return [];
    
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((e) => PriceTarget.fromJson(e)).toList();
  }

  static Future<void> addTarget(PriceTarget target) async {
    final List<PriceTarget> current = await getTargets();
    current.add(target);
    
    final String jsonString = jsonEncode(
      current.map((e) => e.toJson()).toList(),
    );
    await LocalStorage.setString(_targetKey, jsonString);
  }

  static Future<void> removeTarget(String id) async {
    final List<PriceTarget> current = await getTargets();
    current.removeWhere((t) => t.id == id);
    
    final String jsonString = jsonEncode(
      current.map((e) => e.toJson()).toList(),
    );
    await LocalStorage.setString(_targetKey, jsonString);
  }

  // ==================== HARGA TERAKHIR (untuk perubahan harian) ====================

  static Future<double?> getLastPrice() async {
    return await LocalStorage.getDouble(_lastPriceKey);
  }

  static Future<void> saveLastPrice(double price) async {
    await LocalStorage.setDouble(_lastPriceKey, price);
  }

  // ==================== HISTORI HARGA (untuk grafik) ====================

  static const String _priceHistoryKey = 'price_data_history';

  static Future<List<PriceDataPoint>> getPriceHistory() async {
    final String? json = await LocalStorage.getString(_priceHistoryKey);
    if (json == null) return [];
    try {
      final List<dynamic> list = jsonDecode(json);
      return list
          .map((e) => PriceDataPoint.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> addPriceDataPoint(double price) async {
    final List<PriceDataPoint> history = await getPriceHistory();
    history.add(PriceDataPoint(price: price, timestamp: DateTime.now()));

    // Simpan maksimal 50 titik data
    if (history.length > 50) history.removeAt(0);

    await LocalStorage.setString(
      _priceHistoryKey,
      jsonEncode(history.map((e) => e.toJson()).toList()),
    );
  }
}