import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/wallet.dart';

part 'wallet_model.g.dart';

/// Wallet data model for API responses
/// Maps JSON from backend to domain Wallet entity
@JsonSerializable()
class WalletModel {
  final String id;
  @JsonKey(name: 'user_id')
  final String userId;
  final String address;
  final String? label;
  final int balance;
  @JsonKey(name: 'token_balances')
  final Map<String, TokenBalanceModel> tokenBalances;
  @JsonKey(name: 'is_default')
  final bool isDefault;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  WalletModel({
    required this.id,
    required this.userId,
    required this.address,
    this.label,
    required this.balance,
    required this.tokenBalances,
    required this.isDefault,
    required this.createdAt,
    required this.updatedAt,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) =>
      _$WalletModelFromJson(json);

  Map<String, dynamic> toJson() => _$WalletModelToJson(this);

  /// Convert model to domain entity
  Wallet toEntity() {
    return Wallet(
      id: id,
      userId: userId,
      address: address,
      label: label,
      balance: balance,
      tokenBalances: tokenBalances.map(
        (key, value) => MapEntry(key, value.toEntity()),
      ),
      isDefault: isDefault,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Create model from domain entity
  factory WalletModel.fromEntity(Wallet wallet) {
    return WalletModel(
      id: wallet.id,
      userId: wallet.userId,
      address: wallet.address,
      label: wallet.label,
      balance: wallet.balance,
      tokenBalances: wallet.tokenBalances.map(
        (key, value) => MapEntry(key, TokenBalanceModel.fromEntity(value)),
      ),
      isDefault: wallet.isDefault,
      createdAt: wallet.createdAt,
      updatedAt: wallet.updatedAt,
    );
  }
}

/// Token balance data model
@JsonSerializable()
class TokenBalanceModel {
  final String mint;
  final String symbol;
  final String name;
  final int balance;
  final int decimals;
  @JsonKey(name: 'logo_url')
  final String? logoUrl;
  @JsonKey(name: 'price_usd')
  final double? priceUsd;

  TokenBalanceModel({
    required this.mint,
    required this.symbol,
    required this.name,
    required this.balance,
    required this.decimals,
    this.logoUrl,
    this.priceUsd,
  });

  factory TokenBalanceModel.fromJson(Map<String, dynamic> json) =>
      _$TokenBalanceModelFromJson(json);

  Map<String, dynamic> toJson() => _$TokenBalanceModelToJson(this);

  /// Convert model to domain entity
  TokenBalance toEntity() {
    return TokenBalance(
      mint: mint,
      symbol: symbol,
      name: name,
      balance: balance,
      decimals: decimals,
      logoUrl: logoUrl,
      priceUsd: priceUsd,
    );
  }

  /// Create model from domain entity
  factory TokenBalanceModel.fromEntity(TokenBalance tokenBalance) {
    return TokenBalanceModel(
      mint: tokenBalance.mint,
      symbol: tokenBalance.symbol,
      name: tokenBalance.name,
      balance: tokenBalance.balance,
      decimals: tokenBalance.decimals,
      logoUrl: tokenBalance.logoUrl,
      priceUsd: tokenBalance.priceUsd,
    );
  }
}
