import 'package:equatable/equatable.dart';

/// Wallet domain entity
class Wallet extends Equatable {
  final String id;
  final String userId;
  final String address;
  final String? label;
  final int balance; // lamports
  final Map<String, TokenBalance> tokenBalances;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Wallet({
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

  @override
  List<Object?> get props => [
        id,
        userId,
        address,
        label,
        balance,
        tokenBalances,
        isDefault,
        createdAt,
        updatedAt,
      ];

  Wallet copyWith({
    String? id,
    String? userId,
    String? address,
    String? label,
    int? balance,
    Map<String, TokenBalance>? tokenBalances,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Wallet(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      address: address ?? this.address,
      label: label ?? this.label,
      balance: balance ?? this.balance,
      tokenBalances: tokenBalances ?? this.tokenBalances,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Get balance in SOL (from lamports)
  double get balanceInSol => balance / 1000000000;
}

/// Token balance entity
class TokenBalance extends Equatable {
  final String mint;
  final String symbol;
  final String name;
  final int balance;
  final int decimals;
  final String? logoUrl;
  final double? priceUsd;

  const TokenBalance({
    required this.mint,
    required this.symbol,
    required this.name,
    required this.balance,
    required this.decimals,
    this.logoUrl,
    this.priceUsd,
  });

  @override
  List<Object?> get props => [
        mint,
        symbol,
        name,
        balance,
        decimals,
        logoUrl,
        priceUsd,
      ];

  TokenBalance copyWith({
    String? mint,
    String? symbol,
    String? name,
    int? balance,
    int? decimals,
    String? logoUrl,
    double? priceUsd,
  }) {
    return TokenBalance(
      mint: mint ?? this.mint,
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      decimals: decimals ?? this.decimals,
      logoUrl: logoUrl ?? this.logoUrl,
      priceUsd: priceUsd ?? this.priceUsd,
    );
  }

  /// Get balance in token units (from raw balance)
  double get balanceInTokens => balance / (10 * decimals);
}
