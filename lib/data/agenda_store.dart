import 'package:flutter/foundation.dart';

import '../models/activity.dart';
import 'activity_repository.dart';

class AgendaStore extends ChangeNotifier {
  AgendaStore(this.repository);
  final ActivityRepository repository;
  List<Activity> _activities = [];
  List<Activity> get activities => List.unmodifiable(_activities);
  bool loading = true;
  bool saving = false;
  String? loadError;

  Future<void> load() async {
    loading = true;
    loadError = null;
    notifyListeners();
    try {
      _activities = await repository.load();
    } catch (_) {
      loadError =
          'No se pudieron recuperar tus actividades. Intenta cargar de nuevo.';
    }
    loading = false;
    notifyListeners();
  }

  Future<void> _commit(List<Activity> next) async {
    if (saving || loading || loadError != null) {
      throw StateError('Operación en curso');
    }
    saving = true;
    notifyListeners();
    try {
      await repository.save(next);
      _activities = next;
    } finally {
      saving = false;
      notifyListeners();
    }
  }

  Future<void> upsert(Activity activity) {
    final index = _activities.indexWhere((item) => item.id == activity.id);
    final next = [..._activities];
    if (index < 0) {
      next.add(activity);
    } else {
      next[index] = activity;
    }
    return _commit(next);
  }

  Future<void> remove(String id) =>
      _commit(_activities.where((item) => item.id != id).toList());

  Future<void> addExamples(DateTime now) {
    if (_activities.isNotEmpty) {
      throw StateError('La agenda ya contiene actividades');
    }
    final today = dateOnly(now);
    return _commit([
      Activity(
        id: 'demo-1',
        title: 'Práctica de Flutter',
        course: 'Plataformas Emergentes',
        description: 'Crear una interfaz adaptable para Android y web.',
        type: 'Práctica',
        dueDate: today.subtract(const Duration(days: 1)),
        priority: ActivityPriority.alta,
      ),
      Activity(
        id: 'demo-2',
        title: 'Informe de investigación',
        course: 'Metodología',
        description: 'Revisar las fuentes y entregar el primer avance.',
        type: 'Proyecto',
        dueDate: today.add(const Duration(days: 2)),
        priority: ActivityPriority.media,
      ),
      Activity(
        id: 'demo-3',
        title: 'Ejercicios de consultas',
        course: 'Base de Datos',
        description: 'Resolver los ejercicios de consultas SQL.',
        type: 'Tarea',
        dueDate: today.add(const Duration(days: 3)),
        priority: ActivityPriority.baja,
      ),
    ]);
  }
}
