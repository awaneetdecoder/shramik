import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/phone_entry_screen.dart';
import '../screens/auth/otp_screen.dart';
import '../screens/auth/role_select_screen.dart';
import '../screens/worker/worker_dashboard.dart';
import '../screens/worker/worker_profile_setup.dart';
import '../screens/employer/employer_home.dart';
import '../screens/employer/worker_search_screen.dart';
import '../screens/employer/worker_detail_screen.dart';
import '../screens/employer/booking_confirm_screen.dart';
import '../screens/shared/job_detail_screen.dart';

final appRouter = Provider<GoRouter>((ref) {
  final authNotifier = ref.read(authProvider.notifier);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: RouterNotifier(ref),
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final isLoggedIn = authState.isLoggedIn;
      final isLoginRoute = state.matchedLocation.startsWith('/login') ||
          state.matchedLocation.startsWith('/otp') ||
          state.matchedLocation.startsWith('/role-select');

      if (!isLoggedIn && !isLoginRoute) return '/login';
      if (isLoggedIn && isLoginRoute) {
        return authState.role == 'WORKER' ? '/worker-dashboard' : '/employer-home';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (ctx, state) => const PhoneEntryScreen()),
      GoRoute(
        path: '/otp',
        builder: (ctx, state) {
          final extra = state.extra as Map<String, String>;
          return OtpScreen(phone: extra['phone']!, role: extra['role']!);
        },
      ),
      GoRoute(path: '/role-select', builder: (ctx, state) => const RoleSelectScreen()),
      GoRoute(path: '/worker-profile-setup', builder: (ctx, state) => const WorkerProfileSetup()),
      GoRoute(path: '/worker-dashboard', builder: (ctx, state) => const WorkerDashboard()),
      GoRoute(path: '/employer-home', builder: (ctx, state) => const EmployerHome()),
      GoRoute(
        path: '/worker-search',
        builder: (ctx, state) {
          final skill = state.uri.queryParameters['skill'] ?? '';
          return WorkerSearchScreen(skill: skill);
        },
      ),
      GoRoute(
        path: '/worker-detail/:id',
        builder: (ctx, state) {
          final workerId = int.parse(state.pathParameters['id']!);
          return WorkerDetailScreen(workerId: workerId);
        },
      ),
      GoRoute(
        path: '/booking-confirm',
        builder: (ctx, state) {
          final worker = state.extra as Map<String, dynamic>;
          return BookingConfirmScreen(workerData: worker);
        },
      ),
      GoRoute(
        path: '/job-detail/:id',
        builder: (ctx, state) {
          final jobId = int.parse(state.pathParameters['id']!);
          return JobDetailScreen(jobId: jobId);
        },
      ),
    ],
  );
});

// RouterNotifier: tells GoRouter to re-evaluate redirect when auth state changes
// This is the correct way - avoids modifying state during widget build
class RouterNotifier extends ChangeNotifier {
  RouterNotifier(Ref ref) {
    ref.listen(authProvider, (_, __) => notifyListeners());
  }
}
