import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'voice_service.dart';

class AiService {
  AiService._privateConstructor();
  static final AiService instance = AiService._privateConstructor();

  // IMPORTANT: For production, do not hardcode keys. 
  // Use String.fromEnvironment or a secure backend.
  static const String _geminiApiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');
  
  Map<String, dynamic>? _offlineDecisionTree;

  /// Initialize the offline decision tree
  Future<void> init() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/data/decision_tree.json');
      final Map<String, dynamic> data = jsonDecode(jsonString);
      _offlineDecisionTree = data['keywords'];
    } catch (e) {
      debugPrint('Error loading decision tree: $e');
    }
  }

  /// Get emergency guidance for a given query
  Future<String> getEmergencyGuidance(String query) async {
    String responseText = '';

    // 1. Try Online AI (Gemini)
    if (_geminiApiKey.isNotEmpty) {
      try {
        final model = GenerativeModel(
          model: 'gemini-1.5-flash',
          apiKey: _geminiApiKey,
        );
        
        final prompt = 'You are a concise emergency first-aid assistant. '
            'Provide immediate, short, actionable advice for this emergency: "$query". '
            'Do not use markdown formatting. Keep it under 3 sentences.';
            
        final content = [Content.text(prompt)];
        final response = await model.generateContent(content);
        
        if (response.text != null && response.text!.isNotEmpty) {
          responseText = response.text!;
        }
      } catch (e) {
        debugPrint('Gemini API failed (offline or rate limit): $e');
      }
    } else {
      debugPrint('Gemini API Key missing, falling back to offline mode.');
    }

    // 2. Fallback to Offline Decision Tree
    if (responseText.isEmpty) {
      responseText = _getOfflineGuidance(query);
    }

    // 3. Read aloud using Voice TTS
    VoiceService.instance.speak(responseText);

    return responseText;
  }

  String _getOfflineGuidance(String query) {
    if (_offlineDecisionTree == null) return "Emergency. Call for help.";
    
    final lowerQuery = query.toLowerCase();
    
    for (final key in _offlineDecisionTree!.keys) {
      if (lowerQuery.contains(key.toLowerCase())) {
        return _offlineDecisionTree![key];
      }
    }
    
    return _offlineDecisionTree!['default'] ?? "Emergency. Call for help.";
  }
}
