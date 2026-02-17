class Env {
  static const url = String.fromEnvironment('SUPABASE_URL', defaultValue: 'https://ahtchoieftnxixrmnbhw.supabase.co');
  static const anon =
      String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFodGNob2llZnRueGl4cm1uYmh3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIxMDEwNDksImV4cCI6MjA3NzY3NzA0OX0.6bsx3QexS4-TJeE2DwEM0kNMKEEVykSC2gw5LCmfPZk');
  static const adminEmail =
      String.fromEnvironment('SUPABASE_ADMIN_EMAIL', defaultValue: 'samarthr22@gmail.com');
}
