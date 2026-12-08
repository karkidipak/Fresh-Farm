import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/profile_model.dart';
import '../repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository());

class AuthState {
  final ProfileModel? user;
  final bool isLoading;
  final String? errorMessage;

  AuthState({
    this.user,
    this.isLoading = false,
    this.errorMessage,
  });

  bool get isAuthenticated => user != null;
  bool get isFarmer => user?.role == 'farmer';
  bool get isCustomer => user?.role == 'customer';
  bool get isAdmin => user?.role == 'admin';

  AuthState copyWith({
    ProfileModel? user,
    bool? isLoading,
    String? errorMessage,
    bool clearUser = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(AuthState()) {
    checkCurrentSession();
  }

  Future<void> checkCurrentSession() async {
    state = state.copyWith(isLoading: true);
    final profile = await _repository.getCurrentProfile();
    state = state.copyWith(user: profile, isLoading: false);
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await _repository.login(email: email, password: password);
      state = state.copyWith(user: user, isLoading: false);
      return true;
    } catch (e) {
      String msg = 'Invalid credentials or connection error.';
      if (e is AuthException) {
        if (e.message.contains('Invalid login credentials')) {
          msg = 'Invalid email or password. If you do not have an account yet, please tap "Sign Up" below.';
        } else if (e.message.contains('Email not confirmed')) {
          msg = 'Please confirm your email address before logging in.';
        } else {
          msg = e.message;
        }
      }
      state = state.copyWith(isLoading: false, errorMessage: msg);
      return false;
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await _repository.register(
        email: email,
        password: password,
        fullName: fullName,
        role: role,
      );
      state = state.copyWith(user: user, isLoading: false);
      return true;
    } catch (e) {
      String msg = 'Registration failed. Please try again.';
      if (e is AuthException) {
        msg = e.message;
      }
      state = state.copyWith(isLoading: false, errorMessage: msg);
      return false;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    state = AuthState();
  }

  Future<void> resetPassword(String email) async {
    await _repository.resetPassword(email);
  }

  Future<void> updateProfile(ProfileModel updated) async {
    final result = await _repository.updateProfile(updated);
    state = state.copyWith(user: result);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository);
});
