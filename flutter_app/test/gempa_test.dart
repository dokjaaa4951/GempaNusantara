import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:restful_api_lab/main.dart';
import 'package:restful_api_lab/services/api_service.dart' show ApiException;
import 'package:restful_api_lab/services/gempa_service.dart';

void main() {
  test(
    'GET gempa memakai header key dan mengubah waktu berzona ke WIB',
    () async {
      final service = GempaService(
        client: MockClient((request) async {
          expect(request.method, 'GET');
          expect(
            request.url.toString(),
            'https://use.apiindonesia.id/api/v1/gempa/terkini',
          );
          expect(request.headers['x-api-key'], 'kunci-uji');
          return http.Response('''{"data":[{
        "datetime":"2026-07-09T23:12:00Z","location":"Bengkulu",
        "magnitude":"5.2","depth_km":10,"latitude":-4.31,"longitude":101.85,
        "potential_tsunami":false
      }]}''', 200);
        }),
      );
      addTearDown(service.dispose);
      final g = (await service.fetch('kunci-uji')).single;
      expect(g.waktu, '10 Jul 2026 · 06:12:00 WIB');
      expect(g.koordinat, '4.31° LS, 101.85° BT');
      expect(g.potensi, 'Tidak berpotensi tsunami');
    },
  );

  test(
    'Error autentikasi dan respons rusak tidak diganti data contoh',
    () async {
      for (final response in [
        http.Response('rahasia', 401),
        http.Response('{"data":[{}]}', 200),
      ]) {
        final service = GempaService(client: MockClient((_) async => response));
        addTearDown(service.dispose);
        await expectLater(
          service.fetch('rahasia'),
          throwsA(
            isA<ApiException>()
                .having(
                  (e) => e.statusCode,
                  'status',
                  response.statusCode == 401 ? 401 : null,
                )
                .having((e) => e.message, 'pesan', isNot(contains('rahasia'))),
          ),
        );
      }
    },
  );

  testWidgets('Layar ponsel: pencarian wilayah dan detail gempa contoh', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const GempaNusantara());
    await tester.pumpAndSettle();
    expect(find.text('Data contoh'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'AMBON');
    await tester.pumpAndSettle();
    expect(find.text('Riwayat gempa (1)'), findsOneWidget);
    await tester.ensureVisible(find.text('Ambon, Maluku'));
    await tester.tap(find.text('Ambon, Maluku'));
    await tester.pumpAndSettle();
    expect(find.text('3.51° LS, 128.09° BT'), findsOneWidget);
    expect(find.text('Tidak dirasakan'), findsOneWidget);
  });
}
