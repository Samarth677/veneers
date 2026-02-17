import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:veneers_app/features/assistant/models/assistant_message.dart';
import 'package:veneers_app/features/assistant/services/assistant_service.dart';
import 'package:veneers_app/features/assistant/state/assistant_state.dart';

final assistantServiceProvider = Provider<AssistantService>(
  (ref) => AssistantService(),
);

final assistantControllerProvider =
    StateNotifierProvider<AssistantController, AssistantState>(
  (ref) => AssistantController(ref.read(assistantServiceProvider)),
);

class AssistantController extends StateNotifier<AssistantState> {
  AssistantController(this._service) : super(const AssistantState()) {
    _seedWelcome();
  }

  final AssistantService _service;

  static const _disclaimer =
      'I can share general education, but this is not a diagnosis. '
      'Your dentist will confirm the best treatment plan for you.';

  void _seedWelcome() {
    final intro = AssistantMessage(
      role: AssistantRole.assistant,
      text:
          'Welcome! I am Dr. DunnAvant\'s virtual assistant. Ask me anything about veneers, comfort, or financing.',
    );
    final disclaimer = AssistantMessage(
      role: AssistantRole.assistant,
      text: _disclaimer,
    );
    state = state.copyWith(
      messages: [
        ...state.messages,
        intro,
        disclaimer,
      ],
    );
  }

  Future<void> send(String input) async {
    final message = input.trim();
    if (message.isEmpty || state.isLoading) return;

    const typingDelay = Duration(milliseconds: 200);

    final userEntry = AssistantMessage(role: AssistantRole.user, text: message);
    state = state.copyWith(
      messages: [...state.messages, userEntry],
      isLoading: true,
      clearError: true,
    );

    try {
      await Future<void>.delayed(typingDelay);
      final reply = await _service.respond(message);
      final assistantEntry = AssistantMessage(
        role: AssistantRole.assistant,
        text: reply.message,
      );

      final newSuggestions = reply.suggestions.isNotEmpty
          ? reply.suggestions
          : state.suggestions;

      state = state.copyWith(
        messages: [...state.messages, assistantEntry],
        suggestions: newSuggestions,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'I ran into an issue getting that answer. Please try again.',
      );
    }
  }

  void useSuggestion(String suggestion) {
    send(suggestion);
  }

  void dismissError() {
    if (state.error != null) {
      state = state.copyWith(clearError: true);
    }
  }
}
