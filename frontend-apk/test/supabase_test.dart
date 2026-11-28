import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zenith_app/services/supabase_service.dart';

void main() {
  test('NammaSupabaseService uses publishable key only and handles safe test',
      () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});

    expect(
      NammaSupabaseService.supabaseUrl,
      'https://vyhiyloqkzoxputwtdcg.supabase.co',
    );
    expect(
      NammaSupabaseService.supabasePublishableKey.startsWith('sb_publishable_'),
      isTrue,
    );
    expect(
      NammaSupabaseService.supabasePublishableKey.contains('sb_secret_'),
      isFalse,
    );

    final initialized = await NammaSupabaseService.initialize();
    expect(initialized, isTrue);

    final result = await NammaSupabaseService.testConnection();
    expect(result['initialized'], isTrue);
    expect(result.containsKey('ok'), isTrue);
    expect(result.containsKey('message'), isTrue);
  });
}
