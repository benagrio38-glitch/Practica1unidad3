// Genera las capturas del README con las fuentes reales.
//   flutter test tool/capturas_test.dart --update-goldens
// Las imágenes quedan en evidencia/.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_venta_dolores/datos/base_datos.dart';
import 'package:punto_venta_dolores/datos/repositorio_productos.dart';
import 'package:punto_venta_dolores/datos/repositorio_ventas.dart';
import 'package:punto_venta_dolores/presentacion/caja_viewmodel.dart';
import 'package:punto_venta_dolores/presentacion/pantalla_caja.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<void> _cargarFuentes() async {
  final dir = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  ByteData leer(String f) => ByteData.view(File(f).readAsBytesSync().buffer);
  final roboto = FontLoader('Roboto');
  for (final f in ['regular', 'medium', 'bold', 'light']) {
    roboto.addFont(Future.value(leer('$dir/roboto-$f.ttf')));
  }
  await roboto.load();
  await (FontLoader('MaterialIcons')
        ..addFont(Future.value(leer('$dir/materialicons-regular.otf'))))
      .load();
  // Emojis de Windows
  await (FontLoader('Emoji')..addFont(Future.value(leer('C:/Windows/Fonts/seguiemj.ttf')))).load();
}

Widget _app(Widget pantalla, Color color) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: color, fontFamily: 'Roboto', fontFamilyFallback: const ['Emoji']),
      home: pantalla,
    );

Future<void> _abrir(WidgetTester t, Widget pantalla, Color color) async {
  t.view.physicalSize = const Size(824, 1830);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(_app(pantalla, color));
  await _esperar(t);
}

Future<void> _esperar(WidgetTester t) async {
  for (var i = 0; i < 5; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await t.pump(const Duration(milliseconds: 300));
  }
}

Future<void> _foto(String nombre) =>
    expectLater(find.byType(MaterialApp), matchesGoldenFile('../evidencia/$nombre.png'));

void main() {
  setUpAll(_cargarFuentes);

  testWidgets('caja', (t) async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    late CajaViewModel vm;
    await t.runAsync(() async {
      final db = await BaseDatos.abrir(ruta: inMemoryDatabasePath);
      final p = RepositorioProductos(db);
      await p.sembrarEjemplos();
      vm = CajaViewModel(p, RepositorioVentas(db));
    });
    await _abrir(t, PantallaCaja(vm: vm), Colors.teal);
    await _foto('01_catalogo');
    vm.agregar(vm.catalogo[0]);
    vm.agregar(vm.catalogo[0]);
    vm.agregar(vm.catalogo[1]);
    await t.enterText(find.byType(TextField).last, '1');
    await t.tap(find.text('Cobrar'));
    await _esperar(t);
    await _foto('02_pago_insuficiente');
    await t.enterText(find.byType(TextField).last, '2000');
    await t.tap(find.text('Cobrar'));
    await _esperar(t);
    await _foto('03_cobrado');
  });
}
