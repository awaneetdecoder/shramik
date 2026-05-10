import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../utils/app_constants.dart';
import '../models/models.dart';

class AuthState {
  final bool isLoggedIn;
  final int? userId;
  final String? role;
  final String? name;
  final bool isLoading;
  final String? error;

  AuthState({this.isLoggedIn = false, this.userId, this.role, this.name, this.isLoading = false, this.error});

  AuthState copyWith({bool? isLoggedIn, int? userId, String? role, String? name, bool? isLoading, String? error}) => AuthState(
    isLoggedIn: isLoggedIn ?? this.isLoggedIn, userId: userId ?? this.userId,
    role: role ?? this.role, name: name ?? this.name,
    isLoading: isLoading ?? this.isLoading, error: error);
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState()) {
    Future.microtask(() => _loadStoredSession());
  }
  final _api = ApiService();

  Future<void> _loadStoredSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.tokenKey);
    if (token != null && mounted) {
      state = state.copyWith(isLoggedIn: true, userId: prefs.getInt(AppConstants.userIdKey),
        role: prefs.getString(AppConstants.userRoleKey), name: prefs.getString(AppConstants.userNameKey));
    }
  }

  Future<String?> sendOtp(String phone) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _api.sendOtp(phone);
      state = state.copyWith(isLoading: false);
      return result['mockOtp'];
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return null;
    }
  }

  Future<bool> verifyOtp(String phone, String otp, String role) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final auth = await _api.verifyOtp(phone, otp, role);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.tokenKey, auth.token);
      await prefs.setInt(AppConstants.userIdKey, auth.userId);
      await prefs.setString(AppConstants.userRoleKey, auth.role);
      await prefs.setString(AppConstants.userNameKey, auth.name);
      if (mounted) state = state.copyWith(isLoggedIn: true, userId: auth.userId, role: auth.role, name: auth.name, isLoading: false);
      return auth.isNewUser;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) state = AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) => AuthNotifier());
