/// Public client configuration for the QMath Supabase project.
///
/// A publishable key identifies the app and is safe to bundle in a client.
/// It is not an admin credential. Never add a service_role or secret key here.
abstract final class SupabaseConfig {
  static const url = 'https://snxuiuqbjiykllagyqjw.supabase.co';
  static const publishableKey = 'sb_publishable_f_BqX-iJ11CajPltl2ZaOw_kVzmv0Go';

  // Keep in sync with Authentication → Sign In / Providers → Email in Supabase.
  static const otpLength = 8;
}
