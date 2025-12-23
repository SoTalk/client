import 'package:json_annotation/json_annotation.dart';

part 'send_message_request.g.dart';

/// Request body for sending a message
@JsonSerializable()
class SendMessageRequest {
  @JsonKey(name: 'recipient_id')
  final String recipientId;

  @JsonKey(name: 'content', toJson: _contentToJson, fromJson: _contentFromJson)
  final String content;

  @JsonKey(name: 'content_type')
  final String contentType;

  @JsonKey(name: 'signature')
  final String? signature;

  @JsonKey(name: 'reply_to_id')
  final String? replyToId;

  SendMessageRequest({
    required this.recipientId,
    required this.content,
    required this.contentType,
    this.signature,
    this.replyToId,
  });

  // Send plain text content directly (no encryption)
  static String _contentToJson(String content) {
    // Just return plain text - no base64 encoding
    return content;
  }

  // Receive plain text content from backend
  static String _contentFromJson(dynamic content) {
    if (content is String) {
      return content;
    }
    return '';
  }

  factory SendMessageRequest.fromJson(Map<String, dynamic> json) =>
      _$SendMessageRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SendMessageRequestToJson(this);
}
