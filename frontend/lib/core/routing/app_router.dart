import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/auth/presentation/screens/otp_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/livestock/presentation/screens/livestock_screen.dart';
import '../../features/livestock/presentation/screens/add_livestock_screen.dart';
import '../../features/livestock/presentation/screens/livestock_detail_screen.dart';
import '../../features/cases/presentation/screens/cases_screen.dart';
import '../../features/cases/presentation/screens/report_case_screen.dart';
import '../../features/cases/presentation/screens/case_detail_screen.dart';
import '../../features/community/presentation/screens/community_screen.dart';
import '../../features/market/presentation/screens/market_screen.dart';
import '../../features/weather/presentation/screens/weather_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/more/presentation/screens/more_screen.dart';
import '../../shared/presentation/widgets/main_navigation.dart';
import '../providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  
  return GoRouter(
    initialLocation: authState.when(
      data: (user) => user != null ? '/home' : '/login',
      loading: () => '/login',
      error: (_, __) => '/login',
    ),
    redirect: (context, state) {
      final isAuthenticated = authState.when(
        data: (user) => user != null,
        loading: () => false,
        error: (_, __) => false,
      );
      
      final isAuthRoute = state.uri.path.startsWith('/auth') || 
                         state.uri.path == '/login' || 
                         state.uri.path == '/signup' ||
                         state.uri.path == '/otp';
      
      if (!isAuthenticated && !isAuthRoute) {
        return '/login';
      }
      
      if (isAuthenticated && isAuthRoute) {
        return '/home';
      }
      
      return null;
    },
    routes: [
      // Authentication Routes
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/otp',
        name: 'otp',
        builder: (context, state) {
          final phoneNumber = state.uri.queryParameters['phone'] ?? '';
          return OTPScreen(phoneNumber: phoneNumber);
        },
      ),
      
          // Main App Routes with Bottom Navigation
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainNavigation(navigationShell: navigationShell);
        },
        branches: [
          // Home Branch
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                name: 'home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          
          // Weather Branch
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/weather',
                name: 'weather',
                builder: (context, state) => const WeatherScreen(),
              ),
            ],
          ),
          
          // Report Cases Branch
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cases',
                name: 'cases',
                builder: (context, state) => const CasesScreen(),
                routes: [
                  GoRoute(
                    path: 'report',
                    name: 'report-case',
                    builder: (context, state) => const ReportCaseScreen(),
                  ),
                  GoRoute(
                    path: ':id',
                    name: 'case-detail',
                    builder: (context, state) {
                      final id = int.parse(state.pathParameters['id']!);
                      return CaseDetailScreen(caseId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          
          // Livestock Branch
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/livestock',
                name: 'livestock',
                builder: (context, state) => const LivestockScreen(),
                routes: [
                  GoRoute(
                    path: 'add',
                    name: 'add-livestock',
                    builder: (context, state) => const AddLivestockScreen(),
                  ),
                  GoRoute(
                    path: ':id',
                    name: 'livestock-detail',
                    builder: (context, state) {
                      final id = int.parse(state.pathParameters['id']!);
                      return LivestockDetailScreen(livestockId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          
          // Community Branch
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/community',
                name: 'community',
                builder: (context, state) => const CommunityScreen(),
                routes: [
                  // Community sub-routes will be handled within CommunityScreen
                ],
              ),
            ],
          ),
          
          // More Branch (combines Market, Livestock, Profile)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                name: 'more',
                builder: (context, state) => const MoreScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
