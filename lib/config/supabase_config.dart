/// Supabase REST Data API configuration for Susmitha's Homoeo Clinic.
///
/// Uses Supabase's modern publishable API key (`sb_publishable_...`).
/// Per Supabase docs, publishable keys are passed via the `apikey` HTTP header
/// (not `Authorization: Bearer`), and access is strictly controlled by RLS.
class SupabaseConfig {
  SupabaseConfig._();

  static const String restBaseUrl =
      'https://tybhitkjvcjslcfdevzz.supabase.co/rest/v1';

  static const String publishableKey =
      'sb_publishable_tCwS4Pnqt7h5rl5GmG6AZA_cPfAgwx1';

  static Map<String, String> get readHeaders => const {
        'apikey': publishableKey,
        'Accept': 'application/json',
      };

  static Map<String, String> get writeHeaders => const {
        'apikey': publishableKey,
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        // return=minimal keeps patient appointments & contact messages private
        // without requiring a public SELECT RLS policy for anonymous visitors.
        'Prefer': 'return=minimal',
      };
}
