/// Model untuk menyimpan target harga emas yang diinginkan pengguna
class PriceTarget {
  final String id;          // Unique identifier
  final double targetPrice; // Harga target dalam IDR
  final String note;        // Catatan pengguna
  final DateTime createdAt; // Waktu pembuatan target

  PriceTarget({
    required this.id,
    required this.targetPrice,
    required this.note,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'targetPrice': targetPrice,
    'note': note,
    'createdAt': createdAt.toIso8601String(),
  };

  factory PriceTarget.fromJson(Map<String, dynamic> json) {
    return PriceTarget(
      id: json['id'] as String,
      targetPrice: (json['targetPrice'] as num).toDouble(),
      note: json['note'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}