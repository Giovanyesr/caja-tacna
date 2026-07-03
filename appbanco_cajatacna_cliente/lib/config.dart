class AppConfig {
  static String get supabaseUrl =>
      const String.fromEnvironment('SUPABASE_URL',
          defaultValue: 'https://nvzaykkcnhyyxqxzryhg.supabase.co');

  static String get supabaseAnonKey =>
      const String.fromEnvironment('SUPABASE_ANON_KEY',
          defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im52emF5a2tjbmh5eXhxeHpyeWhnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzk5OTUxMjIsImV4cCI6MjA5NTU3MTEyMn0.4L_zTZswWIpRL0BqfWjpW2KjhaPF35aCde6zYm5rSrk');
}
