// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WalletModel _$WalletModelFromJson(Map<String, dynamic> json) => WalletModel(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  address: json['address'] as String,
  label: json['label'] as String?,
  balance: (json['balance'] as num).toInt(),
  tokenBalances: (json['token_balances'] as Map<String, dynamic>).map(
    (k, e) =>
        MapEntry(k, TokenBalanceModel.fromJson(e as Map<String, dynamic>)),
  ),
  isDefault: json['is_default'] as bool,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$WalletModelToJson(WalletModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'address': instance.address,
      'label': instance.label,
      'balance': instance.balance,
      'token_balances': instance.tokenBalances,
      'is_default': instance.isDefault,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };

TokenBalanceModel _$TokenBalanceModelFromJson(Map<String, dynamic> json) =>
    TokenBalanceModel(
      mint: json['mint'] as String,
      symbol: json['symbol'] as String,
      name: json['name'] as String,
      balance: (json['balance'] as num).toInt(),
      decimals: (json['decimals'] as num).toInt(),
      logoUrl: json['logo_url'] as String?,
      priceUsd: (json['price_usd'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$TokenBalanceModelToJson(TokenBalanceModel instance) =>
    <String, dynamic>{
      'mint': instance.mint,
      'symbol': instance.symbol,
      'name': instance.name,
      'balance': instance.balance,
      'decimals': instance.decimals,
      'logo_url': instance.logoUrl,
      'price_usd': instance.priceUsd,
    };
