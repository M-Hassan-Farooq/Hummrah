import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

/// Thin wrapper around [Supabase.instance.client] with configuration checks
/// and common auth/storage helpers.
class SupabaseService {
  SupabaseService._();

  static bool get isConfigured =>
      SupabaseConfig.url.isNotEmpty &&
      !SupabaseConfig.url.contains('YOUR_PROJECT_REF') &&
      SupabaseConfig.anonKey.isNotEmpty &&
      !SupabaseConfig.anonKey.contains('YOUR_ANON_PUBLIC_KEY');

  static SupabaseClient get client => Supabase.instance.client;

  static User? get currentAuthUser =>
      isConfigured ? client.auth.currentUser : null;

  static String get currentUserRole =>
      (currentAuthUser?.userMetadata?['role'] as String?) ?? 'passenger';

  static bool get needsEmailConfirmation =>
      currentAuthUser != null && currentAuthUser!.emailConfirmedAt == null;

  static String? get currentUserLicensePath {
    final value = currentAuthUser?.userMetadata?['license_path'];
    return value is String && value.isNotEmpty ? value : null;
  }

  static Future<void> resendSignupConfirmation(String email) async {
    await client.auth.resend(type: OtpType.signup, email: email);
  }

  static Future<void> saveCurrentUserLicense(String storagePath) async {
    await client.auth.updateUser(
      UserAttributes(data: {'license_path': storagePath}),
    );
  }

  static Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) {
    return client.auth.signInWithPassword(email: email, password: password);
  }

  static Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    Map<String, dynamic>? data,
  }) {
    return client.auth.signUp(
      email: email,
      password: password,
      data: data,
    );
  }

  static Future<void> signOut() => client.auth.signOut();

  /// Uploads a local file to [bucket] at [storagePath] and returns its public URL.
  static Future<String> uploadPublicFile({
    required String bucket,
    required String storagePath,
    required String localPath,
  }) async {
    final file = File(localPath);
    await client.storage.from(bucket).upload(
          storagePath,
          file,
          fileOptions: const FileOptions(upsert: true),
        );
    return client.storage.from(bucket).getPublicUrl(storagePath);
  }

  /// Uploads a local file to a private [bucket] and returns the storage path.
  static Future<String> uploadPrivateFile({
    required String bucket,
    required String storagePath,
    required String localPath,
  }) async {
    final file = File(localPath);
    await client.storage.from(bucket).upload(
          storagePath,
          file,
          fileOptions: const FileOptions(upsert: true),
        );
    return storagePath;
  }
}
