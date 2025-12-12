import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService extends GetxService {
  late final SupabaseClient client;

  SupabaseService() {
    client = Supabase.instance.client;
    print('SupabaseService initialized'); // Debug log
    print('Current user: ${client.auth.currentUser?.id}'); // Debug log
  }

  // Get current user
  User? get currentUser => client.auth.currentUser;

  // Get current session
  Session? get currentSession => client.auth.currentSession;

  // Check if user is logged in
  bool get isLoggedIn => currentUser != null;

  // Sign up with email and password
  Future<AuthResponse> signUp(
    String email,
    String password, {
    Map<String, dynamic>? data,
  }) async {
    try {
      print('Signing up user: $email'); // Debug log

      final response = await client.auth.signUp(
        email: email,
        password: password,
        data: data,
      );

      print('Sign up successful: ${response.user?.id}'); // Debug log

      return response;
    } catch (e) {
      print('Sign up error: $e'); // Debug log
      rethrow;
    }
  }

  // Sign in with email and password
  Future<AuthResponse> signIn(String email, String password) async {
    try {
      print('Signing in user: $email'); // Debug log

      final response = await client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      print('Sign in successful: ${response.user?.id}'); // Debug log

      return response;
    } catch (e) {
      print('Sign in error: $e'); // Debug log
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      print('Signing out user'); // Debug log
      await client.auth.signOut();
      print('Sign out successful'); // Debug log
    } catch (e) {
      print('Sign out error: $e'); // Debug log
      rethrow;
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      print('Resetting password for: $email'); // Debug log
      await client.auth.resetPasswordForEmail(email);
      print('Password reset email sent'); // Debug log
    } catch (e) {
      print('Reset password error: $e'); // Debug log
      rethrow;
    }
  }

  // Update user data
  Future<UserResponse> updateUser({
    String? email,
    String? password,
    Map<String, dynamic>? data,
  }) async {
    try {
      print('Updating user'); // Debug log

      final response = await client.auth.updateUser(
        UserAttributes(email: email, password: password, data: data),
      );

      print('User updated successfully'); // Debug log

      return response;
    } catch (e) {
      print('Update user error: $e'); // Debug log
      rethrow;
    }
  }

  // Listen to auth state changes
  Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  // Get user profile
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final response = await client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      return response;
    } catch (e) {
      print('Get user profile error: $e');
      return null;
    }
  }

  // Get user company
  Future<Map<String, dynamic>?> getUserCompany(String userId) async {
    try {
      final response = await client
          .from('company_users')
          .select('*, companies(*)')
          .eq('user_id', userId)
          .maybeSingle();

      return response;
    } catch (e) {
      print('Get user company error: $e');
      return null;
    }
  }
}
