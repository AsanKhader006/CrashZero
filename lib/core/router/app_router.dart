import 'package:go_router/go_router.dart';
import '../../app_shell.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/profile/profile_setup_screen.dart';
import '../../features/sos/sos_countdown_screen.dart';
import '../../features/sos/sos_active_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/search/map_view_screen.dart';
import '../../features/search/service_detail_screen.dart';
import '../../features/guide/checklist_screen.dart';
import '../../features/guide/first_aid_screen.dart';
import '../../features/guide/document_scene_screen.dart';
import '../../features/guide/exchange_info_screen.dart';
import '../../features/profile/medical_info_screen.dart';
import '../../features/profile/emergency_contacts_screen.dart';
import '../../features/profile/settings_screen.dart';
import '../../features/chatbot/chat_screen.dart';

class AppRouter {
  AppRouter._();

  static final router = GoRouter(
    initialLocation: '/splash',
    routes: [
      // Splash
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      // Onboarding
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      // Initial Setup
      GoRoute(
        path: '/profile-setup',
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      // Navigation Shell (Home, Search, Guide, Profile)
      GoRoute(
        path: '/home',
        builder: (context, state) => const AppShell(),
      ),
      // SOS Countdown overlay
      GoRoute(
        path: '/sos-countdown',
        builder: (context, state) => const SosCountdownScreen(),
      ),
      // Active SOS dashboard
      GoRoute(
        path: '/sos-active',
        builder: (context, state) => const SosActiveScreen(),
      ),
      // Emergency search list
      GoRoute(
        path: '/search',
        builder: (context, state) {
          final category = state.uri.queryParameters['category'] ?? 'all';
          final lat = double.tryParse(state.uri.queryParameters['lat'] ?? '') ?? 12.9915;
          final lng = double.tryParse(state.uri.queryParameters['lng'] ?? '') ?? 80.2336;
          return SearchScreen(category: category, lat: lat, lng: lng);
        },
      ),
      // Map view
      GoRoute(
        path: '/map-view',
        builder: (context, state) {
          final lat = double.tryParse(state.uri.queryParameters['lat'] ?? '') ?? 12.9915;
          final lng = double.tryParse(state.uri.queryParameters['lng'] ?? '') ?? 80.2336;
          final category = state.uri.queryParameters['category'] ?? 'all';
          final radius = double.tryParse(state.uri.queryParameters['radius'] ?? '') ?? 10.0;
          return MapViewScreen(lat: lat, lng: lng, category: category, radius: radius);
        },
      ),
      // Detail view
      GoRoute(
        path: '/service-detail',
        builder: (context, state) {
          final id = state.uri.queryParameters['id'] ?? '';
          return ServiceDetailScreen(id: id);
        },
      ),
      // Accident checklists
      GoRoute(
        path: '/checklist',
        builder: (context, state) => const ChecklistScreen(),
      ),
      // Accident photo documentation helper
      GoRoute(
        path: '/document-scene',
        builder: (context, state) => const DocumentSceneScreen(),
      ),
      // Exchange driver details helper
      GoRoute(
        path: '/exchange-info',
        builder: (context, state) => const ExchangeInfoScreen(),
      ),
      // Illustrated guides
      GoRoute(
        path: '/first-aid-detail',
        builder: (context, state) {
          final index = int.tryParse(state.uri.queryParameters['index'] ?? '0') ?? 0;
          return FirstAidScreen(index: index);
        },
      ),
      // Profile menus
      GoRoute(
        path: '/medical-info',
        builder: (context, state) => const MedicalInfoScreen(),
      ),
      GoRoute(
        path: '/emergency-contacts',
        builder: (context, state) => const EmergencyContactsScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      // AI Chatbot
      GoRoute(
        path: '/chatbot',
        builder: (context, state) => const ChatScreen(),
      ),
    ],
  );
}
