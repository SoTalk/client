// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'passkey_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegisterPasskeyBeginRequest _$RegisterPasskeyBeginRequestFromJson(
  Map<String, dynamic> json,
) => RegisterPasskeyBeginRequest();

Map<String, dynamic> _$RegisterPasskeyBeginRequestToJson(
  RegisterPasskeyBeginRequest instance,
) => <String, dynamic>{};

RegisterPasskeyBeginResponse _$RegisterPasskeyBeginResponseFromJson(
  Map<String, dynamic> json,
) => RegisterPasskeyBeginResponse(
  credentialCreationOptions:
      json['credential_creation_options'] as Map<String, dynamic>,
);

Map<String, dynamic> _$RegisterPasskeyBeginResponseToJson(
  RegisterPasskeyBeginResponse instance,
) => <String, dynamic>{
  'credential_creation_options': instance.credentialCreationOptions,
};

RegisterPasskeyFinishRequest _$RegisterPasskeyFinishRequestFromJson(
  Map<String, dynamic> json,
) => RegisterPasskeyFinishRequest(
  credentialResponse: json['credential_response'] as Map<String, dynamic>,
);

Map<String, dynamic> _$RegisterPasskeyFinishRequestToJson(
  RegisterPasskeyFinishRequest instance,
) => <String, dynamic>{'credential_response': instance.credentialResponse};

RegisterPasskeyFinishResponse _$RegisterPasskeyFinishResponseFromJson(
  Map<String, dynamic> json,
) => RegisterPasskeyFinishResponse(
  credentialId: json['credential_id'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$RegisterPasskeyFinishResponseToJson(
  RegisterPasskeyFinishResponse instance,
) => <String, dynamic>{
  'credential_id': instance.credentialId,
  'created_at': instance.createdAt.toIso8601String(),
};

AuthenticatePasskeyBeginRequest _$AuthenticatePasskeyBeginRequestFromJson(
  Map<String, dynamic> json,
) => AuthenticatePasskeyBeginRequest();

Map<String, dynamic> _$AuthenticatePasskeyBeginRequestToJson(
  AuthenticatePasskeyBeginRequest instance,
) => <String, dynamic>{};

AuthenticatePasskeyBeginResponse _$AuthenticatePasskeyBeginResponseFromJson(
  Map<String, dynamic> json,
) => AuthenticatePasskeyBeginResponse(
  credentialRequestOptions:
      json['credential_request_options'] as Map<String, dynamic>,
);

Map<String, dynamic> _$AuthenticatePasskeyBeginResponseToJson(
  AuthenticatePasskeyBeginResponse instance,
) => <String, dynamic>{
  'credential_request_options': instance.credentialRequestOptions,
};

AuthenticatePasskeyFinishRequest _$AuthenticatePasskeyFinishRequestFromJson(
  Map<String, dynamic> json,
) => AuthenticatePasskeyFinishRequest(
  assertionResponse: json['assertion_response'] as Map<String, dynamic>,
);

Map<String, dynamic> _$AuthenticatePasskeyFinishRequestToJson(
  AuthenticatePasskeyFinishRequest instance,
) => <String, dynamic>{'assertion_response': instance.assertionResponse};

AuthenticatePasskeyFinishResponse _$AuthenticatePasskeyFinishResponseFromJson(
  Map<String, dynamic> json,
) => AuthenticatePasskeyFinishResponse(
  success: json['success'] as bool,
  message: json['message'] as String?,
);

Map<String, dynamic> _$AuthenticatePasskeyFinishResponseToJson(
  AuthenticatePasskeyFinishResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
};

PasskeyModel _$PasskeyModelFromJson(Map<String, dynamic> json) => PasskeyModel(
  credentialId: json['credential_id'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  lastUsedAt: json['last_used_at'] == null
      ? null
      : DateTime.parse(json['last_used_at'] as String),
  transports: (json['transports'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  backupEligible: json['backup_eligible'] as bool?,
  backupState: json['backup_state'] as bool?,
);

Map<String, dynamic> _$PasskeyModelToJson(PasskeyModel instance) =>
    <String, dynamic>{
      'credential_id': instance.credentialId,
      'created_at': instance.createdAt.toIso8601String(),
      'last_used_at': instance.lastUsedAt?.toIso8601String(),
      'transports': instance.transports,
      'backup_eligible': instance.backupEligible,
      'backup_state': instance.backupState,
    };

GetPasskeysResponse _$GetPasskeysResponseFromJson(Map<String, dynamic> json) =>
    GetPasskeysResponse(
      passkeys: (json['passkeys'] as List<dynamic>)
          .map((e) => PasskeyModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$GetPasskeysResponseToJson(
  GetPasskeysResponse instance,
) => <String, dynamic>{'passkeys': instance.passkeys};
