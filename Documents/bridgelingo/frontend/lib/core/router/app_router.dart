import 'package:bridgelingo/core/presentation/main_scaffold.dart';
import 'package:bridgelingo/features/auth/data/auth_repository.dart';
import 'package:bridgelingo/features/auth/presentation/login_screen.dart';
import 'package:bridgelingo/features/auth/presentation/register_screen.dart';
import 'package:bridgelingo/features/auth/presentation/forgot_password_screen.dart';
import 'package:bridgelingo/features/auth/presentation/reset_password_screen.dart';
import 'package:bridgelingo/features/auth/presentation/welcome_screen.dart';
import 'package:bridgelingo/features/dashboard/dashboard_screen.dart';
import 'package:bridgelingo/features/lesson/lesson_list_screen.dart';
import 'package:bridgelingo/features/lesson/lesson_player_screen.dart';
import 'package:bridgelingo/features/dashboard/challenge_player_screen.dart';
import 'package:bridgelingo/features/dashboard/challenges_screen.dart';
import 'package:bridgelingo/features/dashboard/chat_screen.dart';
import 'package:bridgelingo/features/dashboard/edit_profile_screen.dart';
import 'package:bridgelingo/features/dashboard/profile_screen.dart';
import 'package:bridgelingo/features/settings/language_preferences_screen.dart';
import 'package:bridgelingo/features/settings/help_support_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isAuthRoute = state.matchedLocation == '/' ||
          state.matchedLocation == '/login' ||
          state.matchedLocation == '/register' ||
          state.matchedLocation == '/forgot-password' ||
          state.matchedLocation == '/reset-password';

      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && isAuthRoute) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const DashboardScreen(),
                routes: [
                  GoRoute(
                    path: 'course/:courseId',
                    builder: (context, state) {
                      final courseId = state.pathParameters['courseId']!;
                      final title = state.extra as String? ?? 'Lessons';
                      return LessonListScreen(courseId: courseId, courseTitle: title);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/challenges',
                builder: (context, state) => const ChallengesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/chat',
                builder: (context, state) => const ChatScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) => const EditProfileScreen(),
                  ),
                  GoRoute(
                    path: 'settings',
                    builder: (context, state) => const LanguagePreferencesScreen(),
                  ),
                  GoRoute(
                    path: 'help',
                    builder: (context, state) => const HelpSupportScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/lesson/:id',
        builder: (context, state) {
          final lessonId = state.pathParameters['id']!;
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return LessonPlayerScreen(
            lessonId: lessonId,
            courseId: extra['courseId'] ?? '',
            isLastLesson: extra['isLastLesson'] ?? false,
          );
        },
      ),
      GoRoute(
        path: '/challenge/play/:level',
        builder: (context, state) {
          final level = int.parse(state.pathParameters['level']!);
          return ChallengePlayerScreen(level: level);
        },
      ),
    ],
  );
});