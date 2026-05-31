import 'dart:convert';
import 'package:flutter/services.dart';

class GuideRepository {
  /// Fetch all safety and first aid guides loaded from assets
  Future<List<FirstAidGuide>> getFirstAidGuides() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/data/first_aid_guides.json');
      final List<dynamic> jsonList = jsonDecode(jsonString) as List;
      
      return jsonList.map((item) => FirstAidGuide.fromMap(Map<String, dynamic>.from(item as Map))).toList();
    } catch (e) {
      return [];
    }
  }
}

class FirstAidGuide {
  final String id;
  final String title;
  final String description;
  final String category;
  final List<String> steps;
  final String illustration;

  FirstAidGuide({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.steps,
    required this.illustration,
  });

  factory FirstAidGuide.fromMap(Map<String, dynamic> map) => FirstAidGuide(
    id: map['id'] as String? ?? '',
    title: map['title'] as String? ?? '',
    description: map['description'] as String? ?? '',
    category: map['category'] as String? ?? '',
    steps: List<String>.from(map['steps'] as List),
    illustration: map['illustration'] as String? ?? '🩹',
  );
}
