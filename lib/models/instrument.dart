/// Supported futures instruments
class Instrument {
  final String symbol;
  final String name;
  final String description;
  final double tickSize;
  final double tickValue;
  final double marginRequirement;
  final bool isEnabled;

  const Instrument({
    required this.symbol,
    required this.name,
    required this.description,
    required this.tickSize,
    required this.tickValue,
    required this.marginRequirement,
    this.isEnabled = false,
  });

  Instrument copyWith({
    String? symbol,
    String? name,
    String? description,
    double? tickSize,
    double? tickValue,
    double? marginRequirement,
    bool? isEnabled,
  }) {
    return Instrument(
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      description: description ?? this.description,
      tickSize: tickSize ?? this.tickSize,
      tickValue: tickValue ?? this.tickValue,
      marginRequirement: marginRequirement ?? this.marginRequirement,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'name': name,
      'description': description,
      'tickSize': tickSize,
      'tickValue': tickValue,
      'marginRequirement': marginRequirement,
      'isEnabled': isEnabled,
    };
  }

  factory Instrument.fromJson(Map<String, dynamic> json) {
    return Instrument(
      symbol: json['symbol'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      tickSize: (json['tickSize'] as num).toDouble(),
      tickValue: (json['tickValue'] as num).toDouble(),
      marginRequirement: (json['marginRequirement'] as num).toDouble(),
      isEnabled: json['isEnabled'] as bool? ?? false,
    );
  }
}

/// Predefined supported instruments
class SupportedInstruments {
  static const mnq = Instrument(
    symbol: 'MNQ',
    name: 'Micro E-mini Nasdaq-100',
    description: 'Micro E-mini Nasdaq-100 Futures',
    tickSize: 0.25,
    tickValue: 0.50,
    marginRequirement: 1500,
  );

  static const mes = Instrument(
    symbol: 'MES',
    name: 'Micro E-mini S&P 500',
    description: 'Micro E-mini S&P 500 Futures',
    tickSize: 0.25,
    tickValue: 1.25,
    marginRequirement: 1200,
  );

  static const mym = Instrument(
    symbol: 'MYM',
    name: 'Micro E-mini Dow',
    description: 'Micro E-mini Dow Jones Futures',
    tickSize: 1.0,
    tickValue: 0.50,
    marginRequirement: 1000,
  );

  static const m2k = Instrument(
    symbol: 'M2K',
    name: 'Micro E-mini Russell 2000',
    description: 'Micro E-mini Russell 2000 Futures',
    tickSize: 0.10,
    tickValue: 0.50,
    marginRequirement: 800,
  );

  static final List<Instrument> all = [mnq, mes, mym, m2k];

  static Instrument? getBySymbol(String symbol) {
    try {
      return all.firstWhere((i) => i.symbol == symbol);
    } catch (_) {
      return null;
    }
  }
}
