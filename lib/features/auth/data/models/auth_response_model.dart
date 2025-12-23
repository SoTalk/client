import 'package:json_annotation/json_annotation.dart';

import 'user_model.dart';

part 'auth_response_model.g.dart';

/// Auth response model
/// Backend returns tokens, user data, and optionally mnemonic (for register)
@JsonSerializable()
class AuthResponseModel {
  final UserModel user;
  @JsonKey(name: 'access_token')
  final String accessToken;
  @JsonKey(name: 'refresh_token')
  final String refreshToken;
  @JsonKey(name: 'expires_at')
  final DateTime expiresAt;
  @JsonKey(name: 'wallet_address')
  final String walletAddress;
  @JsonKey(name: 'public_key')
  final String publicKey;
  @JsonKey(name: 'mnemonic')
  final String? mnemonic; // Only for register

  AuthResponseModel({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    required this.walletAddress,
    required this.publicKey,
    this.mnemonic,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$AuthResponseModelToJson(this);
}
