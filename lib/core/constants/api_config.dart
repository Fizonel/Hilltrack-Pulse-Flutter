/// API Configuration
/// Centralized storage for all API keys and endpoints used in the app
class ApiConfig {
  // ============================================
  // GEMINI AI API (for Medical Assistant chatbot)
  // ============================================
  // Get your API key from: https://makersuite.google.com/app/apikey
  static const String geminiApiKey = 'AIzaSyB1rM8kJN11LJJj9mnwJvlLi0AUckVd0vg';
  // 'AIzaSyBmBiZOrfq0XpErMhGw-NJr1iIhy2XVEZs';

  // ============================================
  // SUPABASE BACKEND (Authentication & Database)
  // ============================================
  // Project URL: Where your Supabase project is hosted
  // This is used to connect to your Supabase instance
  static const String supabaseUrl = 'https://throcwjdcvyqygeselvn.supabase.co';

  // Anon Key: Public key for client-side authentication
  // This is safe to expose in client apps as it respects Row Level Security (RLS)
  // Used for: Authentication, database queries with RLS enforcement
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRocm9jd2pkY3Z5cXlnZXNlbHZuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc0OTg4MzMsImV4cCI6MjA4MzA3NDgzM30.NB6jwlPspblKpwp6P4CVQK41-1rQqUpbByNJFOiZ9qM';

  // For production, consider using flutter_dotenv or environment variables:
  // static String get geminiApiKey => const String.fromEnvironment('GEMINI_API_KEY');
}
