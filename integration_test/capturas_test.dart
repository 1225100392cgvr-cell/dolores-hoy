import 'package:dolores_hoy/datos/config_claves.dart';
import 'package:dolores_hoy/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:integration_test/integration_test.dart';

import '../test/ayudas.dart';

/// Recorre el tablero en el emulador con un servidor falso (las 5 APIs simuladas)
/// para que las capturas sean siempre iguales y no se gaste el cupo de la NASA.
/// Se corre con: flutter drive --driver=test_driver/integration_test.dart --target=integration_test/capturas_test.dart
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('tablero Dolores Hoy con capturas', (tester) async {
    Future<void> foto(String nombre) async {
      await tester.pumpAndSettle();
      await binding.takeScreenshot(nombre);
    }

    Future<http.Response> simulado(http.Request r) async {
      await Future.delayed(const Duration(milliseconds: 200));
      if (r.url.host == 'api.nasa.gov') {
        return jsonOk({...jsonNasa, 'title': 'La Vía Láctea sobre Guanajuato', 'media_type': 'video'});
      }
      return servidorFalso(r);
    }

    await tester.pumpWidget(DoloresHoyApp(vm: crearTablero(MockClient(simulado), const ConfigClaves(nasa: 'DEMO_KEY'))));
    await binding.convertFlutterSurfaceToImage();
    await foto('01_tablero_5_apis');

    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await foto('02_wikipedia_y_nasa');

    // Entrada del usuario que no pasa la validación (más de 80 letras).
    await tester.ensureVisible(find.byKey(const Key('tema')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('tema')), 'a' * 100);
    await tester.tap(find.byKey(const Key('buscar')));
    await foto('03_tema_invalido');

    // Una API caída no tumba a las otras cuatro (la NASA responde 500).
    await tester.pumpWidget(DoloresHoyApp(
        key: UniqueKey(),
        vm: crearTablero(
            MockClient((r) async => r.url.host == 'api.nasa.gov' ? jsonOk({}, 500) : servidorFalso(r)),
            const ConfigClaves(nasa: 'DEMO_KEY'))));
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await foto('04_nasa_caida_las_demas_bien');

    // Modo avión: todas muestran un mensaje amable y la app no se cae.
    await tester.pumpWidget(DoloresHoyApp(
        key: UniqueKey(),
        vm: crearTablero(MockClient((_) async => throw Exception('sin red')), const ConfigClaves(nasa: 'DEMO_KEY'))));
    await foto('05_sin_internet');
  });
}
