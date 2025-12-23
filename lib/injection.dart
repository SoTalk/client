import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';
import 'package:local_auth/local_auth.dart';
import 'package:passkeys/authenticator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/storage_keys.dart';
import 'core/network/dio_client.dart';
import 'core/network/network_info.dart';
import 'core/websocket/websocket_client.dart';
import 'injection.config.dart';

final getIt = GetIt.instance;

@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
)
Future<void> configureDependencies() async => getIt.init();

/// Register external dependencies that need async initialization
@module
abstract class RegisterModule {
  @preResolve
  Future<SharedPreferences> get prefs => SharedPreferences.getInstance();

  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  @lazySingleton
  Connectivity get connectivity => Connectivity();

  @lazySingleton
  NetworkInfo get networkInfo => NetworkInfoImpl(getIt<Connectivity>());

  @lazySingleton
  DioClient get dioClient =>
      DioClient(secureStorage: getIt<FlutterSecureStorage>());

  @lazySingleton
  Dio get dio => getIt<DioClient>().dio;

  @lazySingleton
  @Named(StorageKeys.userBox)
  Box<dynamic> get userBox => Hive.box(StorageKeys.userBox);

  @lazySingleton
  @Named(StorageKeys.conversationBox)
  Box<dynamic> get conversationBox => Hive.box(StorageKeys.conversationBox);

  @lazySingleton
  @Named(StorageKeys.messageBox)
  Box<dynamic> get messageBox => Hive.box(StorageKeys.messageBox);

  @lazySingleton
  @Named(StorageKeys.mediaBox)
  Box<dynamic> get mediaBox => Hive.box(StorageKeys.mediaBox);

  @lazySingleton
  WebSocketClient get webSocketClient => WebSocketClient(
        secureStorage: getIt<FlutterSecureStorage>(),
        dio: getIt<Dio>(),
      );

  @lazySingleton
  LocalAuthentication get localAuth => LocalAuthentication();

  @lazySingleton
  PasskeyAuthenticator get passkeyAuthenticator => PasskeyAuthenticator();
}
