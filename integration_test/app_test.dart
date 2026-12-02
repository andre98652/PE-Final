import 'package:agenda_academica/data/activity_repository.dart';
import 'package:agenda_academica/data/agenda_store.dart';
import 'package:agenda_academica/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Flujo real Android y persistencia local', (tester) async {
    final repository = PreferencesActivityRepository();
    final original = await repository.load();
    // Este test se ejecuta en un emulador dedicado. Restaura sus datos al terminar.
    await repository.save([]);
    try {
      final store = AgendaStore(repository);
      await store.load();
      await tester.pumpWidget(AgendaApp(store: store));
      await tester.pumpAndSettle();
      await binding.convertFlutterSurfaceToImage();
      await tester.pumpAndSettle();
      await binding.takeScreenshot('android-vacia');
      expect(find.text('Tu agenda empieza aquí'), findsOneWidget);
      await tester.tap(find.byKey(const Key('new-activity')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('save-activity')));
      await tester.tap(find.byKey(const Key('save-activity')));
      await tester.pumpAndSettle();
      expect(find.text('Este campo es obligatorio'), findsNWidgets(2));
      await binding.takeScreenshot('android-invalido');
      await tester.enterText(
        find.byKey(const Key('title-field')),
        'Actividad de prueba Android',
      );
      await tester.enterText(
        find.byKey(const Key('course-field')),
        'Plataformas Emergentes',
      );
      await tester.ensureVisible(find.byKey(const Key('date-field')));
      await tester.tap(find.byKey(const Key('date-field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aceptar'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('save-activity')));
      await tester.tap(find.byKey(const Key('save-activity')));
      await tester.pumpAndSettle();
      expect(store.activities.single.title, 'Actividad de prueba Android');
      await binding.takeScreenshot('android-registro');
      final reloaded = AgendaStore(PreferencesActivityRepository());
      await reloaded.load();
      expect(reloaded.activities.single.title, 'Actividad de prueba Android');
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await tester.pumpWidget(AgendaApp(store: reloaded));
      await tester.pumpAndSettle();
      await binding.takeScreenshot('android-recuperacion');
      await tester.ensureVisible(find.text('Actividad de prueba Android'));
      await tester.tap(find.text('Actividad de prueba Android'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('toggle-completed')));
      await tester.tap(find.byKey(const Key('toggle-completed')));
      await tester.pumpAndSettle();
      expect(reloaded.activities.single.completed, isTrue);
      expect(
        (await PreferencesActivityRepository().load()).single.completed,
        isTrue,
      );
      await binding.takeScreenshot('android-completada');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    } finally {
      await repository.save(original);
    }
  });
}
