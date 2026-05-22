/// Model untuk satu titik data harga emas pada waktu tertentu
/// Digunakan untuk membangun grafik tren harga
class PriceDataPoint {
  final double price;
  final DateTime timestamp;

  PriceDataPoint({required this.price, required this.timestamp});

  Map<String, dynamic> toJson() => {
    'price': price,
    'timestamp': timestamp.toIso8601String(),
  };

  factory PriceDataPoint.fromJson(Map<String, dynamic> json) => PriceDataPoint(
    price: (json['price'] as num).toDouble(),
    timestamp: DateTime.parse(json['timestamp'] as String),
  );
}
