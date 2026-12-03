# Punto de Venta

Práctica 1 de la unidad 3: ejercicio guiado de TDD con base de datos local (SQLite), con Flutter.

- Alumno: Oscar Manuel Ayala Ortiz
- N.C. 1225100784, grupo GTID244
- Materia: Desarrollo de Aplicaciones Móviles
- Docente: Anastacio Rodríguez García

## Qué es

Es una caja para un negocio de Dolores: se buscan productos, se agregan al carrito, se cobra y el inventario se descuenta solo. El dinero se guarda en centavos enteros para que no haya errores de redondeo, y el cobro es una transacción: o se guarda todo o no se guarda nada.

## Cómo se hizo

El código y las pruebas siguen las rondas del manual. La lógica está separada de las pantallas, por eso se prueba sin teléfono.

## Rondas

| Ronda | Tema del manual |
|---|---|
| 0 | Preparar el taller |
| 1 | El dinero: la regla de oro |
| 2 | El Producto |
| 3 | El Carrito (el corazón del negocio) |
| 4 | Base de datos local (SQLite) |
| 5 | Cobrar: la transacción |
| 6 | ViewModel y pantalla |

## Cambios y decisiones

- Agregué los retos del manual: `aplicarDescuento` en el carrito y las pruebas de `.5`, `-250`, `bajoInventario` y producto agotado.
- `BaseDatos.abrir` usa `singleInstance: ruta == null`, porque si no las pruebas compartían la misma base en memoria.
- SQLite (`sqflite`) no corre en web; la app es para Android.

## Rojo y verde

El código ya estaba terminado, así que el rojo se provocó cambiando temporalmente una línea, que se indica en cada ronda. Después se regresó la línea original y se volvió a correr el archivo.

### dominio_test.dart

**Cambio para provocar el fallo** en `carrito.dart`: `if (actual + cantidad > p.existencias) {` se cambió por `if (actual + cantidad >= p.existencias) {`.

**ROJO** – La prueba falla

![Rojo](evidencia/tdd/r1_rojo.png)

**VERDE** – Se revierte el cambio y las pruebas pasan

![Verde](evidencia/tdd/r1_verde.png)

### datos_test.dart

**Cambio para provocar el fallo** en `repositorio_ventas.dart`: `existencias = existencias - ?` se cambió por `existencias = existencias + ?`.

**ROJO** – La prueba falla

![Rojo](evidencia/tdd/r2_rojo.png)

**VERDE** – Se revierte el cambio y las pruebas pasan

![Verde](evidencia/tdd/r2_verde.png)

## Carpetas

```
lib/datos/base_datos.dart
lib/datos/repositorio_productos.dart
lib/datos/repositorio_ventas.dart
lib/dominio/carrito.dart
lib/dominio/dinero.dart
lib/dominio/excepciones.dart
lib/dominio/producto.dart
lib/dominio/venta.dart
lib/main.dart
lib/presentacion/caja_viewmodel.dart
lib/presentacion/pantalla_caja.dart
test/datos_test.dart
test/dominio_test.dart
tool/capturas_test.dart
```

## Cómo correrlo

```
flutter pub get
flutter test
flutter run
```

## Pruebas

`flutter analyze` no marca problemas y `flutter test` pasa las {tot} pruebas:

![flutter test](evidencia/flutter_test.png)

## Capturas

Se generaron con `flutter test tool/capturas_test.dart --update-goldens`, que dibuja las pantallas reales de la app con datos de prueba; no son de un teléfono.

| Catálogo | Pago insuficiente | Venta cobrada: cambio e inventario descontado |
|---|---|---|
| ![Catálogo](evidencia/01_catalogo.png) | ![Pago insuficiente](evidencia/02_pago_insuficiente.png) | ![Venta cobrada: cambio e inventario descontado](evidencia/03_cobrado.png) |
