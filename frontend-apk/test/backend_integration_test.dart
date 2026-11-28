import 'package:flutter_test/flutter_test.dart';
import 'package:zenith_app/services/api_service.dart';
import 'package:zenith_app/services/auth_service.dart';
import 'package:zenith_app/services/fcm_service.dart';
import 'package:zenith_app/services/local_db_service.dart';
import 'package:zenith_app/services/supabase_data_service.dart';
import 'package:zenith_app/services/supabase_service.dart';

void main() {
  test('NammaAuthService safely handles uninitialized Firebase in test env', () async {
    expect(NammaAuthService.currentUser, isNull);
    expect(NammaAuthService.currentUserId, isNull);
    expect(await NammaAuthService.getIdToken(), isNull);
    await NammaAuthService.signOut();
  });

  test('NammaFcmService safely handles missing native plugin in test env', () async {
    final saved = await NammaFcmService.saveTokenToSupabase('dummy-token');
    expect(saved, isFalse);
  });

  test('NammaDataService provides safe CRUD fallbacks without crashing', () async {
    final data = NammaDataService(
      api: ZenithApiService(baseUrl: 'http://127.0.0.1:9'),
      localDb: LocalDbService(),
    );
    expect(await data.fetchProfile(), isNull);
    expect(await data.fetchSchemes(), isA<List<Map<String, dynamic>>>());
    expect(await data.fetchChatHistory(), isA<List<Map<String, dynamic>>>());
    expect(await data.fetchSavedItems(), isA<List<Map<String, dynamic>>>());
    expect(await data.fetchNotifications(), isA<List<Map<String, dynamic>>>());
    expect(NammaSupabaseService.supabasePublishableKey.startsWith('sb_publishable_'), isTrue);
  });
}
