// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:connectivity_plus/connectivity_plus.dart' as _i895;
import 'package:dio/dio.dart' as _i361;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:hive/hive.dart' as _i979;
import 'package:injectable/injectable.dart' as _i526;
import 'package:local_auth/local_auth.dart' as _i152;
import 'package:passkeys/authenticator.dart' as _i183;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

import 'core/network/dio_client.dart' as _i45;
import 'core/network/network_info.dart' as _i75;
import 'core/presence/presence_bloc.dart' as _i103;
import 'core/security/biometric_auth_service.dart' as _i792;
import 'core/security/passkey_auth_service.dart' as _i267;
import 'core/websocket/websocket_client.dart' as _i1007;
import 'core/websocket/websocket_lifecycle_manager.dart' as _i982;
import 'features/auth/data/datasources/auth_api.dart' as _i821;
import 'features/auth/data/datasources/auth_local_datasource.dart' as _i1043;
import 'features/auth/data/datasources/passkey_api.dart' as _i179;
import 'features/auth/data/repositories/auth_repository_impl.dart' as _i111;
import 'features/auth/data/repositories/passkey_repository_impl.dart' as _i514;
import 'features/auth/domain/repositories/auth_repository.dart' as _i1015;
import 'features/auth/domain/repositories/passkey_repository.dart' as _i59;
import 'features/auth/domain/usecases/delete_account.dart' as _i504;
import 'features/auth/domain/usecases/generate_wallet.dart' as _i543;
import 'features/auth/domain/usecases/get_current_user.dart' as _i191;
import 'features/auth/domain/usecases/logout.dart' as _i80;
import 'features/auth/presentation/bloc/auth_bloc.dart' as _i363;
import 'features/channels/data/datasources/channel_api.dart' as _i569;
import 'features/channels/data/repositories/channel_repository_impl.dart'
    as _i46;
import 'features/channels/domain/repositories/channel_repository.dart' as _i224;
import 'features/channels/domain/usecases/create_channel.dart' as _i387;
import 'features/channels/domain/usecases/get_channel.dart' as _i443;
import 'features/channels/domain/usecases/search_channels.dart' as _i431;
import 'features/channels/domain/usecases/subscribe_channel.dart' as _i1073;
import 'features/channels/domain/usecases/unsubscribe_channel.dart' as _i899;
import 'features/channels/presentation/bloc/channel_bloc.dart' as _i317;
import 'features/groups/data/datasources/group_api.dart' as _i36;
import 'features/groups/data/repositories/group_repository_impl.dart' as _i641;
import 'features/groups/domain/repositories/group_repository.dart' as _i103;
import 'features/groups/domain/usecases/add_member.dart' as _i121;
import 'features/groups/domain/usecases/create_group.dart' as _i715;
import 'features/groups/domain/usecases/get_group_details.dart' as _i94;
import 'features/groups/domain/usecases/leave_group.dart' as _i618;
import 'features/groups/domain/usecases/remove_member.dart' as _i741;
import 'features/groups/domain/usecases/update_group.dart' as _i1063;
import 'features/groups/domain/usecases/update_group_settings.dart' as _i600;
import 'features/groups/presentation/bloc/group_bloc.dart' as _i1059;
import 'features/media/data/datasources/media_api.dart' as _i240;
import 'features/media/data/repositories/media_repository_impl.dart' as _i264;
import 'features/media/domain/repositories/media_repository.dart' as _i924;
import 'features/media/domain/usecases/upload_file.dart' as _i460;
import 'features/media/domain/usecases/upload_image.dart' as _i517;
import 'features/media/domain/usecases/upload_video.dart' as _i885;
import 'features/media/domain/usecases/upload_voice.dart' as _i490;
import 'features/media/presentation/bloc/media_bloc.dart' as _i531;
import 'features/messaging/data/datasources/conversation_local_datasource.dart'
    as _i673;
import 'features/messaging/data/datasources/message_local_datasource.dart'
    as _i822;
import 'features/messaging/data/datasources/messaging_api.dart' as _i761;
import 'features/messaging/data/repositories/conversation_repository_impl.dart'
    as _i383;
import 'features/messaging/data/repositories/message_repository_impl.dart'
    as _i420;
import 'features/messaging/domain/repositories/conversation_repository.dart'
    as _i862;
import 'features/messaging/domain/repositories/message_repository.dart'
    as _i460;
import 'features/messaging/domain/usecases/archive_conversation.dart' as _i1001;
import 'features/messaging/domain/usecases/create_conversation.dart' as _i26;
import 'features/messaging/domain/usecases/delete_conversation.dart' as _i22;
import 'features/messaging/domain/usecases/favorite_conversation.dart' as _i92;
import 'features/messaging/domain/usecases/forward_message.dart' as _i897;
import 'features/messaging/domain/usecases/get_conversations.dart' as _i169;
import 'features/messaging/domain/usecases/get_messages.dart' as _i877;
import 'features/messaging/domain/usecases/get_pinned_messages.dart' as _i762;
import 'features/messaging/domain/usecases/mark_messages_as_read.dart' as _i493;
import 'features/messaging/domain/usecases/pin_message.dart' as _i940;
import 'features/messaging/domain/usecases/react_to_message.dart' as _i492;
import 'features/messaging/domain/usecases/remove_reaction.dart' as _i697;
import 'features/messaging/domain/usecases/send_message.dart' as _i466;
import 'features/messaging/domain/usecases/unarchive_conversation.dart'
    as _i503;
import 'features/messaging/domain/usecases/unfavorite_conversation.dart'
    as _i391;
import 'features/messaging/domain/usecases/unpin_message.dart' as _i930;
import 'features/messaging/presentation/bloc/conversation_bloc.dart' as _i1043;
import 'features/messaging/presentation/bloc/messaging_bloc.dart' as _i328;
import 'features/notifications/data/datasources/notification_api.dart' as _i533;
import 'features/notifications/data/repositories/notification_repository_impl.dart'
    as _i940;
import 'features/notifications/domain/repositories/notification_repository.dart'
    as _i620;
import 'features/notifications/domain/usecases/get_notification_settings.dart'
    as _i1000;
import 'features/notifications/domain/usecases/update_notification_settings.dart'
    as _i141;
import 'features/notifications/presentation/bloc/notification_bloc.dart' as _i9;
import 'features/payments/data/datasources/payment_api.dart' as _i464;
import 'features/payments/data/repositories/payment_repository_impl.dart'
    as _i72;
import 'features/payments/domain/repositories/payment_repository.dart' as _i945;
import 'features/payments/domain/usecases/accept_payment.dart' as _i523;
import 'features/payments/domain/usecases/create_payment_request.dart' as _i456;
import 'features/payments/domain/usecases/get_payment_history.dart' as _i406;
import 'features/payments/domain/usecases/send_payment.dart' as _i656;
import 'features/payments/presentation/bloc/payment_bloc.dart' as _i766;
import 'features/privacy/data/datasources/privacy_api.dart' as _i304;
import 'features/privacy/data/repositories/privacy_repository_impl.dart'
    as _i579;
import 'features/privacy/domain/repositories/privacy_repository.dart' as _i130;
import 'features/privacy/domain/usecases/block_user.dart' as _i45;
import 'features/privacy/domain/usecases/get_blocked_users.dart' as _i206;
import 'features/privacy/domain/usecases/get_privacy_settings.dart' as _i114;
import 'features/privacy/domain/usecases/unblock_user.dart' as _i399;
import 'features/privacy/domain/usecases/update_privacy_settings.dart' as _i188;
import 'features/privacy/presentation/bloc/privacy_bloc.dart' as _i779;
import 'features/referral/data/datasources/referral_api.dart' as _i483;
import 'features/referral/data/repositories/referral_repository_impl.dart'
    as _i1065;
import 'features/referral/domain/repositories/referral_repository.dart'
    as _i285;
import 'features/referral/domain/usecases/get_my_referral_code.dart' as _i2;
import 'features/referral/domain/usecases/get_my_referral_history.dart'
    as _i439;
import 'features/referral/domain/usecases/get_my_referral_stats.dart' as _i284;
import 'features/referral/domain/usecases/validate_referral_code.dart' as _i675;
import 'features/referral/presentation/bloc/referral_bloc.dart' as _i707;
import 'features/user/data/datasources/user_api.dart' as _i747;
import 'features/user/data/repositories/user_repository_impl.dart' as _i39;
import 'features/user/domain/repositories/user_repository.dart' as _i180;
import 'features/user/domain/usecases/check_wallet_exists.dart' as _i794;
import 'features/user/domain/usecases/get_preferences.dart' as _i267;
import 'features/user/domain/usecases/get_profile.dart' as _i986;
import 'features/user/domain/usecases/get_user_by_id.dart' as _i184;
import 'features/user/domain/usecases/send_invitation.dart' as _i883;
import 'features/user/domain/usecases/update_preferences.dart' as _i895;
import 'features/user/domain/usecases/update_profile.dart' as _i999;
import 'features/user/presentation/bloc/user_bloc.dart' as _i565;
import 'features/wallet/data/datasources/wallet_api.dart' as _i113;
import 'features/wallet/data/repositories/wallet_repository_impl.dart' as _i104;
import 'features/wallet/domain/repositories/wallet_repository.dart' as _i193;
import 'features/wallet/domain/usecases/confirm_payment.dart' as _i900;
import 'features/wallet/domain/usecases/get_transactions.dart' as _i478;
import 'features/wallet/domain/usecases/get_wallets.dart' as _i803;
import 'features/wallet/domain/usecases/refresh_wallet.dart' as _i1064;
import 'features/wallet/domain/usecases/send_payment.dart' as _i822;
import 'features/wallet/presentation/bloc/wallet_bloc.dart' as _i63;
import 'injection.dart' as _i464;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => registerModule.prefs,
      preResolve: true,
    );
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => registerModule.secureStorage,
    );
    gh.lazySingleton<_i895.Connectivity>(() => registerModule.connectivity);
    gh.lazySingleton<_i75.NetworkInfo>(() => registerModule.networkInfo);
    gh.lazySingleton<_i45.DioClient>(() => registerModule.dioClient);
    gh.lazySingleton<_i361.Dio>(() => registerModule.dio);
    gh.lazySingleton<_i1007.WebSocketClient>(
      () => registerModule.webSocketClient,
    );
    gh.lazySingleton<_i152.LocalAuthentication>(() => registerModule.localAuth);
    gh.lazySingleton<_i183.PasskeyAuthenticator>(
      () => registerModule.passkeyAuthenticator,
    );
    gh.factory<_i103.PresenceBloc>(
      () => _i103.PresenceBloc(webSocketClient: gh<_i1007.WebSocketClient>()),
    );
    gh.factory<_i982.WebSocketLifecycleManager>(
      () => _i982.WebSocketLifecycleManager(
        webSocketClient: gh<_i1007.WebSocketClient>(),
      ),
    );
    gh.lazySingleton<_i792.BiometricAuthService>(
      () => _i792.BiometricAuthService(
        localAuth: gh<_i152.LocalAuthentication>(),
        secureStorage: gh<_i558.FlutterSecureStorage>(),
      ),
    );
    gh.lazySingleton<_i979.Box<dynamic>>(
      () => registerModule.userBox,
      instanceName: 'user_box',
    );
    gh.lazySingleton<_i979.Box<dynamic>>(
      () => registerModule.conversationBox,
      instanceName: 'conversation_box',
    );
    gh.lazySingleton<_i979.Box<dynamic>>(
      () => registerModule.mediaBox,
      instanceName: 'media_box',
    );
    gh.lazySingleton<_i821.AuthApi>(() => _i821.AuthApi(gh<_i361.Dio>()));
    gh.lazySingleton<_i179.PasskeyApi>(() => _i179.PasskeyApi(gh<_i361.Dio>()));
    gh.lazySingleton<_i569.ChannelApi>(() => _i569.ChannelApi(gh<_i361.Dio>()));
    gh.lazySingleton<_i36.GroupApi>(() => _i36.GroupApi(gh<_i361.Dio>()));
    gh.lazySingleton<_i240.MediaApi>(() => _i240.MediaApi(gh<_i361.Dio>()));
    gh.lazySingleton<_i761.MessagingApi>(
      () => _i761.MessagingApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i533.NotificationApi>(
      () => _i533.NotificationApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i464.PaymentApi>(() => _i464.PaymentApi(gh<_i361.Dio>()));
    gh.lazySingleton<_i304.PrivacyApi>(() => _i304.PrivacyApi(gh<_i361.Dio>()));
    gh.lazySingleton<_i483.ReferralApi>(
      () => _i483.ReferralApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i747.UserApi>(() => _i747.UserApi(gh<_i361.Dio>()));
    gh.lazySingleton<_i113.WalletApi>(() => _i113.WalletApi(gh<_i361.Dio>()));
    gh.lazySingleton<_i224.ChannelRepository>(
      () => _i46.ChannelRepositoryImpl(gh<_i569.ChannelApi>()),
    );
    gh.lazySingleton<_i979.Box<dynamic>>(
      () => registerModule.messageBox,
      instanceName: 'message_box',
    );
    gh.lazySingleton<_i267.PasskeyAuthService>(
      () => _i267.PasskeyAuthService(
        authenticator: gh<_i183.PasskeyAuthenticator>(),
        secureStorage: gh<_i558.FlutterSecureStorage>(),
      ),
    );
    gh.lazySingleton<_i1043.AuthLocalDataSource>(
      () => _i1043.AuthLocalDataSource(
        secureStorage: gh<_i558.FlutterSecureStorage>(),
        userBox: gh<_i979.Box<dynamic>>(instanceName: 'user_box'),
      ),
    );
    gh.lazySingleton<_i945.PaymentRepository>(
      () => _i72.PaymentRepositoryImpl(gh<_i464.PaymentApi>()),
    );
    gh.lazySingleton<_i193.WalletRepository>(
      () => _i104.WalletRepositoryImpl(api: gh<_i113.WalletApi>()),
    );
    gh.lazySingleton<_i924.MediaRepository>(
      () => _i264.MediaRepositoryImpl(gh<_i240.MediaApi>()),
    );
    gh.lazySingleton<_i673.ConversationLocalDataSource>(
      () => _i673.ConversationLocalDataSource(
        gh<_i979.Box<dynamic>>(instanceName: 'conversation_box'),
      ),
    );
    gh.lazySingleton<_i822.MessageLocalDataSource>(
      () => _i822.MessageLocalDataSource(
        gh<_i979.Box<dynamic>>(instanceName: 'message_box'),
      ),
    );
    gh.lazySingleton<_i130.PrivacyRepository>(
      () => _i579.PrivacyRepositoryImpl(gh<_i304.PrivacyApi>()),
    );
    gh.lazySingleton<_i45.BlockUser>(
      () => _i45.BlockUser(gh<_i130.PrivacyRepository>()),
    );
    gh.lazySingleton<_i206.GetBlockedUsers>(
      () => _i206.GetBlockedUsers(gh<_i130.PrivacyRepository>()),
    );
    gh.lazySingleton<_i114.GetPrivacySettings>(
      () => _i114.GetPrivacySettings(gh<_i130.PrivacyRepository>()),
    );
    gh.lazySingleton<_i399.UnblockUser>(
      () => _i399.UnblockUser(gh<_i130.PrivacyRepository>()),
    );
    gh.lazySingleton<_i188.UpdatePrivacySettings>(
      () => _i188.UpdatePrivacySettings(gh<_i130.PrivacyRepository>()),
    );
    gh.lazySingleton<_i387.CreateChannel>(
      () => _i387.CreateChannel(gh<_i224.ChannelRepository>()),
    );
    gh.lazySingleton<_i443.GetChannel>(
      () => _i443.GetChannel(gh<_i224.ChannelRepository>()),
    );
    gh.lazySingleton<_i431.SearchChannels>(
      () => _i431.SearchChannels(gh<_i224.ChannelRepository>()),
    );
    gh.lazySingleton<_i1073.SubscribeChannel>(
      () => _i1073.SubscribeChannel(gh<_i224.ChannelRepository>()),
    );
    gh.lazySingleton<_i899.UnsubscribeChannel>(
      () => _i899.UnsubscribeChannel(gh<_i224.ChannelRepository>()),
    );
    gh.factory<_i900.ConfirmPayment>(
      () => _i900.ConfirmPayment(gh<_i193.WalletRepository>()),
    );
    gh.factory<_i822.SendPayment>(
      () => _i822.SendPayment(gh<_i193.WalletRepository>()),
    );
    gh.lazySingleton<_i478.GetTransactions>(
      () => _i478.GetTransactions(gh<_i193.WalletRepository>()),
    );
    gh.lazySingleton<_i803.GetWallets>(
      () => _i803.GetWallets(gh<_i193.WalletRepository>()),
    );
    gh.lazySingleton<_i1064.RefreshWallet>(
      () => _i1064.RefreshWallet(gh<_i193.WalletRepository>()),
    );
    gh.lazySingleton<_i180.UserRepository>(
      () => _i39.UserRepositoryImpl(api: gh<_i747.UserApi>()),
    );
    gh.lazySingleton<_i103.GroupRepository>(
      () => _i641.GroupRepositoryImpl(gh<_i36.GroupApi>()),
    );
    gh.lazySingleton<_i460.UploadFile>(
      () => _i460.UploadFile(gh<_i924.MediaRepository>()),
    );
    gh.lazySingleton<_i517.UploadImage>(
      () => _i517.UploadImage(gh<_i924.MediaRepository>()),
    );
    gh.lazySingleton<_i885.UploadVideo>(
      () => _i885.UploadVideo(gh<_i924.MediaRepository>()),
    );
    gh.lazySingleton<_i490.UploadVoice>(
      () => _i490.UploadVoice(gh<_i924.MediaRepository>()),
    );
    gh.lazySingleton<_i620.NotificationRepository>(
      () => _i940.NotificationRepositoryImpl(api: gh<_i533.NotificationApi>()),
    );
    gh.lazySingleton<_i523.AcceptPayment>(
      () => _i523.AcceptPayment(gh<_i945.PaymentRepository>()),
    );
    gh.lazySingleton<_i456.CreatePaymentRequest>(
      () => _i456.CreatePaymentRequest(gh<_i945.PaymentRepository>()),
    );
    gh.lazySingleton<_i406.GetPaymentHistory>(
      () => _i406.GetPaymentHistory(gh<_i945.PaymentRepository>()),
    );
    gh.lazySingleton<_i656.SendPayment>(
      () => _i656.SendPayment(gh<_i945.PaymentRepository>()),
    );
    gh.factory<_i531.MediaBloc>(
      () => _i531.MediaBloc(
        uploadImage: gh<_i517.UploadImage>(),
        uploadVideo: gh<_i885.UploadVideo>(),
        uploadFile: gh<_i460.UploadFile>(),
        uploadVoice: gh<_i490.UploadVoice>(),
      ),
    );
    gh.factory<_i317.ChannelBloc>(
      () => _i317.ChannelBloc(
        createChannel: gh<_i387.CreateChannel>(),
        getChannel: gh<_i443.GetChannel>(),
        subscribeChannel: gh<_i1073.SubscribeChannel>(),
        unsubscribeChannel: gh<_i899.UnsubscribeChannel>(),
        searchChannels: gh<_i431.SearchChannels>(),
        repository: gh<_i224.ChannelRepository>(),
      ),
    );
    gh.lazySingleton<_i285.ReferralRepository>(
      () => _i1065.ReferralRepositoryImpl(gh<_i483.ReferralApi>()),
    );
    gh.lazySingleton<_i59.PasskeyRepository>(
      () => _i514.PasskeyRepositoryImpl(api: gh<_i179.PasskeyApi>()),
    );
    gh.factory<_i779.PrivacyBloc>(
      () => _i779.PrivacyBloc(
        getPrivacySettings: gh<_i114.GetPrivacySettings>(),
        updatePrivacySettings: gh<_i188.UpdatePrivacySettings>(),
        blockUser: gh<_i45.BlockUser>(),
        unblockUser: gh<_i399.UnblockUser>(),
        getBlockedUsers: gh<_i206.GetBlockedUsers>(),
      ),
    );
    gh.lazySingleton<_i460.MessageRepository>(
      () => _i420.MessageRepositoryImpl(
        api: gh<_i761.MessagingApi>(),
        localDataSource: gh<_i822.MessageLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i862.ConversationRepository>(
      () => _i383.ConversationRepositoryImpl(
        api: gh<_i761.MessagingApi>(),
        localDataSource: gh<_i673.ConversationLocalDataSource>(),
        messageLocalDataSource: gh<_i822.MessageLocalDataSource>(),
      ),
    );
    gh.factory<_i1001.ArchiveConversation>(
      () => _i1001.ArchiveConversation(gh<_i862.ConversationRepository>()),
    );
    gh.factory<_i26.CreateConversation>(
      () => _i26.CreateConversation(gh<_i862.ConversationRepository>()),
    );
    gh.factory<_i22.DeleteConversation>(
      () => _i22.DeleteConversation(gh<_i862.ConversationRepository>()),
    );
    gh.factory<_i92.FavoriteConversation>(
      () => _i92.FavoriteConversation(gh<_i862.ConversationRepository>()),
    );
    gh.factory<_i169.GetConversations>(
      () => _i169.GetConversations(gh<_i862.ConversationRepository>()),
    );
    gh.factory<_i762.GetPinnedMessages>(
      () => _i762.GetPinnedMessages(gh<_i862.ConversationRepository>()),
    );
    gh.factory<_i503.UnarchiveConversation>(
      () => _i503.UnarchiveConversation(gh<_i862.ConversationRepository>()),
    );
    gh.factory<_i391.UnfavoriteConversation>(
      () => _i391.UnfavoriteConversation(gh<_i862.ConversationRepository>()),
    );
    gh.factory<_i794.CheckWalletExists>(
      () => _i794.CheckWalletExists(gh<_i180.UserRepository>()),
    );
    gh.factory<_i267.GetPreferences>(
      () => _i267.GetPreferences(gh<_i180.UserRepository>()),
    );
    gh.factory<_i986.GetProfile>(
      () => _i986.GetProfile(gh<_i180.UserRepository>()),
    );
    gh.factory<_i184.GetUserById>(
      () => _i184.GetUserById(gh<_i180.UserRepository>()),
    );
    gh.factory<_i883.SendInvitation>(
      () => _i883.SendInvitation(gh<_i180.UserRepository>()),
    );
    gh.factory<_i895.UpdatePreferences>(
      () => _i895.UpdatePreferences(gh<_i180.UserRepository>()),
    );
    gh.factory<_i999.UpdateProfile>(
      () => _i999.UpdateProfile(gh<_i180.UserRepository>()),
    );
    gh.lazySingleton<_i121.AddMember>(
      () => _i121.AddMember(gh<_i103.GroupRepository>()),
    );
    gh.lazySingleton<_i715.CreateGroup>(
      () => _i715.CreateGroup(gh<_i103.GroupRepository>()),
    );
    gh.lazySingleton<_i94.GetGroupDetails>(
      () => _i94.GetGroupDetails(gh<_i103.GroupRepository>()),
    );
    gh.lazySingleton<_i618.LeaveGroup>(
      () => _i618.LeaveGroup(gh<_i103.GroupRepository>()),
    );
    gh.lazySingleton<_i741.RemoveMember>(
      () => _i741.RemoveMember(gh<_i103.GroupRepository>()),
    );
    gh.lazySingleton<_i1063.UpdateGroup>(
      () => _i1063.UpdateGroup(gh<_i103.GroupRepository>()),
    );
    gh.lazySingleton<_i600.UpdateGroupSettings>(
      () => _i600.UpdateGroupSettings(gh<_i103.GroupRepository>()),
    );
    gh.factory<_i1000.GetNotificationSettings>(
      () => _i1000.GetNotificationSettings(gh<_i620.NotificationRepository>()),
    );
    gh.factory<_i141.UpdateNotificationSettings>(
      () =>
          _i141.UpdateNotificationSettings(gh<_i620.NotificationRepository>()),
    );
    gh.factory<_i2.GetMyReferralCode>(
      () => _i2.GetMyReferralCode(gh<_i285.ReferralRepository>()),
    );
    gh.factory<_i439.GetMyReferralHistory>(
      () => _i439.GetMyReferralHistory(gh<_i285.ReferralRepository>()),
    );
    gh.factory<_i284.GetMyReferralStats>(
      () => _i284.GetMyReferralStats(gh<_i285.ReferralRepository>()),
    );
    gh.factory<_i675.ValidateReferralCode>(
      () => _i675.ValidateReferralCode(gh<_i285.ReferralRepository>()),
    );
    gh.lazySingleton<_i1015.AuthRepository>(
      () => _i111.AuthRepositoryImpl(
        api: gh<_i821.AuthApi>(),
        localDataSource: gh<_i1043.AuthLocalDataSource>(),
      ),
    );
    gh.factory<_i63.WalletBloc>(
      () => _i63.WalletBloc(
        getWallets: gh<_i803.GetWallets>(),
        getTransactions: gh<_i478.GetTransactions>(),
        refreshWallet: gh<_i1064.RefreshWallet>(),
      ),
    );
    gh.factory<_i9.NotificationBloc>(
      () => _i9.NotificationBloc(
        getNotificationSettings: gh<_i1000.GetNotificationSettings>(),
        updateNotificationSettings: gh<_i141.UpdateNotificationSettings>(),
      ),
    );
    gh.factory<_i707.ReferralBloc>(
      () => _i707.ReferralBloc(
        gh<_i2.GetMyReferralCode>(),
        gh<_i284.GetMyReferralStats>(),
        gh<_i439.GetMyReferralHistory>(),
        gh<_i675.ValidateReferralCode>(),
      ),
    );
    gh.factory<_i766.PaymentBloc>(
      () => _i766.PaymentBloc(
        createPaymentRequest: gh<_i456.CreatePaymentRequest>(),
        sendPayment: gh<_i656.SendPayment>(),
        acceptPayment: gh<_i523.AcceptPayment>(),
        getPaymentHistory: gh<_i406.GetPaymentHistory>(),
        webSocketClient: gh<_i1007.WebSocketClient>(),
      ),
    );
    gh.factory<_i504.DeleteAccount>(
      () => _i504.DeleteAccount(gh<_i1015.AuthRepository>()),
    );
    gh.factory<_i191.GetCurrentUser>(
      () => _i191.GetCurrentUser(gh<_i1015.AuthRepository>()),
    );
    gh.factory<_i80.Logout>(() => _i80.Logout(gh<_i1015.AuthRepository>()));
    gh.lazySingleton<_i543.GenerateWallet>(
      () => _i543.GenerateWallet(gh<_i1015.AuthRepository>()),
    );
    gh.factory<_i897.ForwardMessage>(
      () => _i897.ForwardMessage(gh<_i460.MessageRepository>()),
    );
    gh.factory<_i877.GetMessages>(
      () => _i877.GetMessages(gh<_i460.MessageRepository>()),
    );
    gh.factory<_i493.MarkMessagesAsRead>(
      () => _i493.MarkMessagesAsRead(gh<_i460.MessageRepository>()),
    );
    gh.factory<_i940.PinMessage>(
      () => _i940.PinMessage(gh<_i460.MessageRepository>()),
    );
    gh.factory<_i492.ReactToMessage>(
      () => _i492.ReactToMessage(gh<_i460.MessageRepository>()),
    );
    gh.factory<_i697.RemoveReaction>(
      () => _i697.RemoveReaction(gh<_i460.MessageRepository>()),
    );
    gh.factory<_i466.SendMessage>(
      () => _i466.SendMessage(gh<_i460.MessageRepository>()),
    );
    gh.factory<_i930.UnpinMessage>(
      () => _i930.UnpinMessage(gh<_i460.MessageRepository>()),
    );
    gh.factory<_i565.UserBloc>(
      () => _i565.UserBloc(
        getProfile: gh<_i986.GetProfile>(),
        updateProfile: gh<_i999.UpdateProfile>(),
        getPreferences: gh<_i267.GetPreferences>(),
        updatePreferences: gh<_i895.UpdatePreferences>(),
      ),
    );
    gh.factory<_i1043.ConversationBloc>(
      () => _i1043.ConversationBloc(
        getConversations: gh<_i169.GetConversations>(),
        createConversation: gh<_i26.CreateConversation>(),
        archiveConversation: gh<_i1001.ArchiveConversation>(),
        unarchiveConversation: gh<_i503.UnarchiveConversation>(),
        deleteConversation: gh<_i22.DeleteConversation>(),
        favoriteConversation: gh<_i92.FavoriteConversation>(),
        unfavoriteConversation: gh<_i391.UnfavoriteConversation>(),
        webSocketClient: gh<_i1007.WebSocketClient>(),
      ),
    );
    gh.factory<_i363.AuthBloc>(
      () => _i363.AuthBloc(
        generateWallet: gh<_i543.GenerateWallet>(),
        getCurrentUser: gh<_i191.GetCurrentUser>(),
        logout: gh<_i80.Logout>(),
        deleteAccount: gh<_i504.DeleteAccount>(),
        authLocalDataSource: gh<_i1043.AuthLocalDataSource>(),
        webSocketClient: gh<_i1007.WebSocketClient>(),
      ),
    );
    gh.factory<_i1059.GroupBloc>(
      () => _i1059.GroupBloc(
        createGroup: gh<_i715.CreateGroup>(),
        getGroupDetails: gh<_i94.GetGroupDetails>(),
        updateGroup: gh<_i1063.UpdateGroup>(),
        addMember: gh<_i121.AddMember>(),
        removeMember: gh<_i741.RemoveMember>(),
        leaveGroup: gh<_i618.LeaveGroup>(),
        repository: gh<_i103.GroupRepository>(),
        webSocketClient: gh<_i1007.WebSocketClient>(),
      ),
    );
    gh.factory<_i328.MessagingBloc>(
      () => _i328.MessagingBloc(
        messageRepository: gh<_i460.MessageRepository>(),
        getMessages: gh<_i877.GetMessages>(),
        markMessagesAsRead: gh<_i493.MarkMessagesAsRead>(),
        messageLocalDataSource: gh<_i822.MessageLocalDataSource>(),
        messagingApi: gh<_i761.MessagingApi>(),
        webSocketClient: gh<_i1007.WebSocketClient>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i464.RegisterModule {}
