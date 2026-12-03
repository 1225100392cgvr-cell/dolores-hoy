import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'datos/cliente_seguro.dart';
import 'datos/config_claves.dart';
import 'datos/servicios.dart';
import 'presentacion/pantalla_tablero.dart';
import 'presentacion/tablero_viewmodel.dart';

/// Composition root: el único lugar donde se arma todo.
TableroViewModel crearTablero(http.Client cliente, ConfigClaves claves) {
  final seguro = ClienteSeguro(cliente);
  return TableroViewModel(
    clima: ServicioClima(seguro),
    cambio: ServicioCambio(seguro),
    festivos: ServicioFestivos(seguro),
    wikipedia: ServicioWikipedia(seguro),
    nasa: ServicioNasa(seguro, claves),
  );
}

void main() {
  runApp(DoloresHoyApp(vm: crearTablero(http.Client(), ConfigClaves.desdeEntorno())));
}

class DoloresHoyApp extends StatelessWidget {
  final TableroViewModel vm;
  const DoloresHoyApp({super.key, required this.vm});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Dolores Hoy',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: PantallaTablero(vm: vm),
      );
}
