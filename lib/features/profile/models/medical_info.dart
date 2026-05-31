class MedicalInfo {
  final String bloodType;
  final String allergies;
  final String medications;
  final String conditions;
  final String notes;

  MedicalInfo({
    required this.bloodType,
    required this.allergies,
    required this.medications,
    required this.conditions,
    required this.notes,
  });

  Map<String, dynamic> toMap() => {
    'bloodType': bloodType,
    'allergies': allergies,
    'medications': medications,
    'conditions': conditions,
    'notes': notes,
  };

  factory MedicalInfo.fromMap(Map<dynamic, dynamic> map) => MedicalInfo(
    bloodType: map['bloodType'] as String? ?? 'Unknown',
    allergies: map['allergies'] as String? ?? '',
    medications: map['medications'] as String? ?? '',
    conditions: map['conditions'] as String? ?? '',
    notes: map['notes'] as String? ?? '',
  );
}
