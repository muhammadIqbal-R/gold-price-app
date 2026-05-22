/// Model untuk menyimpan hasil perhitungan estimasi harga emas
/// Data ini akan diserialisasi ke JSON untuk disimpan di SharedPreferences
class CalculationHistory {
  final String id;              // Unique identifier
  final double weight;          // Berat emas dalam gram
  final double pricePerGram;    // Harga per gram saat perhitungan
  final double totalPrice;      // Total estimasi harga
  final DateTime calculatedAt;  // Waktu perhitungan

  CalculationHistory({
    required this.id,
    required this.weight,
    required this.pricePerGram,
    required this.totalPrice,
    required this.calculatedAt,
  });

  /// Mengubah object ke Map (untuk JSON encoding)
  Map<String, dynamic> toJson() => {
    'id': id,
    'weight': weight,
    'pricePerGram': pricePerGram,
    'totalPrice': totalPrice,
    'calculatedAt': calculatedAt.toIso8601String(),
  };

  /// Membuat object dari Map (untuk JSON decoding)
  factory CalculationHistory.fromJson(Map<String, dynamic> json) {
    return CalculationHistory(
      id: json['id'] as String,
      weight: (json['weight'] as num).toDouble(),
      pricePerGram: (json['pricePerGram'] as num).toDouble(),
      totalPrice: (json['totalPrice'] as num).toDouble(),
      calculatedAt: DateTime.parse(json['calculatedAt'] as String),
    );
  }
}