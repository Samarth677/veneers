import 'package:veneers_app/features/assistant/models/assistant_message.dart';

class AssistantState {
  const AssistantState({
    this.messages = const [],
    this.suggestions = const [
      'How do veneers work?',
      'Will the procedure hurt?',
      'Do you offer financing?',
    ],
    this.isLoading = false,
    this.error,
  });

  final List<AssistantMessage> messages;
  final List<String> suggestions;
  final bool isLoading;
  final String? error;

  AssistantState copyWith({
    List<AssistantMessage>? messages,
    List<String>? suggestions,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return AssistantState(
      messages: messages ?? this.messages,
      suggestions: suggestions ?? this.suggestions,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}
