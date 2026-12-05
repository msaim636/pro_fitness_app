import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';

const String supabaseUrl = 'https://wrehxmpfieccblhpsjxr.supabase.co';
const String supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndyZWh4bXBmaWVjY2JsaHBzanhyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODc3NTIxNzUsImV4cCI6MjEwMzMyODE3NX0.Ib1TfJAA8ets7hSS_2-Ikz0AcVgxFY74RPFa4sQyfes';

void main() async {
  final supabase = SupabaseClient(supabaseUrl, supabaseAnonKey);
  try {
    final response = await supabase.from('staff').select('*').limit(5);
    print('SUCCESS: $response');
  } catch (e) {
    print('ERROR: $e');
  }
  exit(0);
}
