import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/services/supabase_service.dart';
import '../models/profile_model.dart';

class AuthRepository {
  ProfileModel? _currentDemoUser;

  ProfileModel? get currentDemoUser => _currentDemoUser;

  Future<ProfileModel?> getCurrentProfile() async {
    try {
      if (SupabaseService.isInitialized) {
        final user = SupabaseService.client.auth.currentUser;
        if (user == null) return null;

        final response = await SupabaseService.client
            .from('profiles')
            .select()
            .eq('id', user.id)
            .maybeSingle();

        if (response != null) {
          return ProfileModel.fromJson(response);
        }
      }
      return _currentDemoUser;
    } catch (e) {
      debugPrint('Error getting profile: $e');
      return _currentDemoUser;
    }
  }

  Future<ProfileModel> login({required String email, required String password}) async {
    if (SupabaseService.isInitialized) {
      try {
        final response = await SupabaseService.client.auth.signInWithPassword(
          email: email,
          password: password,
        );
        final user = response.user;
        if (user != null) {
          final profileData = await SupabaseService.client
              .from('profiles')
              .select()
              .eq('id', user.id)
              .maybeSingle();

          if (profileData != null) {
            final profile = ProfileModel.fromJson(profileData);
            _currentDemoUser = profile;
            return profile;
          } else {
            // Profile missing in profiles table, create default
            String role = 'customer';
            if (email.contains('farmer')) role = 'farmer';
            if (email.contains('admin')) role = 'admin';

            final profileMap = {
              'id': user.id,
              'email': email,
              'full_name': user.userMetadata?['full_name'] ?? email.split('@').first,
              'role': role,
              'created_at': DateTime.now().toIso8601String(),
            };

            try {
              await SupabaseService.client.from('profiles').insert(profileMap);
            } catch (_) {}

            final profile = ProfileModel.fromJson(profileMap);
            _currentDemoUser = profile;
            return profile;
          }
        }
      } on AuthException catch (_) {
        // Auto-register demo accounts on live Supabase if they don't exist yet
        if (email == 'customer@freshfarm.com' || email == 'farmer@freshfarm.com' || email == 'admin@freshfarm.com') {
          try {
            return await register(
              email: email,
              password: password,
              fullName: email.contains('farmer') ? 'John Appleseed (Farmer)' : (email.contains('admin') ? 'FreshFarm Administrator' : 'Demo Customer'),
              role: email.contains('farmer') ? 'farmer' : (email.contains('admin') ? 'admin' : 'customer'),
            );
          } catch (_) {}
        }
        rethrow;
      }
    }

    // Local Demo Fallback Mode
    String role = 'customer';
    String name = 'Demo User';
    if (email.contains('farmer')) {
      role = 'farmer';
      name = 'John Appleseed (Farmer)';
    } else if (email.contains('admin')) {
      role = 'admin';
      name = 'FreshFarm Administrator';
    }

    _currentDemoUser = ProfileModel(
      id: 'demo-user-${DateTime.now().millisecondsSinceEpoch}',
      email: email,
      fullName: name,
      role: role,
      avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=200&q=80',
      phone: '+1 555-0199',
      createdAt: DateTime.now(),
    );

    return _currentDemoUser!;
  }

  Future<ProfileModel> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    if (SupabaseService.isInitialized) {
      final response = await SupabaseService.client.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName,
          'role': role,
        },
      );

      final user = response.user;
      if (user != null) {
        final profileMap = {
          'id': user.id,
          'email': email,
          'full_name': fullName,
          'role': role,
          'created_at': DateTime.now().toIso8601String(),
        };

        try {
          await SupabaseService.client.from('profiles').insert(profileMap);
        } catch (_) {}

        final profile = ProfileModel.fromJson(profileMap);
        _currentDemoUser = profile;
        return profile;
      }
    }

    _currentDemoUser = ProfileModel(
      id: 'demo-user-${DateTime.now().millisecondsSinceEpoch}',
      email: email,
      fullName: fullName,
      role: role,
      createdAt: DateTime.now(),
    );

    return _currentDemoUser!;
  }

  Future<void> logout() async {
    if (SupabaseService.isInitialized) {
      try {
        await SupabaseService.client.auth.signOut();
      } catch (_) {}
    }
    _currentDemoUser = null;
  }

  Future<void> resetPassword(String email) async {
    if (SupabaseService.isInitialized) {
      await SupabaseService.client.auth.resetPasswordForEmail(email);
    }
  }

  Future<ProfileModel> updateProfile(ProfileModel updatedProfile) async {
    if (SupabaseService.isInitialized) {
      try {
        await SupabaseService.client.from('profiles').update({
          'full_name': updatedProfile.fullName,
          'phone': updatedProfile.phone,
          'avatar_url': updatedProfile.avatarUrl,
        }).eq('id', updatedProfile.id);
      } catch (_) {}
    }
    _currentDemoUser = updatedProfile;
    return updatedProfile;
  }
}
