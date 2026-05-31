class EmergencyContact {
  final String id;
  final String name;
  final String phone;
  final String relation;

  EmergencyContact({
    required this.id,
    required this.name,
    required this.phone,
    required this.relation,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'phone': phone,
    'relation': relation,
  };

  factory EmergencyContact.fromMap(Map<dynamic, dynamic> map) => EmergencyContact(
    id: map['id'] as String? ?? '',
    name: map['name'] as String? ?? '',
    phone: map['phone'] as String? ?? '',
    relation: map['relation'] as String? ?? '',
  );
}
