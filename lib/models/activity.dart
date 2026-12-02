enum ActivityPriority { alta, media, baja }

enum ActivityFilter { todas, pendientes, vencidas, completadas, semana }

enum ActivitySort { fecha, prioridad }

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

class Activity {
  const Activity({
    required this.id,
    required this.title,
    required this.course,
    required this.description,
    required this.type,
    required this.dueDate,
    required this.priority,
    this.completed = false,
  });

  final String id;
  final String title;
  final String course;
  final String description;
  final String type;
  final DateTime dueDate;
  final ActivityPriority priority;
  final bool completed;

  bool isOverdue(DateTime now) =>
      !completed && dateOnly(dueDate).isBefore(dateOnly(now));

  bool isDueThisWeek(DateTime now) {
    final monday = dateOnly(now).subtract(Duration(days: now.weekday - 1));
    final nextMonday = DateTime(monday.year, monday.month, monday.day + 7);
    return !completed &&
        !dateOnly(dueDate).isBefore(monday) &&
        dateOnly(dueDate).isBefore(nextMonday);
  }

  Activity withCompleted(bool value) => Activity(
    id: id,
    title: title,
    course: course,
    description: description,
    type: type,
    dueDate: dueDate,
    priority: priority,
    completed: value,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'course': course,
    'description': description,
    'type': type,
    'dueDate':
        '${dueDate.year.toString().padLeft(4, '0')}-${dueDate.month.toString().padLeft(2, '0')}-${dueDate.day.toString().padLeft(2, '0')}',
    'priority': priority.name,
    'completed': completed,
  };

  factory Activity.fromJson(Map<String, dynamic> json) {
    final activity = Activity(
      id: json['id'] as String,
      title: json['title'] as String,
      course: json['course'] as String,
      description: json['description'] as String? ?? '',
      type: json['type'] as String? ?? 'Tarea',
      dueDate: DateTime.parse(json['dueDate'] as String),
      priority: ActivityPriority.values.byName(
        json['priority'] as String? ?? 'media',
      ),
      completed: json['completed'] as bool? ?? false,
    );
    if (activity.id.isEmpty ||
        activity.title.trim().isEmpty ||
        activity.course.trim().isEmpty) {
      throw const FormatException('Actividad incompleta');
    }
    return activity;
  }
}
