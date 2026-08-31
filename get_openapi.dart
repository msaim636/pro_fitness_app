import 'dart:io';
import 'dart:convert';

void main() async {
  String url = 'https://wrehxmpfieccblhpsjxr.supabase.co';
  String key = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndyZWh4bXBmaWVjY2JsaHBzanhyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODc3NTIxNzUsImV4cCI6MjEwMzMyODE3NX0.Ib1TfJAA8ets7hSS_2-Ikz0AcVgxFY74RPFa4sQyfes';

  final client = HttpClient();
  final req = await client.getUrl(Uri.parse(url + '/rest/v1/'));
  req.headers.add('apikey', key);
  req.headers.add('Authorization', 'Bearer ' + key);
  final res = await req.close();
  final body = await res.transform(utf8.decoder).join();
  
  // write to file
  File('openapi.json').writeAsStringSync(body);
}
