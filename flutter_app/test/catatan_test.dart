import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:restful_api_lab/screens/catatan_screen.dart';
import 'package:restful_api_lab/services/api_service.dart';

void main() {
  testWidgets(
    'CRUD catatan tersimpan setelah GET dan tidak menyentuh post lab',
    (tester) async {
      final records = <Map<String, dynamic>>[
        {'id': '1', 'title': 'Praktikum', 'body': 'Post lab'},
      ];
      final calls = <String>[];
      var rejectUpdate = true;
      final api = ApiService(
        initialSource: MockApiSource.inready,
        useBackgroundIsolate: false,
        client: MockClient((request) async {
          expect(request.headers.containsKey('x-api-key'), isFalse);
          calls.add('${request.method} ${request.url.path}');
          switch (request.method) {
            case 'GET':
              return http.Response(jsonEncode(records), 200);
            case 'POST':
              records.add({
                ...jsonDecode(request.body) as Map<String, dynamic>,
                'id': '8',
              });
              return http.Response(jsonEncode(records.last), 201);
            case 'PUT':
              if (rejectUpdate) return http.Response('Server error', 500);
              records.last = jsonDecode(request.body);
              return http.Response(request.body, 200);
            case 'DELETE':
              records.removeLast();
              return http.Response('', 204);
            default:
              throw StateError(request.method);
          }
        }),
      );
      addTearDown(api.dispose);
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: CatatanScreen(
            events: const [
              'Contoh · Pacitan, Jawa Timur · M 5.4 · 2 Jul 2026 · 04:13:21',
            ],
            api: api,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Post lab'), findsNothing);
      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap(find.text('Tambah catatan'));
      expect(find.text('Isi catatan tidak boleh kosong.'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Simulasi');
      await tap(find.text('Tambah catatan'));
      expect(find.text('POST /Agil · HTTP 201'), findsOneWidget);
      await tap(find.byTooltip('Muat ulang catatan'));
      expect(find.text('Simulasi'), findsOneWidget);
      await tap(find.byTooltip('Edit catatan'));
      await tester.enterText(find.byType(TextField), 'Revisi');
      await tap(find.text('Simpan perubahan'));
      expect(find.text('PUT /Agil/8 · HTTP 500'), findsOneWidget);
      expect(find.text('Revisi'), findsOneWidget);
      expect(find.text('Simulasi'), findsOneWidget);
      rejectUpdate = false;
      await tap(find.text('Simpan perubahan'));
      expect(find.text('Simulasi'), findsNothing);
      expect(find.text('Revisi'), findsOneWidget);
      await tap(find.byTooltip('Hapus catatan'));
      await tap(find.text('Batal'));
      await tap(find.byTooltip('Hapus catatan'));
      await tap(find.text('Hapus'));
      expect(find.text('Belum ada catatan gempa.'), findsOneWidget);
      expect(records.single['id'], '1');
      expect(calls, [
        'GET /Agil',
        'POST /Agil',
        'GET /Agil',
        'PUT /Agil/8',
        'PUT /Agil/8',
        'DELETE /Agil/8',
      ]);
    },
  );
}
