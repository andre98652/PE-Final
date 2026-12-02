import 'package:flutter/material.dart';

import '../models/activity.dart';

class ActivityForm extends StatefulWidget {
  const ActivityForm({
    super.key,
    this.activity,
    required this.courses,
    required this.onSave,
  });
  final Activity? activity;
  final List<String> courses;
  final Future<void> Function(Activity) onSave;

  @override
  State<ActivityForm> createState() => _ActivityFormState();
}

class _ActivityFormState extends State<ActivityForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _course;
  late final TextEditingController _description;
  DateTime? _dueDate;
  String _type = 'Tarea';
  ActivityPriority _priority = ActivityPriority.media;
  bool _saving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    final activity = widget.activity;
    _title = TextEditingController(text: activity?.title);
    _course = TextEditingController(text: activity?.course);
    _description = TextEditingController(text: activity?.description);
    _dueDate = activity?.dueDate;
    _type = activity?.type ?? 'Tarea';
    _priority = activity?.priority ?? ActivityPriority.media;
  }

  @override
  void dispose() {
    _title.dispose();
    _course.dispose();
    _description.dispose();
    super.dispose();
  }

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? 'Este campo es obligatorio'
      : null;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    final activity = Activity(
      id:
          widget.activity?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: _title.text.trim(),
      course: _course.text.trim(),
      description: _description.text.trim(),
      type: _type,
      dueDate: _dueDate!,
      priority: _priority,
      completed: widget.activity?.completed ?? false,
    );
    try {
      await widget.onSave(activity);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveError = 'No se pudo guardar. Tus cambios siguen en el formulario. Inténtalo de nuevo.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final types = {'Tarea', 'Práctica', 'Examen', 'Proyecto', _type}.toList();
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.activity == null ? 'Nueva actividad' : 'Editar actividad',
          ),
          automaticallyImplyLeading: !_saving,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  key: const Key('title-field'),
                  controller: _title,
                  enabled: !_saving,
                  maxLength: 100,
                  decoration: const InputDecoration(
                    labelText: 'Título *',
                    hintText: 'Ej. Práctica de Flutter',
                  ),
                  validator: _required,
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('course-field'),
                  controller: _course,
                  enabled: !_saving,
                  maxLength: 70,
                  decoration: const InputDecoration(
                    labelText: 'Curso *',
                    hintText: 'Ej. Plataformas Emergentes',
                  ),
                  validator: _required,
                  textCapitalization: TextCapitalization.words,
                ),
                if (widget.courses.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: widget.courses
                          .take(4)
                          .map(
                            (course) => ActionChip(
                              label: Text(course),
                              onPressed: _saving
                                  ? null
                                  : () => _course.text = course,
                            ),
                          )
                          .toList(),
                    ),
                  ),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  initialValue: _type,
                  decoration: const InputDecoration(
                    labelText: 'Tipo de actividad',
                  ),
                  items: types
                      .map(
                        (type) =>
                            DropdownMenuItem(value: type, child: Text(type)),
                      )
                      .toList(),
                  onChanged: _saving
                      ? null
                      : (value) => setState(() => _type = value!),
                ),
                const SizedBox(height: 20),
                FormField<DateTime>(
                  validator: (_) => _dueDate == null
                      ? 'Selecciona una fecha de entrega'
                      : null,
                  builder: (field) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      OutlinedButton.icon(
                        key: const Key('date-field'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.all(18),
                          alignment: Alignment.centerLeft,
                          minimumSize: const Size(double.infinity, 56),
                        ),
                        onPressed: _saving
                            ? null
                            : () async {
                                final date = await showDatePicker(
                                  context: context,
                                  confirmText: 'Aceptar',
                                  cancelText: 'Cancelar',
                                  initialDate:
                                      _dueDate ?? dateOnly(DateTime.now()),
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2100, 12, 31),
                                );
                                if (date != null && mounted) {
                                  setState(() => _dueDate = date);
                                  field.didChange(date);
                                }
                              },
                        icon: const Icon(Icons.calendar_month_outlined),
                        label: Text(
                          _dueDate == null
                              ? 'Fecha de entrega *'
                              : MaterialLocalizations.of(context)
                                    .formatFullDate(_dueDate!),
                        ),
                      ),
                      if (field.hasError)
                        Padding(
                          padding: const EdgeInsets.only(left: 12, top: 8),
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              field.errorText!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<ActivityPriority>(
                  initialValue: _priority,
                  decoration: const InputDecoration(labelText: 'Prioridad'),
                  items: ActivityPriority.values
                      .map(
                        (priority) => DropdownMenuItem(
                          value: priority,
                          child: Text(
                            priority.name[0].toUpperCase() +
                                priority.name.substring(1),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: _saving
                      ? null
                      : (value) => setState(() => _priority = value!),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  key: const Key('description-field'),
                  controller: _description,
                  enabled: !_saving,
                  maxLength: 1000,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Descripción',
                    alignLabelWithHint: true,
                  ),
                ),
                if (_saveError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      _saveError!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const Key('save-activity'),
                  onPressed: _saving ? null : _submit,
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: Text(_saving ? 'Guardando…' : 'Guardar actividad'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _saving ? null : () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
