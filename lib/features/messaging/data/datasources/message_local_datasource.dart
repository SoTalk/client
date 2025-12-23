import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/storage_keys.dart';
import '../models/message_model.dart';

/// Local data source for messages
/// Handles Hive caching for offline support
@lazySingleton
class MessageLocalDataSource {
  final Box messageBox;

  MessageLocalDataSource(
    @Named(StorageKeys.messageBox) this.messageBox,
  );

  /// Cache messages for a conversation with timestamp
  Future<void> cacheMessages(
    String conversationId,
    List<MessageModel> messages,
  ) async {
    final key = 'messages_$conversationId';
    final messagesJson = messages.map((m) => m.toJson()).toList();

    // Store messages
    await messageBox.put(key, messagesJson);

    // Store timestamp for cache invalidation
    await messageBox.put(
      '${key}_timestamp',
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Get cached messages for a conversation
  List<MessageModel>? getCachedMessages(String conversationId) {
    final key = 'messages_$conversationId';
    final cached = messageBox.get(key);
    if (cached == null) return null;

    final List<dynamic> messagesList = cached as List<dynamic>;
    return messagesList
        .map((json) => MessageModel.fromJson(Map<String, dynamic>.from(json as Map)))
        .toList();
  }

  /// Update a message in the cached conversation list
  Future<void> updateMessageInCache(
    String conversationId,
    MessageModel message,
  ) async {
    final key = 'messages_$conversationId';
    final cached = messageBox.get(key);

    if (cached == null) {
      // No cache exists, create new with single message
      await cacheMessages(conversationId, [message]);
      return;
    }

    // Get existing messages
    final List<dynamic> messagesList = cached as List<dynamic>;
    final messages = messagesList
        .map((json) => MessageModel.fromJson(Map<String, dynamic>.from(json as Map)))
        .toList();

    // Find and update, or add to beginning if new
    final existingIndex = messages.indexWhere((m) => m.id == message.id);
    if (existingIndex != -1) {
      messages[existingIndex] = message;
    } else {
      messages.insert(0, message); // Add new message at the beginning
    }

    // Re-cache the updated list
    await cacheMessages(conversationId, messages);
  }

  /// Cache a single message (legacy method, prefer updateMessageInCache)
  Future<void> cacheMessage(MessageModel message) async {
    await messageBox.put('message_${message.id}', message.toJson());
  }

  /// Get a single cached message
  MessageModel? getCachedMessage(String messageId) {
    final cached = messageBox.get('message_$messageId');
    if (cached == null) return null;

    return MessageModel.fromJson(Map<String, dynamic>.from(cached as Map));
  }

  /// Delete a message from the cached conversation list
  Future<void> deleteMessageFromCache(
    String conversationId,
    String messageId,
  ) async {
    final key = 'messages_$conversationId';
    final cached = messageBox.get(key);

    if (cached == null) return;

    // Get existing messages
    final List<dynamic> messagesList = cached as List<dynamic>;
    final messages = messagesList
        .map((json) => MessageModel.fromJson(Map<String, dynamic>.from(json as Map)))
        .toList();

    // Remove the message
    messages.removeWhere((m) => m.id == messageId);

    // Re-cache the updated list
    await cacheMessages(conversationId, messages);
  }

  /// Delete cached message (legacy method, prefer deleteMessageFromCache)
  Future<void> deleteCachedMessage(String messageId) async {
    await messageBox.delete('message_$messageId');
  }

  /// Clear all cached messages for a conversation
  Future<void> clearConversationCache(String conversationId) async {
    await messageBox.delete('messages_$conversationId');
  }

  /// Clear all message cache
  Future<void> clearAll() async {
    await messageBox.clear();
  }

  /// Check if cache is stale (older than 5 minutes)
  bool isCacheStale(String conversationId) {
    final key = 'messages_$conversationId';
    final timestamp = messageBox.get('${key}_timestamp');

    if (timestamp == null) return true;

    final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp as int);
    final now = DateTime.now();
    final difference = now.difference(cacheTime);

    // Cache is stale after 5 minutes
    return difference.inMinutes > 5;
  }
}
