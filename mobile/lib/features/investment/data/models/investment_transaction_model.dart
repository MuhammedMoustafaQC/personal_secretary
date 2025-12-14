import 'package:equatable/equatable.dart';
import 'investment_asset_model.dart';

class InvestmentTransactionModel extends Equatable {
  final String id;
  final String assetId;
  final String userId;
  final InvestmentType assetType;
  final double? certificateValue; // للشهادات
  final double? monthlyReturn; // للشهادات
  final double? grams; // للذهب
  final int? karat; // للذهب
  final int? shares; // للأسهم
  final double? buyPrice; // للأسهم
  final DateTime createdAt;
  final DateTime updatedAt;

  const InvestmentTransactionModel({
    required this.id,
    required this.assetId,
    required this.userId,
    required this.assetType,
    this.certificateValue,
    this.monthlyReturn,
    this.grams,
    this.karat,
    this.shares,
    this.buyPrice,
    required this.createdAt,
    required this.updatedAt,
  });

  /// قيمة التقدم نحو الهدف وفق نوع الأصل
  double get progressUnits {
    switch (assetType) {
      case InvestmentType.certificate:
        return certificateValue ?? 0;
      case InvestmentType.gold:
        return grams ?? 0;
      case InvestmentType.stock:
        return shares?.toDouble() ?? 0;
    }
  }

  InvestmentTransactionModel copyWith({
    String? id,
    String? assetId,
    String? userId,
    InvestmentType? assetType,
    double? certificateValue,
    double? monthlyReturn,
    double? grams,
    int? karat,
    int? shares,
    double? buyPrice,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return InvestmentTransactionModel(
      id: id ?? this.id,
      assetId: assetId ?? this.assetId,
      userId: userId ?? this.userId,
      assetType: assetType ?? this.assetType,
      certificateValue: certificateValue ?? this.certificateValue,
      monthlyReturn: monthlyReturn ?? this.monthlyReturn,
      grams: grams ?? this.grams,
      karat: karat ?? this.karat,
      shares: shares ?? this.shares,
      buyPrice: buyPrice ?? this.buyPrice,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'assetId': assetId,
      'userId': userId,
      'assetType': assetType.name,
      'certificateValue': certificateValue,
      'monthlyReturn': monthlyReturn,
      'grams': grams,
      'karat': karat,
      'shares': shares,
      'buyPrice': buyPrice,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory InvestmentTransactionModel.fromMap(Map<String, dynamic> map) {
    return InvestmentTransactionModel(
      id: map['id'] as String,
      assetId: map['assetId'] as String,
      userId: map['userId'] as String,
      assetType: InvestmentType.values.firstWhere(
        (t) => t.name == (map['assetType'] as String? ?? 'stock'),
        orElse: () => InvestmentType.stock,
      ),
      certificateValue: map['certificateValue'] != null
          ? (map['certificateValue'] as num).toDouble()
          : null,
      monthlyReturn: map['monthlyReturn'] != null
          ? (map['monthlyReturn'] as num).toDouble()
          : null,
      grams: map['grams'] != null ? (map['grams'] as num).toDouble() : null,
      karat: map['karat'] as int?,
      shares: map['shares'] as int?,
      buyPrice:
          map['buyPrice'] != null ? (map['buyPrice'] as num).toDouble() : null,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  @override
  List<Object?> get props => [
        id,
        assetId,
        userId,
        assetType,
        certificateValue,
        monthlyReturn,
        grams,
        karat,
        shares,
        buyPrice,
        createdAt,
        updatedAt,
      ];
}
