import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/api_constants.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';
import '../models/send_message_request.dart';

/// Messaging API endpoints
@lazySingleton
class MessagingApi {
  final Dio _dio;

  MessagingApi(this._dio);

  /// Send a message
  /// POST /api/v1/messages
  Future<MessageModel> sendMessage(SendMessageRequest request) async {
    final response = await _dio.post(
      ApiConstants.messages,
      data: request.toJson(),
    );
    // Backend may return {"message": {...}} or just {...}
    final messageData = response.data is Map<String, dynamic>
        ? (response.data['message'] ?? response.data)
        : response.data;
    return MessageModel.fromJson(messageData as Map<String, dynamic>);
  }

  /// Get messages for a conversation
  /// GET /api/v1/messages?conversation_id={id}&limit={limit}&before_id={beforeId}
  Future<List<MessageModel>> getMessages({
    required String conversationId,
    int limit = 50,
    String? beforeId,
  }) async {
    final response = await _dio.get(
      ApiConstants.messages,
      queryParameters: {
        'conversation_id': conversationId,
        'limit': limit,
        if (beforeId != null) 'before_id': beforeId,
      },
    );
    final data = response.data;
    // Backend may return {"messages": [...]} or just [...]
    final messagesList = data is Map<String, dynamic>
        ? (data['messages'] as List?) ?? []
        : (data as List? ?? []);
    return messagesList
        .map((json) => MessageModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Mark messages as read
  /// POST /api/v1/messages/read
  Future<void> markAsRead(Map<String, dynamic> body) async {
    await _dio.post(ApiConstants.messagesRead, data: body);
  }

  /// Delete a message
  /// DELETE /api/v1/messages/{id}
  Future<void> deleteMessage(String id) async {
    await _dio.delete('${ApiConstants.messages}/$id');
  }

  /// Edit a message
  /// PUT /api/v1/messages/{id}
  Future<MessageModel> editMessage(String id, String content) async {
    final response = await _dio.put(
      '${ApiConstants.messages}/$id',
      data: {'content': content},
    );
    final messageData = response.data is Map<String, dynamic> &&
            response.data.containsKey('message')
        ? response.data['message']
        : response.data;
    return MessageModel.fromJson(messageData);
  }

  /// Get a single message
  /// GET /api/v1/messages/{id}
  Future<MessageModel> getMessage(String id) async {
    final response = await _dio.get('${ApiConstants.messages}/$id');
    // Backend may return {"message": {...}} or just {...}
    final messageData = response.data is Map<String, dynamic>
        ? (response.data['message'] ?? response.data)
        : response.data;
    return MessageModel.fromJson(messageData as Map<String, dynamic>);
  }

  /// Search messages
  /// POST /api/v1/messages/search
  Future<List<MessageModel>> searchMessages(Map<String, dynamic> body) async {
    final response = await _dio.post(ApiConstants.messagesSearch, data: body);
    final data = response.data;
    // Backend may return {"messages": [...]} or just [...]
    final messagesList = data is Map<String, dynamic>
        ? (data['messages'] as List?) ?? []
        : (data as List? ?? []);
    return messagesList
        .map((json) => MessageModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Get all conversations
  /// GET /api/v1/conversations
  Future<List<ConversationModel>> getConversations() async {
    final response = await _dio.get(ApiConstants.conversations);
    final data = response.data;
    // Backend returns {"conversations": [...]}
    final conversationsList = data is Map<String, dynamic>
        ? (data['conversations'] as List?) ?? []
        : (data as List? ?? []);
    return conversationsList
        .map((json) => ConversationModel.fromJson(json))
        .toList();
  }

  /// Get a conversation
  /// GET /api/v1/conversations/{id}
  Future<ConversationModel> getConversation(String id) async {
    final response = await _dio.get('${ApiConstants.conversations}/$id');
    return ConversationModel.fromJson(response.data);
  }

  /// Create a conversation
  /// POST /api/v1/conversations
  Future<ConversationModel> createConversation(
      Map<String, dynamic> body) async {
    final response = await _dio.post(ApiConstants.conversations, data: body);
    // Backend returns {"conversation": {...}}
    final conversationData = response.data is Map<String, dynamic>
        ? (response.data['conversation'] ?? response.data)
        : response.data;
    return ConversationModel.fromJson(conversationData);
  }

  /// Delete a conversation
  /// DELETE /api/v1/conversations/{id}
  Future<void> deleteConversation(String id) async {
    await _dio.delete('${ApiConstants.conversations}/$id');
  }

  /// Archive a conversation
  /// PUT /api/v1/conversations/{id}/archive
  Future<void> archiveConversation(String id) async {
    await _dio.put('${ApiConstants.conversations}/$id/archive');
  }

  /// Unarchive a conversation
  /// PUT /api/v1/conversations/{id}/unarchive
  Future<void> unarchiveConversation(String id) async {
    await _dio.put('${ApiConstants.conversations}/$id/unarchive');
  }

  /// Mark conversation as favorite
  /// PUT /api/v1/conversations/{id}/favorite
  Future<void> favoriteConversation(String id) async {
    await _dio.put('${ApiConstants.conversations}/$id/favorite');
  }

  /// Remove conversation from favorites
  /// PUT /api/v1/conversations/{id}/unfavorite
  Future<void> unfavoriteConversation(String id) async {
    await _dio.put('${ApiConstants.conversations}/$id/unfavorite');
  }

  // Day 13: Advanced messaging features

  /// Add reaction to a message
  /// POST /api/v1/messages/{id}/react
  Future<void> addReaction(String messageId, String emoji) async {
    await _dio.post(
      '${ApiConstants.messages}/$messageId/react',
      data: {'emoji': emoji},
    );
  }

  /// Remove reaction from a message
  /// DELETE /api/v1/messages/{id}/react?emoji={emoji}
  Future<void> removeReaction(String messageId, String emoji) async {
    await _dio.delete(
      '${ApiConstants.messages}/$messageId/react',
      queryParameters: {'emoji': emoji},
    );
  }

  /// Get message reactions
  /// GET /api/v1/messages/{id}/reactions
  Future<Map<String, dynamic>> getMessageReactions(String messageId) async {
    final response =
        await _dio.get('${ApiConstants.messages}/$messageId/reactions');
    return response.data as Map<String, dynamic>;
  }

  /// Pin a message
  /// POST /api/v1/messages/{id}/pin
  Future<void> pinMessage(String messageId, String conversationId) async {
    await _dio.post(
      '${ApiConstants.messages}/$messageId/pin',
      data: {'conversation_id': conversationId},
    );
  }

  /// Unpin a message
  /// DELETE /api/v1/messages/{id}/pin
  Future<void> unpinMessage(String messageId, String conversationId) async {
    await _dio.delete(
      '${ApiConstants.messages}/$messageId/pin?conversation_id=$conversationId',
    );
  }

  /// Get pinned messages
  /// GET /api/v1/conversations/{id}/pinned
  Future<List<MessageModel>> getPinnedMessages(String conversationId) async {
    final response =
        await _dio.get('${ApiConstants.conversations}/$conversationId/pinned');
    final data = response.data;
    final messagesList = data is Map<String, dynamic>
        ? (data['messages'] as List?) ?? []
        : (data as List? ?? []);
    return messagesList
        .map((json) => MessageModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Forward a message
  /// POST /api/v1/messages/{id}/forward
  Future<MessageModel> forwardMessage(
    String messageId,
    List<String> conversationIds,
  ) async {
    final response = await _dio.post(
      '${ApiConstants.messages}/$messageId/forward',
      data: {'conversation_ids': conversationIds},
    );
    final messageData = response.data is Map<String, dynamic>
        ? (response.data['message'] ?? response.data)
        : response.data;
    return MessageModel.fromJson(messageData as Map<String, dynamic>);
  }
}
