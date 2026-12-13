import 'package:app_clima/screens/pantalla_lista_reportes.dart';
import 'package:app_clima/screens/pantalla_reporte.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'reportes_falsos.dart';

Future<void> _abrirFormulario(
  WidgetTester tester,
  ReportesFalsos servicio,
) async {
  // El formulario se abre encima de otra pantalla, como en la app.
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PantallaReporte(servicio: servicio),
              ),
            ),
            child: const Text('Abrir'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Abrir'));
  await tester.pumpAndSettle();
}

/// Toca el botón Guardar, que puede quedar fuera de la pantalla.
Future<void> _guardar(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Guardar reporte'));
  await tester.tap(find.text('Guardar reporte'));
  await tester.pumpAndSettle();
}

Future<void> _escribir(
  WidgetTester tester,
  String etiqueta,
  String texto,
) async {
  final campo = find.widgetWithText(TextFormField, etiqueta);
  await tester.ensureVisible(campo);
  await tester.enterText(campo, texto);
}

Future<void> _llenarFormulario(WidgetTester tester) async {
  await tester.tap(find.byType(DropdownButtonFormField<String>));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Inundación').last);
  await tester.pumpAndSettle();

  await _escribir(tester, 'Lugar o referencia', 'Av. 9 de Octubre');
  await _escribir(tester, 'Descripción', 'La calle está anegada');
  await _escribir(tester, 'Nombre', 'Ana Pérez');
  await _escribir(tester, 'Teléfono', '0991234567');
}

void main() {
  testWidgets('Con el formulario vacío muestra los errores y no guarda', (
    tester,
  ) async {
    final servicio = ReportesFalsos();
    await _abrirFormulario(tester, servicio);

    await _guardar(tester);

    expect(find.text('Elige el tipo de suceso'), findsOneWidget);
    expect(find.text('Escribe el lugar o una referencia'), findsOneWidget);
    expect(find.textContaining('mínimo 10 caracteres'), findsOneWidget);
    expect(find.text('Escribe tu nombre'), findsOneWidget);
    expect(find.text('Escribe un teléfono de 7 a 10 dígitos'), findsOneWidget);
    expect(servicio.guardados, isEmpty);
  });

  testWidgets('El error desaparece al corregir el campo', (tester) async {
    await _abrirFormulario(tester, ReportesFalsos());
    await _guardar(tester);

    await _escribir(tester, 'Nombre', 'Ana Pérez');
    await tester.pump();

    expect(find.text('Escribe tu nombre'), findsNothing);
  });

  testWidgets('No acepta un teléfono incompleto', (tester) async {
    final servicio = ReportesFalsos();
    await _abrirFormulario(tester, servicio);
    await _llenarFormulario(tester);
    await _escribir(tester, 'Teléfono', '099');

    await _guardar(tester);

    expect(find.text('Escribe un teléfono de 7 a 10 dígitos'), findsOneWidget);
    expect(servicio.guardados, isEmpty);
  });

  testWidgets('Con los datos correctos guarda el reporte', (tester) async {
    final servicio = ReportesFalsos();
    await _abrirFormulario(tester, servicio);
    await _llenarFormulario(tester);

    await _guardar(tester);

    final reporte = servicio.guardados.single;
    expect(reporte.tipo, 'Inundación');
    expect(reporte.lugar, 'Av. 9 de Octubre');
    expect(reporte.telefono, '0991234567');
    expect(find.text('Reporte guardado'), findsOneWidget);
    expect(find.byType(PantallaReporte), findsNothing);
  });

  testWidgets('Si no se puede guardar avisa y conserva lo escrito', (
    tester,
  ) async {
    await _abrirFormulario(tester, ReportesFalsos(falla: true));
    await _llenarFormulario(tester);

    await _guardar(tester);

    expect(find.textContaining('No se pudo guardar'), findsOneWidget);
    expect(find.text('Av. 9 de Octubre'), findsOneWidget);
  });

  testWidgets('La lista vacía lo indica', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: PantallaListaReportes(servicio: ReportesFalsos())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Todavía no hay reportes guardados.'), findsOneWidget);
  });
}
