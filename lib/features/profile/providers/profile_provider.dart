import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/user_repository.dart';
import '../../../data/repositories/service_repository.dart';
import '../models/user_profile.dart';
import '../models/medical_info.dart';
import '../models/emergency_contact.dart';

class ProfileState {
  final UserProfile? profile;
  final MedicalInfo? medicalInfo;
  final List<EmergencyContact> contacts;
  final List<EmergencyServiceWithDistance> bookmarkedServices;
  final bool isLoading;

  ProfileState({
    this.profile,
    this.medicalInfo,
    this.contacts = const [],
    this.bookmarkedServices = const [],
    this.isLoading = false,
  });

  ProfileState copyWith({
    UserProfile? profile,
    MedicalInfo? medicalInfo,
    List<EmergencyContact>? contacts,
    List<EmergencyServiceWithDistance>? bookmarkedServices,
    bool? isLoading,
  }) {
    return ProfileState(
      profile: profile ?? this.profile,
      medicalInfo: medicalInfo ?? this.medicalInfo,
      contacts: contacts ?? this.contacts,
      bookmarkedServices: bookmarkedServices ?? this.bookmarkedServices,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  ProfileNotifier() : super(ProfileState()) {
    loadProfile();
  }

  final _userRepository = UserRepository();
  final _serviceRepository = ServiceRepository();

  void loadProfile() {
    state = state.copyWith(isLoading: true);
    final user = _userRepository.getUserProfile();
    final medical = _userRepository.getMedicalInfo();
    final list = _userRepository.getEmergencyContacts();

    state = state.copyWith(
      profile: user,
      medicalInfo: medical,
      contacts: list,
      isLoading: false,
    );
  }

  Future<void> saveProfile(UserProfile user) async {
    state = state.copyWith(isLoading: true);
    await _userRepository.saveUserProfile(user);
    state = state.copyWith(profile: user, isLoading: false);
  }

  Future<void> saveMedical(MedicalInfo medical) async {
    state = state.copyWith(isLoading: true);
    await _userRepository.saveMedicalInfo(medical);
    state = state.copyWith(medicalInfo: medical, isLoading: false);
  }

  Future<void> saveContacts(List<EmergencyContact> contactList) async {
    state = state.copyWith(isLoading: true);
    await _userRepository.saveEmergencyContacts(contactList);
    state = state.copyWith(contacts: contactList, isLoading: false);
  }

  Future<void> refreshBookmarks(double lat, double lng) async {
    final list = await _serviceRepository.getBookmarkedServices(lat, lng);
    state = state.copyWith(bookmarkedServices: list);
  }

  Future<void> toggleBookmark(String serviceId, double lat, double lng) async {
    await _serviceRepository.toggleBookmark(serviceId);
    await refreshBookmarks(lat, lng);
  }
}

final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  return ProfileNotifier();
});
