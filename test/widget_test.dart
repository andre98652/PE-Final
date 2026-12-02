import 'package:agenda_academica/data/activity_repository.dart';
import 'package:agenda_academica/data/agenda_store.dart';
import 'package:agenda_academica/main.dart';
import 'package:agenda_academica/models/activity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryRepository implements ActivityRepository {
  List<Activity> saved = [];
  bool failSave = false;
  bool failLoad = false;
  @override
  Future<List<Activity>> load() async {
    if (failLoad) throw Exception('load failed');
    return saved.map((item) => Activity.fromJson(item.toJson())).toList();
  }

  @override
  Future<void> save(List<Activity> activities) async {
    if (failSave) throw Exception('save failed');
    saved = List.of(activities);
  }
}

Activity sample({DateTime? due, bool completed = false}) => Activity(
  id: 'test-1',
  title: 'Práctica de Flutter',
  course: 'Plataformas Emergentes',
  description: 'Interfaz adaptable',
  type: 'Práctica',
  dueDate: due ?? DateTime(2026, 12, 1),
  priority: ActivityPriority.alta,
  completed: completed,
);

void main() {
  test('Vencimientos por día y semana de lunes a domingo', () {
    final now = DateTime(2026, 12, 2, 18);
    expect(sample().isOverdue(now), isTrue);
    expect(sample(due: dateOnly(now)).isOverdue(now), isFalse);
    expect(sample(completed: true).isOverdue(now), isFalse);
    expect(sample(due: DateTime(2026, 11, 30)).isDueThisWeek(now), isTrue);
    expect(sample(due: DateTime(2026, 12, 6)).isDueThisWeek(now), isTrue);
    expect(sample(due: DateTime(2026, 12, 7)).isDueThisWeek(now), isFalse);
    expect(sample(completed: true).isDueThisWeek(now), isFalse);
  });

  test('Crear, editar, completar, recuperar y eliminar', () async {
    final repository = MemoryRepository();
    final store = AgendaStore(repository);
    await store.load();
    await store.upsert(sample());
    expect(store.activities.length, 1);
    await store.upsert(sample(completed: true));
    final reopened = AgendaStore(repository);
    await reopened.load();
    expect(reopened.activities.single.completed, isTrue);
    expect(reopened.activities.single.title, 'Práctica de Flutter');
    await reopened.remove('test-1');
    expect(await repository.load(), isEmpty);
  });

  test('Falla de guardado conserva el último estado confirmado', () async {
    final repository = MemoryRepository();
    final store = AgendaStore(repository);
    await store.load();
    await store.upsert(sample());
    repository.failSave = true;
    await expectLater(store.remove('test-1'), throwsException);
    expect(store.activities.single.id, 'test-1');
    expect(store.saving, isFalse);
  });

  test('Error de carga permite reintentar', () async {
    final repository = MemoryRepository()..failLoad = true;
    final store = AgendaStore(repository);
    await store.load();
    expect(store.loadError, isNotNull);
    repository.failLoad = false;
    await store.load();
    expect(store.loadError, isNull);
  });

  for (final size in [const Size(390, 844), const Size(1440, 1000)]) {
    testWidgets('Registro inválido y vista adaptable ${size.width}', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final store = AgendaStore(MemoryRepository());
      await store.load();
      await tester.pumpWidget(AgendaApp(store: store));
      await tester.pumpAndSettle();
      expect(find.text('Tu agenda empieza aquí'), findsOneWidget);
      await tester.tap(find.byKey(const Key('new-activity')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('save-activity')));
      await tester.tap(find.byKey(const Key('save-activity')));
      await tester.pumpAndSettle();
      expect(find.text('Este campo es obligatorio'), findsNWidgets(2));
      expect(find.text('Selecciona una fecha de entrega'), findsOneWidget);
      expect(store.activities, isEmpty);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
