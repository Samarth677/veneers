enum AssistantRole { user, assistant }

class AssistantMessage {
  AssistantMessage({
    required this.role,
    required this.text,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final AssistantRole role;
  final String text;
  final DateTime createdAt;

  bool get isUser => role == AssistantRole.user;
}
