import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AssistantReply {
  const AssistantReply({
    required this.message,
    this.suggestions = const [],
  });

  final String message;
  final List<String> suggestions;
}

class AssistantService {
  AssistantService({Dio? client}) : _client = client ?? Dio();

  final Dio _client;

  Future<AssistantReply> respond(String prompt) async {
    final endpoint =
        dotenv.maybeGet('AI_ASSISTANT_URL') ?? const String.fromEnvironment('AI_ASSISTANT_URL');
    if (endpoint.isNotEmpty) {
      try {
        final response = await _client.post(
          endpoint,
          data: {'message': prompt},
          options: Options(
            headers: _authHeader(),
            sendTimeout: const Duration(seconds: 12),
            receiveTimeout: const Duration(seconds: 12),
          ),
        );
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final text = data['reply'] ??
              data['message'] ??
              data['content'] ??
              data['answer'] ??
              data.toString();
          final suggestions = (data['suggestions'] as List?)?.cast<String>() ?? const <String>[];
          if (text is String && text.trim().isNotEmpty) {
            return AssistantReply(message: text.trim(), suggestions: suggestions);
          }
        } else if (data is String && data.trim().isNotEmpty) {
          return AssistantReply(message: data.trim());
        }
      } catch (_) {
        // Ignore network failures and continue with local fallback.
      }
    }
    return _localFallback(prompt);
  }

  Map<String, String>? _authHeader() {
    final token =
        dotenv.maybeGet('AI_ASSISTANT_KEY') ?? dotenv.maybeGet('AI_ASSISTANT_TOKEN') ?? '';
    if (token.isEmpty) return null;
    return {'Authorization': 'Bearer $token'};
  }

  AssistantReply _localFallback(String prompt) {
    final normalized = prompt.toLowerCase();
    final topic = _topics
        .map((topic) => (topic, topic.score(normalized)))
        .where((entry) => entry.$2 > 0)
        .fold<(AssistantTopic?, int)>((null, 0), (prev, entry) {
      if (entry.$2 > prev.$2 ||
          (entry.$2 == prev.$2 && entry.$1.priority > (prev.$1?.priority ?? 0))) {
        return (entry.$1, entry.$2);
      }
      return prev;
    }).$1;

    if (topic != null) {
      final variationIndex = Random().nextInt(topic.responses.length);
      final reply = topic.responses[variationIndex];
      return AssistantReply(
        message: reply,
        suggestions: topic.followUps.isEmpty ? const [] : List.of(topic.followUps),
      );
    }

    const fallback =
        'I can help with veneers planning, recovery, comfort, and financial questions. '
        'Could you share a bit more detail about what you would like to know?';
    return AssistantReply(
      message: fallback,
      suggestions: const [
        'How long do veneers last?',
        'What can I expect after my appointment?',
        'Do you offer payment plans?',
      ],
    );
  }
}

class AssistantTopic {
  const AssistantTopic({
    required this.keywords,
    required this.responses,
    required this.priority,
    this.followUps = const [],
  });

  final List<String> keywords;
  final List<String> responses;
  final int priority;
  final List<String> followUps;

  int score(String prompt) {
    var hits = 0;
    for (final keyword in keywords) {
      if (prompt.contains(keyword)) {
        hits++;
      }
    }
    return hits;
  }
}

final List<AssistantTopic> _topics = [
  AssistantTopic(
    keywords: ['hello', 'hi', 'hey', 'good morning', 'good evening'],
    responses: [
      'Hi there! I am Dr. DunnAvant\'s virtual assistant. What would you like to know about your smile journey?',
      'Hello! I am here to answer questions about veneers, comfort, financing, or next steps. How can I help?',
    ],
    priority: 4,
    followUps: const [
      'How do veneers work?',
      'What happens at the first visit?',
      'Does the procedure hurt?',
    ],
  ),
  AssistantTopic(
    keywords: ['process', 'steps', 'how do veneers', 'consult', 'planning', 'digital scan'],
    responses: const [
      'We start with a smile design consult where photos and scans are reviewed. '
          'Your dentist will preview the shape and shade, then schedule a preparation visit for precise shaping. '
          'Your final visit bonds the veneers in place and we fine tune the bite before you head home with your new smile.',
      'The flow is consult, trial design, prep visit, and final bonding. Each step is focused on comfort and ensuring the look fits your facial features.',
    ],
    priority: 10,
    followUps: const [
      'How long does the whole process take?',
      'Will I have temporary veneers?',
      'How do I prepare for the consultation?',
    ],
  ),
  AssistantTopic(
    keywords: ['timeline', 'how long', 'weeks', 'days', 'appointment'],
    responses: const [
      'Most veneer cases take about 3-4 weeks start to finish. You\'ll have a design consult, a preparation visit, and a final bonding visit once the lab completes your custom shells.',
      'Expect around three appointments across a month. If you need whitening or gum contouring we plan that into your schedule as well.',
    ],
    priority: 8,
    followUps: const [
      'Can the process be rushed?',
      'What should I do between visits?',
      'Will I wear temporaries the whole time?',
    ],
  ),
  AssistantTopic(
    keywords: ['pain', 'hurt', 'numb', 'sore', 'sensitivity', 'comfortable'],
    responses: const [
      'Your teeth are numbed for the preparation appointment, so you should only feel gentle vibration. '
          'Most guests experience mild tenderness for a day or two which responds well to over-the-counter pain relief.',
      'We use local anesthesia and can add comfort options like nitrous oxide. Any post-visit sensitivity is short-lived and manageable with ibuprofen or acetaminophen.',
    ],
    priority: 9,
    followUps: const [
      'How should I care for my teeth after the visit?',
      'What comfort options do you provide?',
    ],
  ),
  AssistantTopic(
    keywords: ['cost', 'price', 'financ', 'afford', 'payment', 'insurance'],
    responses: const [
      'Porcelain veneers typically range from \$1200-\$1900 per tooth in our practice depending on design complexity. '
          'We partner with financing programs and in-house payment plans to keep monthly investments comfortable.',
      'Insurance rarely covers cosmetic veneers, but we prepare complimentary financing approvals. '
          'Many patients bundle care into predictable monthly payments through partners like CareCredit.',
    ],
    priority: 9,
    followUps: const [
      'What financing options do you have?',
      'How many veneers do people usually need?',
      'Can I bundle whitening or Invisalign?',
    ],
  ),
  AssistantTopic(
    keywords: ['aftercare', 'care', 'maintain', 'maintenance', 'clean', 'eating', 'diet'],
    responses: const [
      'Treat veneers like natural teeth: brush twice daily with a soft brush, floss, and avoid biting into ice or pens. '
          'We provide a night guard if you clench to protect your investment.',
      'Plan on routine hygiene visits twice a year. Skip chewing very hard foods in the front and wear a night guard if you grind. Daily brushing and flossing keep them bright.',
    ],
    priority: 7,
    followUps: const [
      'Will veneers stain?',
      'Do I need special toothpaste?',
    ],
  ),
  AssistantTopic(
    keywords: ['whiten', 'stain', 'color', 'shade', 'match'],
    responses: const [
      'Porcelain veneers resist staining better than enamel, so coffee and wine are fine in moderation. '
          'We pick a shade that complements your skin tone and can whiten lower teeth to match.',
      'Once veneers are bonded the color is set, but they stay bright for years. Professional cleanings and polishing keep the luster fresh.',
    ],
    priority: 6,
    followUps: const [
      'Can you whiten the rest of my teeth?',
      'How do you choose the veneer shade?',
    ],
  ),
  AssistantTopic(
    keywords: ['repair', 'chip', 'crack', 'broke', 'fall off', 'emergency'],
    responses: const [
      'If a veneer chips or comes loose, reach out immediately. We can typically rebond or repair it the same day, and we keep digital scans on file to remake it quickly.',
      'Save any pieces and call our emergency line. Temporary bonding keeps things protected until we craft a new veneer.',
    ],
    priority: 8,
    followUps: const [
      'Do you have 24/7 support?',
      'What qualifies as a dental emergency?',
    ],
  ),
  AssistantTopic(
    keywords: ['invisalign', 'aligner', 'braces', 'crooked', 'alignment'],
    responses: const [
      'Veneers can camouflage minor misalignment, but we often pair them with clear aligners for bite harmony. '
          'We can evaluate whether Invisalign or prep-less veneers suit your goals best.',
      'For larger rotations or crowding, short-term aligner therapy first keeps tooth reduction minimal. Then we refine shape with veneers.',
    ],
    priority: 5,
    followUps: const [
      'Can I start with Invisalign?',
      'What if I only want whitening?',
    ],
  ),
];
