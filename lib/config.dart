class AppConfig {
  AppConfig._({required this.baseUrl, this.supabaseUrl, this.supabaseAnonKey});

  static AppConfig instance = AppConfig._(baseUrl: 'http://localhost:3000');

  final String baseUrl; // Fallback custom backend base URL
  final String? supabaseUrl; // If set, backend will use Supabase REST
  final String? supabaseAnonKey;

  bool get isSupabaseConfigured =>
      (supabaseUrl != null && supabaseUrl!.isNotEmpty && supabaseAnonKey != null && supabaseAnonKey!.isNotEmpty);

  static void initialize({
    required String baseUrl,
    String? supabaseUrl,
    String? supabaseAnonKey,
  }) {
    instance = AppConfig._(baseUrl: baseUrl, supabaseUrl: supabaseUrl, supabaseAnonKey: supabaseAnonKey);
  }
}


