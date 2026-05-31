import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_message.dart';
import 'package:flutter/services.dart';
import 'dart:convert';

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier();
});

class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;

  ChatState({required this.messages, this.isLoading = false});

  ChatState copyWith({List<ChatMessage>? messages, bool? isLoading}) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// ──────────────────────────────────────────────────────────────
//  Offline First Aid Knowledge Engine
// ──────────────────────────────────────────────────────────────

class _GuideEntry {
  final String id;
  final String title;
  final String description;
  final String category;
  final List<String> steps;
  final String illustration;
  final List<String> keywords; // auto-generated for matching

  _GuideEntry({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.steps,
    required this.illustration,
    required this.keywords,
  });
}

class ChatNotifier extends StateNotifier<ChatState> {
  final List<_GuideEntry> _guides = [];
  bool _isInitialized = false;

  ChatNotifier() : super(ChatState(messages: [])) {
    _initEngine();
  }

  // ── Keyword map: maps common words/phrases to guide IDs ──
  static const Map<String, List<String>> _keywordToGuideIds = {
    // CPR
    'cpr': ['fa_cpr'],
    'cardiopulmonary': ['fa_cpr'],
    'resuscitation': ['fa_cpr'],
    'not breathing': ['fa_cpr'],
    'stopped breathing': ['fa_cpr'],
    'no pulse': ['fa_cpr'],
    'unconscious': ['fa_cpr', 'fa_spinal'],
    'unresponsive': ['fa_cpr'],
    'heart stopped': ['fa_cpr'],
    'no heartbeat': ['fa_cpr'],

    // Bleeding
    'bleeding': ['fa_bleeding'],
    'blood': ['fa_bleeding'],
    'cut': ['fa_bleeding'],
    'wound': ['fa_bleeding', 'fa_burns'],
    'tourniquet': ['fa_bleeding'],
    'gash': ['fa_bleeding'],
    'laceration': ['fa_bleeding'],
    'arterial': ['fa_bleeding'],

    // Fractures
    'fracture': ['fa_fractures'],
    'broken bone': ['fa_fractures'],
    'broken leg': ['fa_fractures'],
    'broken arm': ['fa_fractures'],
    'broken hand': ['fa_fractures'],
    'broken wrist': ['fa_fractures'],
    'splint': ['fa_fractures'],
    'bone': ['fa_fractures'],
    'snap': ['fa_fractures'],
    'dislocation': ['fa_fractures'],
    'dislocated': ['fa_fractures'],

    // Burns
    'burn': ['fa_burns'],
    'burns': ['fa_burns'],
    'road rash': ['fa_burns'],
    'scald': ['fa_burns'],
    'blister': ['fa_burns'],
    'fire': ['fa_burns'],
    'flame': ['fa_burns'],
    'hot water': ['fa_burns'],
    'thermal': ['fa_burns'],
    'friction': ['fa_burns'],

    // Choking
    'choking': ['fa_choking'],
    'choke': ['fa_choking'],
    'heimlich': ['fa_choking'],
    'can\'t breathe': ['fa_choking', 'fa_anaphylaxis'],
    'airway blocked': ['fa_choking'],
    'swallowed': ['fa_choking', 'fa_poisoning'],
    'throat': ['fa_choking'],

    // Spinal
    'spinal': ['fa_spinal'],
    'spine': ['fa_spinal'],
    'neck injury': ['fa_spinal'],
    'back injury': ['fa_spinal'],
    'paralysis': ['fa_spinal'],
    'paralyzed': ['fa_spinal'],
    'can\'t move': ['fa_spinal'],
    'can\'t feel legs': ['fa_spinal'],
    'helmet': ['fa_spinal'],

    // Stroke
    'stroke': ['fa_stroke'],
    'face drooping': ['fa_stroke'],
    'slurred speech': ['fa_stroke'],
    'arm weakness': ['fa_stroke'],
    'fast protocol': ['fa_stroke'],
    'one side': ['fa_stroke'],

    // Heart attack
    'heart attack': ['fa_heart_attack'],
    'chest pain': ['fa_heart_attack'],
    'chest pressure': ['fa_heart_attack'],
    'heart': ['fa_heart_attack'],
    'cardiac': ['fa_heart_attack', 'fa_cpr'],
    'nitroglycerin': ['fa_heart_attack'],
    'aspirin': ['fa_heart_attack'],

    // Seizure
    'seizure': ['fa_seizure'],
    'epilepsy': ['fa_seizure'],
    'convulsion': ['fa_seizure'],
    'fit': ['fa_seizure'],
    'shaking': ['fa_seizure'],
    'tremor': ['fa_seizure'],

    // Shock
    'shock': ['fa_shock'],
    'pale': ['fa_shock'],
    'cold skin': ['fa_shock'],
    'faint': ['fa_shock'],
    'fainting': ['fa_shock'],
    'dizzy': ['fa_shock'],
    'lightheaded': ['fa_shock'],
    'weak pulse': ['fa_shock'],

    // Anaphylaxis
    'anaphylaxis': ['fa_anaphylaxis'],
    'allergic reaction': ['fa_anaphylaxis'],
    'allergy': ['fa_anaphylaxis'],
    'epipen': ['fa_anaphylaxis'],
    'swelling': ['fa_anaphylaxis', 'fa_fractures'],
    'hives': ['fa_anaphylaxis'],
    'bee sting': ['fa_anaphylaxis'],
    'wasp sting': ['fa_anaphylaxis'],
    'insect bite': ['fa_anaphylaxis'],
    'peanut': ['fa_anaphylaxis'],

    // Head trauma
    'head injury': ['fa_head_trauma'],
    'head trauma': ['fa_head_trauma'],
    'concussion': ['fa_head_trauma'],
    'hit head': ['fa_head_trauma'],
    'bump head': ['fa_head_trauma'],
    'skull': ['fa_head_trauma'],
    'dizzy after hit': ['fa_head_trauma'],
    'vomiting after hit': ['fa_head_trauma'],

    // Poisoning
    'poison': ['fa_poisoning'],
    'poisoning': ['fa_poisoning'],
    'toxic': ['fa_poisoning'],
    'ingested': ['fa_poisoning'],
    'chemical': ['fa_poisoning', 'fa_eye_injury'],
    'overdose': ['fa_poisoning'],
    'drug overdose': ['fa_poisoning'],

    // Amputation
    'amputation': ['fa_amputation'],
    'severed': ['fa_amputation'],
    'cut off': ['fa_amputation'],
    'finger cut': ['fa_amputation'],
    'limb': ['fa_amputation'],
    'detached': ['fa_amputation'],

    // Eye injury
    'eye injury': ['fa_eye_injury'],
    'eye': ['fa_eye_injury'],
    'splash in eye': ['fa_eye_injury'],
    'foreign object eye': ['fa_eye_injury'],
    'can\'t see': ['fa_eye_injury'],
    'vision': ['fa_eye_injury'],
    'blind': ['fa_eye_injury'],

    // General accident/crash
    'accident': ['fa_bleeding', 'fa_spinal', 'fa_fractures', 'fa_head_trauma'],
    'crash': ['fa_bleeding', 'fa_spinal', 'fa_fractures', 'fa_head_trauma'],
    'collision': ['fa_bleeding', 'fa_spinal', 'fa_fractures'],
    'car crash': ['fa_bleeding', 'fa_spinal', 'fa_fractures', 'fa_head_trauma'],
    'bike crash': ['fa_bleeding', 'fa_burns', 'fa_fractures', 'fa_spinal'],
    'motorcycle': ['fa_bleeding', 'fa_burns', 'fa_fractures', 'fa_spinal'],
    'hit by car': ['fa_bleeding', 'fa_spinal', 'fa_fractures', 'fa_head_trauma'],
    'pedestrian': ['fa_bleeding', 'fa_spinal', 'fa_fractures'],
    'rollover': ['fa_spinal', 'fa_head_trauma', 'fa_fractures'],
    'trapped': ['fa_spinal', 'fa_fractures'],
  };

  // ── Quick-answer intents ──
  static const Map<String, String> _quickAnswers = {
    'emergency number': '📞 **Emergency Numbers:**\n\n'
        '• **India:** 112 (Universal), 108 (Ambulance), 100 (Police), 101 (Fire)\n'
        '• **USA / Canada:** 911\n'
        '• **UK:** 999 or 112\n'
        '• **EU:** 112\n'
        '• **Australia:** 000\n\n'
        '> Call **112** from any mobile phone — it works in most countries worldwide, even without a SIM card.',

    'what to do after accident': '🚗 **Immediate Steps After a Road Accident:**\n\n'
        '1. **Stay calm** and check yourself for injuries\n'
        '2. **Turn on hazard lights** and place warning triangles if available\n'
        '3. **Check on others** — passengers, other drivers, pedestrians\n'
        '4. **Call emergency services** (112 in India)\n'
        '5. **Do NOT move** anyone with suspected spinal/neck injury\n'
        '6. **Control bleeding** with direct pressure if needed\n'
        '7. **Document the scene** — take photos of vehicles, positions, damage\n'
        '8. **Exchange information** — names, license, insurance, phone numbers\n'
        '9. **File an FIR** at the nearest police station within 24 hours\n'
        '10. **Seek medical attention** even if injuries seem minor',

    'exchange info': '📋 **Information to Exchange After an Accident:**\n\n'
        '• Full name and contact number\n'
        '• Driver\'s license number\n'
        '• Vehicle registration / license plate number\n'
        '• Insurance company name and policy number\n'
        '• Make, model, and color of the vehicle\n'
        '• Names and contact info of any witnesses\n\n'
        '> 📸 **Pro tip:** Take photos of the other driver\'s documents and license plate — it\'s faster and more reliable than writing things down.',

    'document scene': '📸 **How to Document an Accident Scene:**\n\n'
        '1. **Wide shots** — overall scene from all 4 directions\n'
        '2. **Vehicle damage** — close-ups of all damaged areas\n'
        '3. **License plates** — of all vehicles involved\n'
        '4. **Skid marks / debris** — on the road\n'
        '5. **Traffic signals / signs** — nearby the scene\n'
        '6. **Injuries** — visible injuries (with consent)\n'
        '7. **Weather / road conditions** — wet road, poor visibility, etc.\n'
        '8. **Timestamps** — note the exact time\n\n'
        '> These photos are critical evidence for insurance claims and police reports.',

    'insurance claim': '📄 **Filing an Insurance Claim After an Accident:**\n\n'
        '1. **Notify your insurer** within 24 hours of the accident\n'
        '2. **File an FIR** at the nearest police station\n'
        '3. **Get a copy of the FIR** for your records\n'
        '4. **Do not get repairs done** before the surveyor inspects\n'
        '5. **Collect documents:** FIR copy, driving license, RC book, insurance policy, photos\n'
        '6. **Fill out the claim form** provided by your insurance company\n'
        '7. **Get the surveyor\'s assessment** of the damage\n'
        '8. **Track your claim** status regularly\n\n'
        '> ⏰ Most insurance companies require claims to be filed within **24-48 hours**.',

    'recovery position': '🛏️ **How to Place Someone in the Recovery Position:**\n\n'
        '1. Kneel beside the person who is lying on their back\n'
        '2. Place the arm nearest to you at a right angle to their body\n'
        '3. Take their far hand and hold it against their cheek nearest to you\n'
        '4. With your other hand, pull the far knee up so the foot is flat on the ground\n'
        '5. Pull the knee towards you to roll them onto their side\n'
        '6. Adjust the top leg so the hip and knee are at right angles\n'
        '7. Tilt the head back to keep the airway open\n'
        '8. Monitor breathing until help arrives\n\n'
        '> ⚠️ Do **NOT** use if you suspect a spinal injury — keep the person still.',
  };

  Future<void> _initEngine() async {
    try {
      final String jsonString =
          await rootBundle.loadString('assets/data/first_aid_guides.json');
      final List<dynamic> data = json.decode(jsonString);

      for (final item in data) {
        // Auto-generate keywords from title + description
        final allText =
            '${item['title']} ${item['description']}'.toLowerCase();
        final words = allText
            .replaceAll(RegExp(r'[^a-z0-9\s]'), '')
            .split(RegExp(r'\s+'))
            .where((w) => w.length > 2)
            .toSet()
            .toList();

        _guides.add(_GuideEntry(
          id: item['id'],
          title: item['title'],
          description: item['description'],
          category: item['category'],
          steps: List<String>.from(item['steps']),
          illustration: item['illustration'],
          keywords: words,
        ));
      }
    } catch (_) {
      // Guides will be empty but engine still works
    }

    _isInitialized = true;

    state = state.copyWith(
      messages: [
        ChatMessage(
          text: '👋 **Hello! I am the CrashZero Emergency Assistant.**\n\n'
              'I work **100% offline** — no internet needed.\n\n'
              'I can help you with:\n'
              '• 🩹 First aid instructions (CPR, bleeding, burns, fractures...)\n'
              '• 🚗 What to do after a road accident\n'
              '• 📋 Exchanging information with other drivers\n'
              '• 📸 Documenting the accident scene\n'
              '• 📞 Emergency phone numbers\n\n'
              'Describe your emergency or ask a question!',
          isUser: false,
        )
      ],
    );
  }

  // ── Main message handler ──
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty || !_isInitialized || state.isLoading) return;

    final userMessage = ChatMessage(text: text, isUser: true);
    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isLoading: true,
    );

    // Small delay to feel natural
    await Future.delayed(const Duration(milliseconds: 300));

    final response = _generateResponse(text);
    final botMessage = ChatMessage(text: response, isUser: false);

    state = state.copyWith(
      messages: [...state.messages, botMessage],
      isLoading: false,
    );
  }

  String _generateResponse(String input) {
    final query = input.toLowerCase().trim();

    // 1. Handle greetings
    if (_matchesAny(query, ['hi', 'hello', 'hey', 'hii', 'hiii', 'helo', 'hola', 'namaste', 'good morning', 'good evening', 'good afternoon'])) {
      return '👋 Hello! I\'m here to help with emergencies and first aid.\n\n'
          'You can ask me things like:\n'
          '• *"Someone is bleeding heavily"*\n'
          '• *"How do I perform CPR?"*\n'
          '• *"What to do after a car accident?"*\n'
          '• *"Emergency numbers"*\n\n'
          'What do you need help with?';
    }

    // 2. Handle thanks
    if (_matchesAny(query, ['thanks', 'thank you', 'thankyou', 'thank', 'thx', 'tysm', 'appreciate'])) {
      return '🙏 You\'re welcome! Stay safe out there.\n\nFeel free to ask if you need anything else.';
    }

    // 3. Handle help/what can you do
    if (_matchesAny(query, ['help', 'what can you do', 'what do you do', 'features', 'menu', 'options', 'commands'])) {
      return '🆘 **I can help with the following:**\n\n'
          '**First Aid Guides:**\n'
          '• CPR / Resuscitation\n'
          '• Severe Bleeding Control\n'
          '• Bone Fractures & Splinting\n'
          '• Burns & Road Rash\n'
          '• Choking (Heimlich Maneuver)\n'
          '• Spinal Injury Precautions\n'
          '• Stroke (FAST Protocol)\n'
          '• Heart Attack Response\n'
          '• Seizures / Epilepsy\n'
          '• Medical Shock\n'
          '• Allergic Reaction (Anaphylaxis)\n'
          '• Head Trauma & Concussion\n'
          '• Poisoning\n'
          '• Severe Trauma & Amputation\n'
          '• Eye Injuries\n\n'
          '**Accident Assistance:**\n'
          '• What to do after an accident\n'
          '• Emergency phone numbers\n'
          '• Documenting the scene\n'
          '• Exchanging driver information\n'
          '• Insurance claims\n'
          '• Recovery position\n\n'
          'Just describe your situation and I\'ll guide you step by step!';
    }

    // 4. Handle off-topic
    if (_matchesAny(query, ['joke', 'funny', 'tell me a joke', 'sing', 'song', 'weather', 'news', 'game', 'play', 'movie', 'music'])) {
      return '😊 I appreciate the conversation, but I\'m focused entirely on **emergency response and first aid**.\n\n'
          'If you or someone near you needs medical help, describe the situation and I\'ll guide you immediately!';
    }

    // 5. Check quick answers (multi-word intent matching)
    for (final entry in _quickAnswers.entries) {
      if (query.contains(entry.key) || _fuzzyContains(query, entry.key)) {
        return entry.value;
      }
    }

    // 6. Match against keyword database → find relevant guides
    final matchedGuideIds = <String, int>{}; // guideId → match score

    for (final entry in _keywordToGuideIds.entries) {
      if (query.contains(entry.key) || _fuzzyContains(query, entry.key)) {
        for (final id in entry.value) {
          matchedGuideIds[id] = (matchedGuideIds[id] ?? 0) + 1;
        }
      }
    }

    // Also do direct text matching against guide titles and descriptions
    for (final guide in _guides) {
      final titleLower = guide.title.toLowerCase();
      final descLower = guide.description.toLowerCase();
      final queryWords = query.split(RegExp(r'\s+'));

      for (final word in queryWords) {
        if (word.length < 3) continue;
        if (titleLower.contains(word) || descLower.contains(word)) {
          matchedGuideIds[guide.id] = (matchedGuideIds[guide.id] ?? 0) + 1;
        }
      }
    }

    if (matchedGuideIds.isNotEmpty) {
      // Sort by score (highest match first)
      final sorted = matchedGuideIds.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      // Take top matches (max 3)
      final topIds = sorted.take(3).map((e) => e.key).toList();
      final topGuides =
          _guides.where((g) => topIds.contains(g.id)).toList();

      // Sort topGuides by their order in topIds
      topGuides.sort(
          (a, b) => topIds.indexOf(a.id).compareTo(topIds.indexOf(b.id)));

      if (topGuides.length == 1) {
        return _formatSingleGuide(topGuides.first);
      } else {
        return _formatMultipleGuides(topGuides);
      }
    }

    // 7. No match found — show helpful fallback
    return '🤔 I couldn\'t find a specific guide for that query.\n\n'
        '**Try asking about:**\n'
        '• A specific injury (bleeding, fracture, burn, choking)\n'
        '• A medical emergency (heart attack, stroke, seizure)\n'
        '• Accident procedures (what to do, emergency numbers)\n\n'
        '**Example questions:**\n'
        '• *"Someone is bleeding from their leg"*\n'
        '• *"How to do CPR"*\n'
        '• *"Car accident what should I do"*\n'
        '• *"Emergency numbers"*\n\n'
        'Or type **"help"** to see everything I can assist with.';
  }

  // ── Format a single guide as a detailed response ──
  String _formatSingleGuide(_GuideEntry guide) {
    final buffer = StringBuffer();
    buffer.writeln('${guide.illustration} **${guide.title}**\n');
    buffer.writeln('${guide.description}\n');
    buffer.writeln('**Follow these steps:**\n');
    for (int i = 0; i < guide.steps.length; i++) {
      buffer.writeln('**${i + 1}.** ${guide.steps[i]}\n');
    }
    buffer.writeln('---');
    buffer.writeln(
        '> ⚠️ **Always call emergency services (112)** if the situation is life-threatening.');
    return buffer.toString();
  }

  // ── Format multiple guides as a summary with steps ──
  String _formatMultipleGuides(List<_GuideEntry> guides) {
    final buffer = StringBuffer();
    buffer.writeln(
        '🚨 **I found ${guides.length} relevant guides for your situation:**\n');

    for (final guide in guides) {
      buffer.writeln('${guide.illustration} **${guide.title}**\n');
      buffer.writeln('${guide.description}\n');
      buffer.writeln('**Steps:**\n');
      for (int i = 0; i < guide.steps.length; i++) {
        buffer.writeln('${i + 1}. ${guide.steps[i]}');
      }
      buffer.writeln('');
    }

    buffer.writeln('---');
    buffer.writeln(
        '> ⚠️ **Call 112 immediately** in any life-threatening situation.');
    return buffer.toString();
  }

  // ── Helper: exact match ──
  bool _matchesAny(String query, List<String> targets) {
    for (final t in targets) {
      if (query == t || query.startsWith('$t ') || query.endsWith(' $t') || query.contains(' $t ')) {
        return true;
      }
    }
    return false;
  }

  // ── Helper: fuzzy substring check ──
  bool _fuzzyContains(String query, String target) {
    // Split target into words and check if all words exist in query
    final targetWords = target.split(RegExp(r'\s+'));
    if (targetWords.length <= 1) return false;
    return targetWords.every((w) => query.contains(w));
  }
}
