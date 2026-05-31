import '../../core/database/hive_boxes.dart';
import '../../features/profile/models/user_profile.dart';
import '../../features/profile/models/medical_info.dart';
import '../../features/profile/models/emergency_contact.dart';

class UserRepository {
  // User Profile
  UserProfile? getUserProfile() {
    final rawProfile = HiveBoxes.userBox.get('profile');
    if (rawProfile == null) return null;
    return UserProfile.fromMap(Map<dynamic, dynamic>.from(rawProfile as Map));
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    await HiveBoxes.userBox.put('profile', profile.toMap());
  }

  // Medical Info
  MedicalInfo getMedicalInfo() {
    final rawMedical = HiveBoxes.medicalBox.get('medical');
    if (rawMedical == null) {
      return MedicalInfo(
        bloodType: 'Unknown',
        allergies: '',
        medications: '',
        conditions: '',
        notes: '',
      );
    }
    return MedicalInfo.fromMap(Map<dynamic, dynamic>.from(rawMedical as Map));
  }

  Future<void> saveMedicalInfo(MedicalInfo medical) async {
    await HiveBoxes.medicalBox.put('medical', medical.toMap());
  }

  // Emergency Contacts
  List<EmergencyContact> getEmergencyContacts() {
    final List<dynamic>? rawContacts = HiveBoxes.contactsBox.get('contacts') as List<dynamic>?;
    if (rawContacts == null) return [];
    
    return rawContacts
        .map((item) => EmergencyContact.fromMap(Map<dynamic, dynamic>.from(item as Map)))
        .toList();
  }

  Future<void> saveEmergencyContacts(List<EmergencyContact> contacts) async {
    final serialized = contacts.map((contact) => contact.toMap()).toList();
    await HiveBoxes.contactsBox.put('contacts', serialized);
  }

  Future<void> clearAllUserData() async {
    await HiveBoxes.clearAll();
  }
}
