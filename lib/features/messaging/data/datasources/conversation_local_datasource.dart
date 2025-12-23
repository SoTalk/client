import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/storage_keys.dart';
import '../models/conversation_model.dart';

/// Local data source for conversations
/// Handles Hive caching for offline support
@lazySingleton
class ConversationLocalDataSource {
  final Box conversationBox;

  ConversationLocalDataSource(
    @Named(StorageKeys.conversationBox) this.conversationBox,
  );

  /// Cache conversations list with timestamp
  Future<void> cacheConversations(List<ConversationModel> conversations) async {
    try {
      // Convert to JSON and then to primitive types for Hive
      final conversationsJson = conversations.map((c) {
        final json = c.toJson();
        // Deep convert to ensure no custom objects remain
        return _deepConvert(json);
      }).toList();

      // Store conversations
      await conversationBox.put('conversations', conversationsJson);

      // Store timestamp for cache invalidation
      await conversationBox.put(
        'conversations_timestamp',
        DateTime.now().millisecondsSinceEpoch,
      );
    } catch (e) {
      print('Error caching conversations: $e');
      // Don't throw - caching failure shouldn't break the app
    }
  }

  /// Get cached conversations
  List<ConversationModel>? getCachedConversations() {
    try {
      final cached = conversationBox.get('conversations');
      if (cached == null) return null;

      final List<dynamic> conversationsList = cached as List<dynamic>;
      return conversationsList
          .map(
            (json) => ConversationModel.fromJson(
              Map<String, dynamic>.from(json as Map),
            ),
          )
          .toList();
    } catch (e) {
      print('Error getting cached conversations: $e');
      return null;
    }
  }

  /// Cache a single conversation
  Future<void> cacheConversation(ConversationModel conversation) async {
    try {
      final json = conversation.toJson();
      await conversationBox.put(
        'conversation_${conversation.id}',
        _deepConvert(json),
      );
    } catch (e) {
      print('Error caching conversation: $e');
    }
  }

  /// Get a single cached conversation
  ConversationModel? getCachedConversation(String conversationId) {
    try {
      final cached = conversationBox.get('conversation_$conversationId');
      if (cached == null) return null;

      return ConversationModel.fromJson(
        Map<String, dynamic>.from(cached as Map),
      );
    } catch (e) {
      print('Error getting cached conversation: $e');
      return null;
    }
  }

  /// Deep convert to ensure all objects are primitive types for Hive
  dynamic _deepConvert(dynamic value) {
    if (value == null) return null;

    if (value is Map) {
      return value.map(
        (key, val) => MapEntry(key.toString(), _deepConvert(val)),
      );
    }

    if (value is List) {
      return value.map((item) => _deepConvert(item)).toList();
    }

    // Primitives: String, int, double, bool
    if (value is String || value is int || value is double || value is bool) {
      return value;
    }

    // DateTime - convert to ISO string
    if (value is DateTime) {
      return value.toIso8601String();
    }

    // If it's a custom object, try to convert to string
    return value.toString();
  }

  /// Delete cached conversation
  Future<void> deleteCachedConversation(String conversationId) async {
    await conversationBox.delete('conversation_$conversationId');
  }

  /// Clear all conversation cache
  Future<void> clearAll() async {
    await conversationBox.clear();
  }

  /// Check if cache is stale (older than 5 seconds)
  bool isCacheStale() {
    final timestamp = conversationBox.get('conversations_timestamp');

    if (timestamp == null) return true;

    final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp as int);
    final now = DateTime.now();
    final difference = now.difference(cacheTime);

    // Cache is stale after 5 seconds (very short for real-time sync)
    return difference.inSeconds > 5;
  }
}
