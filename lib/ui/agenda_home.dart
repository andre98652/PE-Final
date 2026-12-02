import 'dart:async';

import 'package:flutter/material.dart';

import '../data/agenda_store.dart';
import '../models/activity.dart';
import 'activity_form.dart';

const _navy = Color(0xFF103481);
const _muted = Color(0xFF657189);
const _border = Color(0xFFE1E7F0);
const filterLabels = [
  'Todas',
  'Pendientes',
  'Vencidas',
  'Completadas',
  'Esta semana',
];

class AgendaHome extends StatefulWidget {
  const AgendaHome({super.key, required this.store});
  final AgendaStore store;

  @override
  State<AgendaHome> createState() => _AgendaHomeState();
}

class _AgendaHomeState extends State<AgendaHome> with WidgetsBindingObserver {
  int _page = 0;
  ActivityFilter _filter = ActivityFilter.todas;
  ActivitySort _sort = ActivitySort.fecha;
  String? _course;
  String? _selectedId;
  final _search = TextEditingController();
  late final Timer _clock;
  AgendaStore get store => widget.store;
  bool get _busy => store.loading || store.saving || store.loadError != null;
  List<String> get _courses =>
      store.activities.map((item) => item.course).toSet().toList()..sort();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _clock = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clock.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _perform(Future<void> Function() action, String message) async {
    try {
      await action();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo guardar el cambio. Inténtalo de nuevo.'),
          ),
        );
      }
    }
  }

  Future<void> _edit([Activity? activity]) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog.fullscreen(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ActivityForm(
              activity: activity,
              courses: _courses,
              onSave: (value) async {
                await store.upsert(value);
                if (mounted) setState(() => _selectedId = value.id);
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _delete(Activity activity) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar actividad'),
        content: Text(
          '¿Eliminar “${activity.title}”? Esta acción es permanente.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _perform(() => store.remove(activity.id), 'Actividad eliminada');
    }
  }

  List<Activity> _visibleActivities(DateTime now) {
    final query = _search.text.trim().toLowerCase();
    final activeCourse = _courses.contains(_course) ? _course : null;
    final result = store.activities.where((item) {
      final matchesState = switch (_filter) {
        ActivityFilter.todas => true,
        ActivityFilter.pendientes => !item.completed,
        ActivityFilter.vencidas => item.isOverdue(now),
        ActivityFilter.completadas => item.completed,
        ActivityFilter.semana => item.isDueThisWeek(now),
      };
      return matchesState &&
          (activeCourse == null || item.course == activeCourse) &&
          '${item.title} ${item.course}'.toLowerCase().contains(query);
    }).toList();
    result.sort((a, b) {
      if (_sort == ActivitySort.prioridad) {
        final byPriority = a.priority.index.compareTo(b.priority.index);
        if (byPriority != 0) return byPriority;
      }
      final byDate = a.dueDate.compareTo(b.dueDate);
      return byDate == 0 ? a.id.compareTo(b.id) : byDate;
    });
    return result;
  }

  void _applyFilter(ActivityFilter filter) => setState(() {
    _filter = filter;
    _page = 1;
  });

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final wide = MediaQuery.sizeOf(context).width >= 1080;
      return Scaffold(
        appBar: wide
            ? null
            : AppBar(
                title: const Row(
                  children: [
                    Icon(Icons.school_outlined, color: _navy),
                    SizedBox(width: 10),
                    Text(
                      'Agenda académica',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ),
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                selectedIndex: _page,
                onDestinationSelected: (page) => setState(() => _page = page),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home),
                    label: 'Inicio',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.assignment_outlined),
                    selectedIcon: Icon(Icons.assignment),
                    label: 'Actividades',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.bar_chart_outlined),
                    selectedIcon: Icon(Icons.bar_chart),
                    label: 'Resumen',
                  ),
                ],
              ),
        floatingActionButton: wide || _busy
            ? null
            : FloatingActionButton.extended(
                key: const Key('new-activity'),
                onPressed: _edit,
                icon: const Icon(Icons.add),
                label: const Text('Nueva actividad'),
              ),
        body: Row(
          children: [
            if (wide) _sidebar(),
            Expanded(
              child: SafeArea(
                child: store.loading
                    ? const Center(child: CircularProgressIndicator())
                    : store.loadError != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.cloud_off_outlined,
                                size: 44,
                                color: _muted,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                store.loadError!,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              FilledButton(
                                onPressed: store.load,
                                child: const Text('Volver a cargar'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _content(wide),
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _sidebar() => Container(
    width: 238,
    color: _navy,
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 32),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(Icons.school_outlined, size: 32, color: Colors.white),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Agenda\nacadémica',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 19,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 44),
        for (final entry in [
          (Icons.home_outlined, 'Inicio'),
          (Icons.assignment_outlined, 'Actividades'),
          (Icons.bar_chart_outlined, 'Resumen'),
        ].indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: _navy,
              child: ListTile(
                selected: _page == entry.$1,
                selectedTileColor: const Color(0xFF2853A4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                leading: Icon(entry.$2.$1, color: Colors.white),
                title: Text(
                  entry.$2.$2,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () => setState(() => _page = entry.$1),
              ),
            ),
          ),
        const Spacer(),
        const Padding(
          padding: EdgeInsets.all(12),
          child: Text(
            'Organiza tus entregas.\nAvanza a tu ritmo.',
            style: TextStyle(color: Color(0xFFB7CAF2), height: 1.6),
          ),
        ),
      ],
    ),
  );

  Widget _content(bool wide) {
    final now = DateTime.now();
    final items = _visibleActivities(now);
    final selected =
        items.where((item) => item.id == _selectedId).firstOrNull ??
        items.firstOrNull;
    final pending = store.activities.where((item) => !item.completed).length;
    final overdue = store.activities
        .where((item) => item.isOverdue(now))
        .length;
    final week = store.activities
        .where((item) => item.isDueThisWeek(now))
        .length;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        wide ? 36 : 18,
        wide ? 36 : 14,
        wide ? 36 : 18,
        100,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      MaterialLocalizations.of(context).formatFullDate(now),
                      style: const TextStyle(color: _muted, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      [
                        'Tu semana, en orden',
                        'Mis actividades',
                        'Tu progreso académico',
                      ][_page],
                      style: TextStyle(
                        fontSize: wide ? 32 : 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.8,
                        color: const Color(0xFF142442),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      [
                        'Revisa tus entregas y elige por dónde empezar.',
                        'Todo lo que necesitas entregar, en un solo lugar.',
                        'Consulta lo que completaste y lo que sigue pendiente.',
                      ][_page],
                      style: const TextStyle(color: _muted),
                    ),
                  ],
                ),
              ),
              if (wide)
                FilledButton.icon(
                  key: const Key('new-activity'),
                  onPressed: _busy ? null : _edit,
                  icon: const Icon(Icons.add),
                  label: const Text('Nueva actividad'),
                ),
            ],
          ),
          const SizedBox(height: 28),
          if (store.saving) const LinearProgressIndicator(),
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = constraints.maxWidth < 330
                  ? constraints.maxWidth
                  : (constraints.maxWidth - 20) / 3;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _stat(
                    'Pendientes',
                    pending,
                    Icons.assignment_turned_in_outlined,
                    const Color(0xFF1754D1),
                    cardWidth,
                    () => _applyFilter(ActivityFilter.pendientes),
                  ),
                  _stat(
                    'Vencidas',
                    overdue,
                    Icons.error_outline,
                    const Color(0xFFC73A4C),
                    cardWidth,
                    () => _applyFilter(ActivityFilter.vencidas),
                  ),
                  _stat(
                    'Esta semana',
                    week,
                    Icons.calendar_month_outlined,
                    const Color(0xFF146A71),
                    cardWidth,
                    () => _applyFilter(ActivityFilter.semana),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 28),
          if (_page == 2)
            _summary()
          else ...[
            if (_page == 0)
              const Padding(
                padding: EdgeInsets.only(bottom: 18),
                child: Text(
                  'Tus actividades',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
              ),
            _toolbar(wide),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: ActivityFilter.values
                  .map(
                    (filter) => ChoiceChip(
                      label: Text(filterLabels[filter.index]),
                      selected: _filter == filter,
                      onSelected: (_) => setState(() => _filter = filter),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),
            Text(
              '${items.length} ${items.length == 1 ? 'actividad' : 'actividades'}',
              style: const TextStyle(color: _muted, fontSize: 13),
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              _empty()
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      children: items
                          .map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _activityCard(
                                item,
                                now,
                                wide && item.id == selected?.id,
                                () {
                                  setState(() => _selectedId = item.id);
                                  if (!wide) _showDetail(item.id);
                                },
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  if (wide && selected != null) ...[
                    const SizedBox(width: 20),
                    Expanded(child: _detail(selected, now)),
                  ],
                ],
              ),
          ],
        ],
      ),
    );
  }

  Widget _stat(
    String label,
    int value,
    IconData icon,
    Color color,
    double width,
    VoidCallback onTap,
  ) => SizedBox(
    width: width,
    child: Material(
      color: color.withValues(alpha: .055),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: color.withValues(alpha: .14)),
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 25),
              const SizedBox(height: 12),
              Text(
                label,
                style: const TextStyle(
                  color: _muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$value',
                style: TextStyle(
                  color: color,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _toolbar(bool wide) => LayoutBuilder(
    builder: (context, constraints) {
      final courseField = DropdownButtonFormField<String>(
        key: ValueKey(_courses.join('|') + (_course ?? '')),
        initialValue: _courses.contains(_course) ? _course : null,
        isExpanded: true,
        decoration: const InputDecoration(
          labelText: 'Curso',
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        ),
        items: [
          const DropdownMenuItem<String>(
            value: null,
            child: Text('Todos los cursos'),
          ),
          ..._courses.map(
            (course) => DropdownMenuItem(
              value: course,
              child: Text(course, overflow: TextOverflow.ellipsis),
            ),
          ),
        ],
        onChanged: (course) => setState(() => _course = course),
      );
      final sortField = DropdownButtonFormField<ActivitySort>(
        initialValue: _sort,
        isExpanded: true,
        decoration: const InputDecoration(
          labelText: 'Ordenar por',
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        ),
        items: const [
          DropdownMenuItem(
            value: ActivitySort.fecha,
            child: Text('Fecha de entrega'),
          ),
          DropdownMenuItem(
            value: ActivitySort.prioridad,
            child: Text('Prioridad'),
          ),
        ],
        onChanged: (value) => setState(() => _sort = value!),
      );
      final search = TextField(
        key: const Key('search-field'),
        controller: _search,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'Buscar actividad o curso',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _search.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Limpiar búsqueda',
                  onPressed: () => setState(_search.clear),
                  icon: const Icon(Icons.close),
                ),
        ),
      );
      if (constraints.maxWidth >= 750) {
        return Row(
          children: [
            Expanded(flex: 3, child: search),
            const SizedBox(width: 12),
            Expanded(flex: 2, child: courseField),
            const SizedBox(width: 12),
            Expanded(flex: 2, child: sortField),
          ],
        );
      }
      return Column(
        children: [
          search,
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: courseField),
              const SizedBox(width: 10),
              Expanded(child: sortField),
            ],
          ),
        ],
      );
    },
  );

  Widget _empty() => _panel(
    child: SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          const SizedBox(height: 18),
          Icon(
            store.activities.isEmpty
                ? Icons.auto_stories_outlined
                : Icons.search_off,
            size: 48,
            color: _muted,
          ),
          const SizedBox(height: 16),
          Text(
            store.activities.isEmpty
                ? 'Tu agenda empieza aquí'
                : 'Sin resultados',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            store.activities.isEmpty
                ? 'Agrega tu primera actividad y organiza tus entregas.'
                : 'Prueba otro filtro o una búsqueda diferente.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted),
          ),
          const SizedBox(height: 20),
          if (store.activities.isEmpty) ...[
            FilledButton.icon(
              onPressed: _busy ? null : _edit,
              icon: const Icon(Icons.add),
              label: const Text('Crear mi primera actividad'),
            ),
            const SizedBox(height: 8),
            TextButton(
              key: const Key('load-examples'),
              onPressed: _busy
                  ? null
                  : () => _perform(
                      () => store.addExamples(DateTime.now()),
                      'Ejemplos cargados',
                    ),
              child: const Text('Probar con 3 ejemplos'),
            ),
          ] else
            TextButton(
              onPressed: () => setState(() {
                _filter = ActivityFilter.todas;
                _course = null;
                _search.clear();
              }),
              child: const Text('Limpiar filtros'),
            ),
          const SizedBox(height: 18),
        ],
      ),
    ),
  );

  Widget _activityCard(
    Activity item,
    DateTime now,
    bool selected,
    VoidCallback onTap,
  ) => Material(
    color: selected ? const Color(0xFFEDF3FF) : Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(
        color: selected ? const Color(0xFF1754D1) : _border,
        width: selected ? 1.5 : 1,
      ),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF0FC),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                item.completed ? Icons.task_alt : Icons.description_outlined,
                color: const Color(0xFF1754D1),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.course,
                    style: const TextStyle(color: _muted, fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        MaterialLocalizations.of(context)
                            .formatMediumDate(item.dueDate),
                        style: const TextStyle(color: _muted, fontSize: 12),
                      ),
                      _badge(item, now),
                      Text(
                        'Prioridad ${item.priority.name}',
                        style: const TextStyle(color: _muted, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _badge(Activity item, DateTime now) {
    final color = item.completed
        ? const Color(0xFF237A57)
        : item.isOverdue(now)
        ? const Color(0xFFC73A4C)
        : const Color(0xFF1754D1);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        item.completed
            ? 'Completada'
            : item.isOverdue(now)
            ? 'Vencida'
            : 'Pendiente',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _detail(Activity item, DateTime now) => _panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                item.type,
                style: const TextStyle(color: _muted, fontSize: 13),
              ),
            ),
            _badge(item, now),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          item.title,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: Color(0xFF142442),
          ),
        ),
        const SizedBox(height: 20),
        _detailLine(Icons.school_outlined, item.course),
        const SizedBox(height: 14),
        _detailLine(
          Icons.calendar_today_outlined,
          'Entrega ${MaterialLocalizations.of(context).formatMediumDate(item.dueDate)}',
        ),
        const SizedBox(height: 14),
        _detailLine(Icons.flag_outlined, 'Prioridad ${item.priority.name}'),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Divider(color: _border),
        ),
        const Text(
          'Descripción',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Text(
          item.description.isEmpty ? 'Sin descripción.' : item.description,
          style: const TextStyle(color: _muted, height: 1.6),
        ),
        const SizedBox(height: 30),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: const Key('toggle-completed'),
            onPressed: _busy
                ? null
                : () => _perform(
                    () => store.upsert(item.withCompleted(!item.completed)),
                    item.completed
                        ? 'Actividad marcada como pendiente'
                        : '¡Actividad completada!',
                  ),
            icon: Icon(item.completed ? Icons.undo : Icons.check),
            label: Text(
              item.completed
                  ? 'Marcar como pendiente'
                  : 'Marcar como completada',
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _edit(item),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Editar'),
            ),
            TextButton.icon(
              onPressed: _busy ? null : () => _delete(item),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Eliminar'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFC73A4C),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _detailLine(IconData icon, String text) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 20, color: _muted),
      const SizedBox(width: 10),
      Expanded(
        child: Text(text, style: const TextStyle(color: _muted)),
      ),
    ],
  );

  Future<void> _showDetail(String id) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => Scaffold(
        appBar: AppBar(title: const Text('Detalle de actividad')),
        body: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final item = store.activities
                .where((item) => item.id == id)
                .firstOrNull;
            if (item == null) {
              return const Center(child: Text('Esta actividad fue eliminada.'));
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: _detail(item, DateTime.now()),
            );
          },
        ),
      ),
    ),
  );

  Widget _summary() {
    final all = store.activities;
    final completed = all.where((item) => item.completed).length;
    final ratio = all.isEmpty ? 0.0 : completed / all.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Actividades completadas',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 18),
              Text(
                '$completed de ${all.length}',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: ratio,
                minHeight: 10,
                borderRadius: BorderRadius.circular(10),
              ),
              const SizedBox(height: 10),
              Text(
                '${(ratio * 100).round()} % del total',
                style: const TextStyle(color: _muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Pendientes por curso',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        if (all.isEmpty)
          const Text(
            'Registra actividades para consultar tu progreso.',
            style: TextStyle(color: _muted),
          ),
        ..._courses.map((course) {
          final tasks = all.where((item) => item.course == course).toList();
          final pending = tasks.where((item) => !item.completed).length;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$pending pendientes de ${tasks.length} actividades',
                    style: const TextStyle(color: _muted),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () => setState(() {
                        _course = course;
                        _filter = ActivityFilter.pendientes;
                        _search.clear();
                        _page = 1;
                      }),
                      child: const Text('Ver pendientes'),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _panel({required Widget child}) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: _border),
      borderRadius: BorderRadius.circular(16),
    ),
    child: child,
  );
}
