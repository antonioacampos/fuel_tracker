class FuelRecord {
  final int? id;
  final DateTime date;
  final double kmInitial;
  final double kmFinal;
  final double liters;
  final double price;

  FuelRecord({
    this.id,
    required this.date,
    required this.kmInitial,
    required this.kmFinal,
    required this.liters,
    required this.price,
  });

  double get kmTraveled => kmFinal - kmInitial;
  double get totalCost => liters * price;
  double get kmPerLiter => kmTraveled / liters;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'kmInitial': kmInitial,
      'kmFinal': kmFinal,
      'liters': liters,
      'price': price,
    };
  }

  factory FuelRecord.fromMap(Map<String, dynamic> map) {
    return FuelRecord(
      id: map['id'],
      date: DateTime.parse(map['date']),
      kmInitial: map['kmInitial'],
      kmFinal: map['kmFinal'],
      liters: map['liters'],
      price: map['price'],
    );
  }
}
