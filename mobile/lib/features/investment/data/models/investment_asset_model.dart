import 'package:equatable/equatable.dart';

/// Supported investment types
enum InvestmentType { stock, gold, certificate }

class InvestmentAssetModel extends Equatable {
  final String id;
  final String userId;
  final String name; // مثال: كود السهم أو اسم الذهب أو الشهادة
  final InvestmentType assetType; // stock | gold | certificate
  final double amountInvested; // القيمة المبدئية (افتراضي 0 حالياً)
  final double currentValue; // القيمة الحالية (افتراضي 0 حالياً)
  final double? targetValue; // الهدف العددي (حسب النوع)
  final double? monthlyReturn; // متوسط العائد الشهري (للشهادات)
  final int quantity; // وحدات/أسهم/جرامات مسجلة وقت الإنشاء (افتراضي 0)
  final DateTime purchaseDate;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const InvestmentAssetModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.assetType,
    required this.amountInvested,
    required this.currentValue,
    this.targetValue,
    this.monthlyReturn,
    required this.quantity,
    required this.purchaseDate,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Calculate ROI (Return on Investment)
  double get roi {
    if (amountInvested == 0) return 0;
    return ((currentValue - amountInvested) / amountInvested) * 100;
  }

  /// Calculate profit/loss
  double get profitLoss => currentValue - amountInvested;

  /// Check if profit or loss
  bool get isProfit => currentValue >= amountInvested;

  /// Progress toward target (0-100%)
  double get targetProgress {
    if (targetValue == null || targetValue == 0) return 0;
    return (currentValue / targetValue!) * 100;
  }

  /// Format currency with EGP
  String formatAmount(double amount) => '${amount.toStringAsFixed(2)} EGP';

  /// Copy with method
  InvestmentAssetModel copyWith({
    String? id,
    String? userId,
    String? name,
    InvestmentType? assetType,
    double? amountInvested,
    double? currentValue,
    double? targetValue,
    double? monthlyReturn,
    int? quantity,
    DateTime? purchaseDate,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return InvestmentAssetModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      assetType: assetType ?? this.assetType,
      amountInvested: amountInvested ?? this.amountInvested,
      currentValue: currentValue ?? this.currentValue,
      targetValue: targetValue ?? this.targetValue,
      monthlyReturn: monthlyReturn ?? this.monthlyReturn,
      quantity: quantity ?? this.quantity,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convert to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'assetType': assetType.name,
      'amountInvested': amountInvested,
      'currentValue': currentValue,
      'targetValue': targetValue,
      'monthlyReturn': monthlyReturn,
      'quantity': quantity,
      'purchaseDate': purchaseDate.toIso8601String(),
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Create from Firestore map
  factory InvestmentAssetModel.fromMap(Map<String, dynamic> map) {
    return InvestmentAssetModel(
      id: map['id'] as String,
      userId: map['userId'] as String,
      name: map['name'] as String,
      assetType: InvestmentType.values.firstWhere(
        (t) => t.name == (map['assetType'] as String? ?? 'stock'),
        orElse: () => InvestmentType.stock,
      ),
      amountInvested: (map['amountInvested'] as num).toDouble(),
      currentValue: (map['currentValue'] as num).toDouble(),
      targetValue: map['targetValue'] != null
          ? (map['targetValue'] as num).toDouble()
          : null,
      monthlyReturn: map['monthlyReturn'] != null
          ? (map['monthlyReturn'] as num).toDouble()
          : null,
      quantity: map['quantity'] as int,
      purchaseDate: DateTime.parse(map['purchaseDate'] as String),
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    name,
    assetType,
    amountInvested,
    currentValue,
    targetValue,
    monthlyReturn,
    quantity,
    purchaseDate,
    notes,
    createdAt,
    updatedAt,
  ];
}
