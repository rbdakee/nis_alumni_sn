import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'main_shell.dart';
import '../core/providers/auth_provider.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/change_password_screen.dart';
import '../features/feed/screens/feed_screen.dart';
import '../features/search/screens/search_screen.dart';
import '../features/contacts/screens/contacts_screen.dart';
import '../features/donations/screens/donations_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/profile/screens/edit_profile_screen.dart';
import '../features/profile/screens/alumni_profile_screen.dart';
import '../features/contacts/screens/create_contact_screen.dart';
import '../features/donations/screens/campaign_detail_screen.dart';
import '../features/donations/screens/create_campaign_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final goRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login',
    redirect: (context, state) {
      final isLoggedIn = authState.isLoggedIn;
      final mustChangePassword = authState.mustChangePassword;
      final currentPath = state.matchedLocation;

      final isAuthRoute =
          currentPath == '/login' || currentPath == '/change-password';

      // Not logged in — force to login
      if (!isLoggedIn) {
        return currentPath == '/login' ? null : '/login';
      }

      // Logged in but must change password
      if (mustChangePassword) {
        return currentPath == '/change-password' ? null : '/change-password';
      }

      // Logged in, no password change needed, but on auth route — go to feed
      if (isAuthRoute) {
        return '/feed';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/change-password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/profile/edit',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/profile/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => AlumniProfileScreen(
          userId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/contacts/create',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => CreateContactScreen(
          toUserId: state.uri.queryParameters['to_user_id'] != null
              ? int.parse(state.uri.queryParameters['to_user_id']!)
              : null,
          toUserName: state.uri.queryParameters['name'],
        ),
      ),
      GoRoute(
        path: '/donations/campaign/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => CampaignDetailScreen(
          campaignId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/donations/create',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CreateCampaignScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/feed',
                builder: (context, state) => const FeedScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/contacts',
                builder: (context, state) => const ContactsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/donations',
                builder: (context, state) => const DonationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
