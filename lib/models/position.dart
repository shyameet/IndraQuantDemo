/// Trading position
class Position {
  final String id;
  final String instrument;
  final String side; // 'long' or 'short'
  final int quantity;
  final double entryPrice;
  final double? currentPrice;
  final DateTime openTime;
  final double? stopLoss;
  final double? takeProfit;

  Position({
    required this.id,
    required this.instrument,
    required this.side,
    required this.quantity,
    required this.entryPrice,
    this.currentPrice,
    required this.openTime,
    this.stopLoss,
    this.takeProfit,
  });

  double get unrealizedPnL {
    if (currentPrice == null) return 0;
    final priceDiff = side == 'long' 
        ? (currentPrice! - entryPrice) 
        : (entryPrice - currentPrice!);
    return priceDiff * quantity;
  }

  double get unrealizedPnLPercent {
    if (currentPrice == null || entryPrice == 0) return 0;
    return (unrealizedPnL / (entryPrice * quantity)) * 100;
  }

  Position copyWith({
    String? id,
    String? instrument,
    String? side,
    int? quantity,
    double? entryPrice,
    double? currentPrice,
    DateTime? openTime,
    double? stopLoss,
    double? takeProfit,
  }) {
    return Position(
      id: id ?? this.id,
      instrument: instrument ?? this.instrument,
      side: side ?? this.side,
      quantity: quantity ?? this.quantity,
      entryPrice: entryPrice ?? this.entryPrice,
      currentPrice: currentPrice ?? this.currentPrice,
      openTime: openTime ?? this.openTime,
      stopLoss: stopLoss ?? this.stopLoss,
      takeProfit: takeProfit ?? this.takeProfit,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'instrument': instrument,
      'side': side,
      'quantity': quantity,
      'entryPrice': entryPrice,
      'currentPrice': currentPrice,
      'openTime': openTime.toIso8601String(),
      'stopLoss': stopLoss,
      'takeProfit': takeProfit,
    };
  }

  factory Position.fromJson(Map<String, dynamic> json) {
    return Position(
      id: json['id'] as String,
      instrument: json['instrument'] as String,
      side: json['side'] as String,
      quantity: json['quantity'] as int,
      entryPrice: (json['entryPrice'] as num).toDouble(),
      currentPrice: json['currentPrice'] != null 
          ? (json['currentPrice'] as num).toDouble() 
          : null,
      openTime: DateTime.parse(json['openTime'] as String),
      stopLoss: json['stopLoss'] != null 
          ? (json['stopLoss'] as num).toDouble() 
          : null,
      takeProfit: json['takeProfit'] != null 
          ? (json['takeProfit'] as num).toDouble() 
          : null,
    );
  }
}
