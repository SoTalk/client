import 'package:json_annotation/json_annotation.dart';

part 'passkey_models.g.dart';

/// Request to begin passkey registration
@JsonSerializable()
class RegisterPasskeyBeginRequest {
  RegisterPasskeyBeginRequest();

  factory RegisterPasskeyBeginRequest.fromJson(Map<String, dynamic> json) =>
      _$RegisterPasskeyBeginRequestFromJson(json);

  Map<String, dynamic> toJson() => _$RegisterPasskeyBeginRequestToJson(this);
}

/// Response from begin passkey registration
/// Contains WebAuthn credential creation options as JSON
@JsonSerializable()
class RegisterPasskeyBeginResponse {
  @JsonKey(name: 'credential_creation_options')
  final Map<String, dynamic> credentialCreationOptions;

  RegisterPasskeyBeginResponse({
    required this.credentialCreationOptions,
  });

  factory RegisterPasskeyBeginResponse.fromJson(Map<String, dynamic> json) =>
      _$RegisterPasskeyBeginResponseFromJson(json);

  Map<String, dynamic> toJson() => _$RegisterPasskeyBeginResponseToJson(this);
}

/// Request to finish passkey registration
/// Contains the credential response from the authenticator
@JsonSerializable()
class RegisterPasskeyFinishRequest {
  @JsonKey(name: 'credential_response')
  final Map<String, dynamic> credentialResponse;

  RegisterPasskeyFinishRequest({
    required this.credentialResponse,
  });

  factory RegisterPasskeyFinishRequest.fromJson(Map<String, dynamic> json) =>
      _$RegisterPasskeyFinishRequestFromJson(json);

  Map<String, dynamic> toJson() => _$RegisterPasskeyFinishRequestToJson(this);
}

/// Response from finish passkey registration
@JsonSerializable()
class RegisterPasskeyFinishResponse {
  @JsonKey(name: 'credential_id')
  final String credentialId;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  RegisterPasskeyFinishResponse({
    required this.credentialId,
    required this.createdAt,
  });

  factory RegisterPasskeyFinishResponse.fromJson(Map<String, dynamic> json) =>
      _$RegisterPasskeyFinishResponseFromJson(json);

  Map<String, dynamic> toJson() => _$RegisterPasskeyFinishResponseToJson(this);
}

/// Request to begin passkey authentication
@JsonSerializable()
class AuthenticatePasskeyBeginRequest {
  AuthenticatePasskeyBeginRequest();

  factory AuthenticatePasskeyBeginRequest.fromJson(
          Map<String, dynamic> json) =>
      _$AuthenticatePasskeyBeginRequestFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AuthenticatePasskeyBeginRequestToJson(this);
}

/// Response from begin passkey authentication
/// Contains WebAuthn credential request options as JSON
@JsonSerializable()
class AuthenticatePasskeyBeginResponse {
  @JsonKey(name: 'credential_request_options')
  final Map<String, dynamic> credentialRequestOptions;

  AuthenticatePasskeyBeginResponse({
    required this.credentialRequestOptions,
  });

  factory AuthenticatePasskeyBeginResponse.fromJson(
          Map<String, dynamic> json) =>
      _$AuthenticatePasskeyBeginResponseFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AuthenticatePasskeyBeginResponseToJson(this);
}

/// Request to finish passkey authentication
/// Contains the assertion response from the authenticator
@JsonSerializable()
class AuthenticatePasskeyFinishRequest {
  @JsonKey(name: 'assertion_response')
  final Map<String, dynamic> assertionResponse;

  AuthenticatePasskeyFinishRequest({
    required this.assertionResponse,
  });

  factory AuthenticatePasskeyFinishRequest.fromJson(
          Map<String, dynamic> json) =>
      _$AuthenticatePasskeyFinishRequestFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AuthenticatePasskeyFinishRequestToJson(this);
}

/// Response from finish passkey authentication
@JsonSerializable()
class AuthenticatePasskeyFinishResponse {
  final bool success;
  final String? message;

  AuthenticatePasskeyFinishResponse({
    required this.success,
    this.message,
  });

  factory AuthenticatePasskeyFinishResponse.fromJson(
          Map<String, dynamic> json) =>
      _$AuthenticatePasskeyFinishResponseFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AuthenticatePasskeyFinishResponseToJson(this);
}

/// Passkey credential info
@JsonSerializable()
class PasskeyModel {
  @JsonKey(name: 'credential_id')
  final String credentialId;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'last_used_at')
  final DateTime? lastUsedAt;
  final List<String>? transports;
  @JsonKey(name: 'backup_eligible')
  final bool? backupEligible;
  @JsonKey(name: 'backup_state')
  final bool? backupState;

  PasskeyModel({
    required this.credentialId,
    required this.createdAt,
    this.lastUsedAt,
    this.transports,
    this.backupEligible,
    this.backupState,
  });

  factory PasskeyModel.fromJson(Map<String, dynamic> json) =>
      _$PasskeyModelFromJson(json);

  Map<String, dynamic> toJson() => _$PasskeyModelToJson(this);
}

/// Response for getting user's passkeys
@JsonSerializable()
class GetPasskeysResponse {
  final List<PasskeyModel> passkeys;

  GetPasskeysResponse({
    required this.passkeys,
  });

  factory GetPasskeysResponse.fromJson(Map<String, dynamic> json) =>
      _$GetPasskeysResponseFromJson(json);

  Map<String, dynamic> toJson() => _$GetPasskeysResponseToJson(this);
}
