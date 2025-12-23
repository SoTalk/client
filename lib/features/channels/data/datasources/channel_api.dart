import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/constants/api_constants.dart';
import '../../domain/entities/channel_admin.dart';
import '../models/channel_model.dart';
import '../models/channel_subscriber_model.dart';

@lazySingleton
class ChannelApi {
  final Dio _dio;

  ChannelApi(this._dio);

  Future<ChannelModel> createChannel(Map<String, dynamic> body) async {
    final response = await _dio.post(
      '${ApiConstants.apiBaseUrl}/channels',
      data: body,
    );
    return ChannelModel.fromJson(response.data);
  }

  Future<ChannelModel> getChannelByUsername(String username) async {
    final response = await _dio.get(
      '${ApiConstants.apiBaseUrl}/channels/$username',
    );
    return ChannelModel.fromJson(response.data);
  }

  Future<ChannelModel> getChannelById(String channelId) async {
    final response = await _dio.get(
      '${ApiConstants.apiBaseUrl}/channels/id/$channelId',
    );
    return ChannelModel.fromJson(response.data);
  }

  Future<ChannelModel> updateChannel(
    String channelId,
    Map<String, dynamic> body,
  ) async {
    final response = await _dio.put(
      '${ApiConstants.apiBaseUrl}/channels/$channelId',
      data: body,
    );
    return ChannelModel.fromJson(response.data);
  }

  Future<void> deleteChannel(String channelId) async {
    await _dio.delete(
      '${ApiConstants.apiBaseUrl}/channels/$channelId',
    );
  }

  Future<void> subscribe(String channelId) async {
    await _dio.post(
      '${ApiConstants.apiBaseUrl}/channels/$channelId/subscribe',
    );
  }

  Future<void> unsubscribe(String channelId) async {
    await _dio.post(
      '${ApiConstants.apiBaseUrl}/channels/$channelId/unsubscribe',
    );
  }

  Future<void> toggleNotifications(
    String channelId,
    bool enabled,
  ) async {
    await _dio.put(
      '${ApiConstants.apiBaseUrl}/channels/$channelId/notifications',
      data: {'enabled': enabled},
    );
  }

  Future<List<ChannelSubscriberModel>> getSubscribers(String channelId) async {
    final response = await _dio.get(
      '${ApiConstants.apiBaseUrl}/channels/$channelId/subscribers',
    );
    return (response.data as List)
        .map((json) => ChannelSubscriberModel.fromJson(json))
        .toList();
  }

  Future<void> addAdmin(
    String channelId,
    String userId,
    List<AdminPermission> permissions,
  ) async {
    await _dio.post(
      '${ApiConstants.apiBaseUrl}/channels/$channelId/admins',
      data: {
        'user_id': userId,
        'permissions': permissions.map((p) => p.name).toList(),
      },
    );
  }

  Future<void> removeAdmin(String channelId, String userId) async {
    await _dio.delete(
      '${ApiConstants.apiBaseUrl}/channels/$channelId/admins/$userId',
    );
  }

  Future<List<ChannelModel>> getPublicChannels() async {
    final response = await _dio.get(
      '${ApiConstants.apiBaseUrl}/channels/public',
    );
    final channels = response.data['channels'] as List;
    return channels.map((json) => ChannelModel.fromJson(json)).toList();
  }

  Future<List<ChannelModel>> getSubscribedChannels() async {
    final response = await _dio.get(
      '${ApiConstants.apiBaseUrl}/channels/subscriptions',
    );
    final channels = response.data['channels'] as List;
    return channels.map((json) => ChannelModel.fromJson(json)).toList();
  }

  Future<List<ChannelModel>> searchChannels(String query) async {
    final response = await _dio.get(
      '${ApiConstants.apiBaseUrl}/channels/search',
      queryParameters: {'q': query},
    );
    final channels = response.data['channels'] as List;
    return channels.map((json) => ChannelModel.fromJson(json)).toList();
  }
}
