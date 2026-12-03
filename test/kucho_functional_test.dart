import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:kucho_flutter/core/services/local_db_helper.dart';
import 'package:kucho_flutter/core/services/offline_sync_service.dart';
import 'package:kucho_flutter/core/theme/app_theme.dart';
import 'package:kucho_flutter/models/models.dart';
import 'package:kucho_flutter/widgets/pagination_bar.dart';
import 'package:kucho_flutter/widgets/status_badge.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalDbHelper.clearAllForTest();
  });

  group('Modelos y GPS', () {
    test('Solicitud.fromJson parsea latitud, longitud y estado', () {
      final sol = Solicitud.fromJson({
        'idSolicitud': 'sol-1',
        'descripcion': 'Fuga de agua',
        'distrito': 'Trujillo',
        'latitud': -8.1116,
        'longitud': -79.0287,
        'estado': 'ABIERTO',
        'precioPactado': 65.0,
        'fechaCreacion': '2026-12-01',
        'idCliente': 'cli-1',
        'nombreCategoria': 'Gasfitería',
      });
      expect(sol.latitud, closeTo(-8.1116, 0.0001));
      expect(sol.longitud, closeTo(-79.0287, 0.0001));
      expect(sol.estado, 'ABIERTO');
      expect(sol.precioPactado, 65.0);
    });

    test('Negociacion.fromJson parsea propuesta y turno', () {
      final neg = Negociacion.fromJson({
        'idNegociacion': 'neg-1',
        'idSolicitud': 'sol-1',
        'idTecnico': 'tec-1',
        'nombreTecnico': 'Juan Perez',
        'precioActual': 90.0,
        'ultimoEnOfertar': 'TECNICO',
        'estado': 'PENDIENTE',
      });
      expect(neg.precioActual, 90.0);
      expect(neg.ultimoEnOfertar, 'TECNICO');
      expect(neg.estado, 'PENDIENTE');
    });
  });

  group('OfflineSyncService (Outbox y Caché)', () {
    test('enqueueSolicitud guarda coordenadas GPS y estado PENDIENTE_SYNC', () async {
      final local = await OfflineSyncService.enqueueSolicitud(
        idCategoria: 'cat-1',
        nombreCategoria: 'Electricidad',
        descripcion: 'Cortocircuito en sala',
        distrito: 'Trujillo',
        referenciaDireccion: 'Av. España 500',
        latitud: -8.112,
        longitud: -79.029,
        precioPactado: 80.0,
      );

      expect(local.estado, 'PENDIENTE_SYNC');
      expect(local.latitud, closeTo(-8.112, 0.0001));
      expect(local.longitud, closeTo(-79.029, 0.0001));

      final pending = await OfflineSyncService.getPendingSolicitudes();
      expect(pending.length, 1);
      expect(pending.first.descripcion, 'Cortocircuito en sala');
      expect(pending.first.latitud, closeTo(-8.112, 0.0001));
    });

    test('enqueueAccion registra acciones offline de Cliente, Técnico y Admin', () async {
      await OfflineSyncService.enqueueAccion(tipo: 'OFERTAR_TECNICO', targetId: 'sol-1', monto: 70);
      await OfflineSyncService.enqueueAccion(tipo: 'ACTUALIZAR_ESTADO_SOLICITUD', targetId: 'sol-1|EN_PROGRESO');
      await OfflineSyncService.enqueueAccion(tipo: 'CANCELAR_SOLICITUD', targetId: 'sol-2');
      await OfflineSyncService.enqueueAccion(
        tipo: 'CREAR_RESENA',
        targetId: jsonEncode({'idSolicitud': 'sol-3', 'puntuacion': 5, 'comentario': 'Muy bueno'}),
      );
      await OfflineSyncService.enqueueAccion(
        tipo: 'ADMIN_CREAR_CATEGORIA',
        targetId: jsonEncode({'nombre': 'Jardinería', 'slug': 'jardineria', 'icono': '🌿'}),
      );

      final list = await OfflineSyncService.getPendingAcciones();
      expect(list.length, 5);
    });

    test('saveCache y readCache persisten y recuperan JSON', () async {
      await OfflineSyncService.saveCache('categorias', '[{"idCategoria":"1","nombre":"Plomería"}]');
      final cached = await OfflineSyncService.readCache('categorias');
      expect(cached, isNotNull);
      expect(cached, contains('Plomería'));
    });
  });

  group('Widgets UI y Modo Oscuro', () {
    testWidgets('StatusBadge muestra PENDIENTE_SYNC en tema oscuro', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark,
          home: const Scaffold(
            body: StatusBadge(status: 'PENDIENTE_SYNC'),
          ),
        ),
      );
      expect(find.byType(StatusBadge), findsOneWidget);
    });

    testWidgets('PaginationBar dispara callbacks de página anterior y siguiente', (tester) async {
      int prevCalls = 0;
      int nextCalls = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PaginationBar(
              currentPage: 1,
              hasNextPage: true,
              isLoading: false,
              onPrevious: () => prevCalls++,
              onNext: () => nextCalls++,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Anterior'));
      await tester.tap(find.text('Siguiente'));
      expect(prevCalls, 1);
      expect(nextCalls, 1);
    });
  });
}
