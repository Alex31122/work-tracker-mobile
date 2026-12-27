import 'package:material_ui/material_ui.dart';
import '../core/theme.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../services/projects_service.dart';
import '../services/tasks_service.dart';

class WorkspaceTab extends StatefulWidget {
  const WorkspaceTab({super.key});

  @override
  State<WorkspaceTab> createState() => _WorkspaceTabState();
}

class _WorkspaceTabState extends State<WorkspaceTab> {
  static const List<String> _projectIcons = [
    '📁',
    '🤖',
    '🚀',
    '💻',
    '🛠️',
    '📌',
    '🎯',
    '⚡',
    '📱',
    '🧪',
  ];

  static const List<String> _projectColors = [
    '#205c46',
    '#2563eb',
    '#7c3aed',
    '#d97706',
    '#dc2626',
    '#0891b2',
    '#db2777',
    '#4b5563',
  ];

  final _tasksService = TasksService();
  final _projectsService = ProjectsService();

  List<TaskItem> _tasks = [];
  List<ProjectItem> _projects = [];
  bool _loading = true;

  String _selectedCat = 'all'; // 'all', 'work', 'personal', 'note'
  String? _selectedProjectId; // cuando no es null, filtra exclusivamente por proyecto
  String _selectedStatus = 'all'; // 'all', 'pending', 'completed'
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  ProjectItem? get _activeProject {
    final id = _selectedProjectId;
    if (id == null) return null;
    for (final p in _projects) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _tasksService.getAllTasks(),
        _projectsService.getAllProjects(),
      ]);
      if (mounted) {
        final loadedTasks = results[0] as List<TaskItem>;
        final loadedProjects = results[1] as List<ProjectItem>;
        setState(() {
          _tasks = loadedTasks;
          _projects = loadedProjects;
          if (_selectedProjectId != null &&
              !loadedProjects.any((p) => p.id == _selectedProjectId)) {
            _selectedProjectId = null;
          }
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<TaskItem> get _filteredTasks {
    return _tasks.where((t) {
      if (_selectedProjectId != null) {
        if (t.projectId != _selectedProjectId) return false;
      } else {
        // Las tareas con proyecto solo se muestran dentro de su proyecto.
        if (t.projectId != null) return false;
        if (_selectedCat != 'all' && t.category != _selectedCat) {
          return false;
        }
      }

      if (_selectedStatus == 'pending' && t.isDone) return false;
      if (_selectedStatus == 'completed' && !t.isDone) return false;

      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchTitle = t.title.toLowerCase().contains(q);
        final matchDesc = t.description?.toLowerCase().contains(q) ?? false;
        if (!matchTitle && !matchDesc) return false;
      }
      return true;
    }).toList();
  }

  int _countCategoryPending(String cat) {
    return _tasks.where((t) {
      if (t.projectId != null || t.isDone) return false;
      if (cat == 'all') return true;
      return t.category == cat;
    }).length;
  }

  int _countProjectPending(String projectId) {
    return _tasks
        .where((t) => t.projectId == projectId && !t.isDone)
        .length;
  }

  int _countProjectTotal(String projectId) {
    return _tasks.where((t) => t.projectId == projectId).length;
  }

  Future<void> _toggleDone(TaskItem task) async {
    if (task.id == null) return;
    final nextDone = !task.isDone;
    final nextStatus = nextDone ? 'completed' : 'pending';

    setState(() {
      _tasks = _tasks.map((t) {
        return t.id == task.id
            ? t.copyWith(isDone: nextDone, status: nextStatus)
            : t;
      }).toList();
    });

    try {
      final updated = await _tasksService.updateTask(task.id!, {
        'isDone': nextDone,
        'status': nextStatus,
      });
      if (mounted) {
        setState(() {
          _tasks =
              _tasks.map((t) => t.id == updated.id ? updated : t).toList();
        });
      }
    } catch (_) {
      _loadData();
    }
  }

  Future<void> _deleteTask(String id, bool permanent) async {
    setState(() {
      _tasks = _tasks.where((t) => t.id != id).toList();
    });

    try {
      await _tasksService.deleteTask(id, permanent: permanent);
    } catch (_) {
      _loadData();
    }
  }

  void _showProjectSheet({ProjectItem? editing}) {
    final nameCtrl = TextEditingController(text: editing?.name ?? '');
    final descCtrl = TextEditingController(text: editing?.description ?? '');
    String selectedIcon = editing != null ? (editing.icon ?? '') : '📁';
    String selectedColor = editing?.color ?? '';
    String? formError;
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 22,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          editing != null
                              ? 'Editar proyecto'
                              : 'Nuevo proyecto',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textDark,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed:
                              saving ? null : () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    if (formError != null) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0ED),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          formError!,
                          style: const TextStyle(
                            color: AppTheme.accentDanger,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    TextField(
                      controller: nameCtrl,
                      autofocus: editing == null,
                      maxLength: 120,
                      decoration: const InputDecoration(
                        labelText: 'Nombre del proyecto',
                        hintText: 'Ej. Dobot Pick N Place',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descCtrl,
                      maxLines: 2,
                      maxLength: 1000,
                      decoration: const InputDecoration(
                        labelText: 'Descripción (opcional)',
                        hintText: 'Objetivo o notas del proyecto…',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Ícono (opcional):',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _projectIcons.map((ic) {
                        final active = selectedIcon == ic;
                        return InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => setSheetState(
                            () => selectedIcon = active ? '' : ic,
                          ),
                          child: Container(
                            width: 38,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active
                                  ? const Color(0xFFE4F2EA)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: active
                                    ? AppTheme.primaryGreen
                                    : const Color(0xFFD5E0D8),
                                width: active ? 2 : 1,
                              ),
                            ),
                            child:
                                Text(ic, style: const TextStyle(fontSize: 18)),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Color (opcional):',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ChoiceChip(
                          label: const Text('Por defecto'),
                          selected: selectedColor.isEmpty,
                          onSelected: (_) =>
                              setSheetState(() => selectedColor = ''),
                        ),
                        ..._projectColors.map((hex) {
                          final col = Color(
                            int.parse('FF${hex.substring(1)}', radix: 16),
                          );
                          final active =
                              selectedColor.toLowerCase() == hex.toLowerCase();
                          return GestureDetector(
                            onTap: () =>
                                setSheetState(() => selectedColor = hex),
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: col,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: active
                                      ? AppTheme.textDark
                                      : Colors.transparent,
                                  width: 2.5,
                                ),
                              ),
                              child: active
                                  ? const Icon(Icons.check,
                                      size: 15, color: Colors.white)
                                  : null,
                            ),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: saving
                          ? null
                          : () async {
                              final name = nameCtrl.text.trim();
                              if (name.length < 2) {
                                setSheetState(() {
                                  formError =
                                      'El nombre debe tener al menos 2 caracteres.';
                                });
                                return;
                              }
                              setSheetState(() {
                                saving = true;
                                formError = null;
                              });
                              try {
                                if (editing != null) {
                                  final updated =
                                      await _projectsService.updateProject(
                                    editing.id,
                                    name: name,
                                    description: descCtrl.text,
                                    icon: selectedIcon,
                                    color: selectedColor,
                                  );
                                  if (!mounted) return;
                                  setState(() {
                                    _projects = _projects
                                        .map((p) =>
                                            p.id == updated.id ? updated : p)
                                        .toList();
                                  });
                                } else {
                                  final created =
                                      await _projectsService.createProject(
                                    name: name,
                                    description: descCtrl.text,
                                    icon: selectedIcon,
                                    color: selectedColor,
                                  );
                                  if (!mounted) return;
                                  setState(() {
                                    _projects = [..._projects, created];
                                    _selectedProjectId = created.id;
                                  });
                                }
                                if (ctx.mounted) Navigator.pop(ctx);
                              } catch (e) {
                                setSheetState(() {
                                  saving = false;
                                  formError = e
                                      .toString()
                                      .replaceAll('Exception: ', '');
                                });
                              }
                            },
                      child: Text(
                        saving
                            ? 'Guardando…'
                            : (editing != null
                                ? 'Guardar cambios'
                                : 'Crear proyecto'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDeleteProject(ProjectItem project) async {
    final messenger = ScaffoldMessenger.of(context);
    final taskCount = _countProjectTotal(project.id);
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar proyecto'),
        content: Text(
          taskCount > 0
              ? '¿Enviar "${project.displayIcon} ${project.name}" a la papelera? '
                  'También se enviarán a la papelera sus $taskCount '
                  '${taskCount == 1 ? 'tarea asociada' : 'tareas asociadas'}.'
              : '¿Enviar "${project.displayIcon} ${project.name}" a la papelera?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'permanent'),
            child: const Text(
              'Definitivo',
              style: TextStyle(color: AppTheme.accentDanger),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'cancel'),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentDanger,
            ),
            onPressed: () => Navigator.pop(ctx, 'soft'),
            child: const Text('Enviar a papelera'),
          ),
        ],
      ),
    );

    if (action != 'soft' && action != 'permanent') return;
    final permanent = action == 'permanent';

    try {
      await _projectsService.deleteProject(project.id, permanent: permanent);
      if (!mounted) return;
      setState(() {
        _projects = _projects.where((p) => p.id != project.id).toList();
        _tasks = _tasks.where((t) => t.projectId != project.id).toList();
        if (_selectedProjectId == project.id) {
          _selectedProjectId = null;
        }
      });
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Error al eliminar proyecto: $e')),
      );
    }
  }

  void _showTaskSheet({TaskItem? editing}) {
    final titleCtrl = TextEditingController(text: editing?.title ?? '');
    final descCtrl = TextEditingController(text: editing?.description ?? '');
    String? projectId = editing != null ? editing.projectId : _selectedProjectId;
    String category = editing != null
        ? editing.category
        : (_selectedCat == 'all' ? 'work' : _selectedCat);
    String priority = editing?.priority ?? 'medium';
    String status = editing?.status ?? 'pending';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 22,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          editing != null
                              ? 'Editar Tarea'
                              : 'Nueva Tarea o Nota',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textDark,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleCtrl,
                      autofocus: editing == null,
                      decoration: const InputDecoration(
                        labelText: 'Título',
                        hintText: '¿Qué necesitas hacer o anotar?',
                      ),
                    ),
                    if (_projects.isNotEmpty || projectId != null) ...[
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String?>(
                        initialValue:
                            _projects.any((p) => p.id == projectId)
                                ? projectId
                                : null,
                        decoration: const InputDecoration(
                          labelText: 'Proyecto',
                        ),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Sin proyecto (usar categoría)'),
                          ),
                          ..._projects.map(
                            (p) => DropdownMenuItem<String?>(
                              value: p.id,
                              child: Text('${p.displayIcon} ${p.name}'),
                            ),
                          ),
                        ],
                        onChanged: (val) =>
                            setSheetState(() => projectId = val),
                      ),
                    ],
                    if (projectId == null) ...[
                      const SizedBox(height: 14),
                      const Text(
                        'Categoría:',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('💼 Trabajo'),
                            selected: category == 'work',
                            onSelected: (_) =>
                                setSheetState(() => category = 'work'),
                          ),
                          ChoiceChip(
                            label: const Text('👤 Personal'),
                            selected: category == 'personal',
                            onSelected: (_) =>
                                setSheetState(() => category = 'personal'),
                          ),
                          ChoiceChip(
                            label: const Text('📝 Nota'),
                            selected: category == 'note',
                            onSelected: (_) =>
                                setSheetState(() => category = 'note'),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 14),
                    const Text(
                      'Prioridad:',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Baja'),
                          selected: priority == 'low',
                          onSelected: (_) =>
                              setSheetState(() => priority = 'low'),
                        ),
                        ChoiceChip(
                          label: const Text('Media'),
                          selected: priority == 'medium',
                          onSelected: (_) =>
                              setSheetState(() => priority = 'medium'),
                        ),
                        ChoiceChip(
                          label: const Text('⚡ Alta'),
                          selected: priority == 'high',
                          onSelected: (_) =>
                              setSheetState(() => priority = 'high'),
                        ),
                        ChoiceChip(
                          label: const Text('🔥 Urgente'),
                          selected: priority == 'urgent',
                          onSelected: (_) =>
                              setSheetState(() => priority = 'urgent'),
                        ),
                      ],
                    ),
                    if (editing != null) ...[
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: status,
                        decoration: const InputDecoration(
                          labelText: 'Estado',
                        ),
                        items: const [
                          DropdownMenuItem(
                              value: 'pending', child: Text('⏳ Pendiente')),
                          DropdownMenuItem(
                              value: 'in_progress',
                              child: Text('🔄 En progreso')),
                          DropdownMenuItem(
                              value: 'on_hold', child: Text('⏸️ En espera')),
                          DropdownMenuItem(
                              value: 'completed', child: Text('✅ Completada')),
                          DropdownMenuItem(
                              value: 'cancelled', child: Text('🚫 Cancelada')),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setSheetState(() => status = val);
                          }
                        },
                      ),
                    ],
                    const SizedBox(height: 14),
                    TextField(
                      controller: descCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Descripción o detalles (opcional)',
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () async {
                        final title = titleCtrl.text.trim();
                        if (title.length < 3) return;

                        Navigator.pop(ctx);
                        final messenger = ScaffoldMessenger.of(context);
                        final descText = descCtrl.text.trim().isEmpty
                            ? null
                            : descCtrl.text.trim();

                        try {
                          if (editing != null && editing.id != null) {
                            final payload = <String, dynamic>{
                              'title': title,
                              'description': descText,
                              'category': category,
                              'priority': priority,
                              'status': status,
                              'isDone': status == 'completed',
                            };
                            if (projectId != editing.projectId) {
                              payload['projectId'] = projectId;
                            }
                            final updated = await _tasksService.updateTask(
                              editing.id!,
                              payload,
                            );
                            if (!mounted) return;
                            setState(() {
                              _tasks = _tasks
                                  .map((t) =>
                                      t.id == updated.id ? updated : t)
                                  .toList();
                            });
                          } else {
                            final newTask = TaskItem(
                              title: title,
                              projectId: projectId,
                              category: projectId != null ? 'work' : category,
                              priority: priority,
                              description: descText,
                            );
                            final created =
                                await _tasksService.createTask(newTask);
                            if (!mounted) return;
                            setState(() {
                              _tasks.insert(0, created);
                            });
                          }
                        } catch (e) {
                          if (!mounted) return;
                          messenger.showSnackBar(
                            SnackBar(content: Text('Error: $e')),
                          );
                        }
                      },
                      child: Text(
                        editing != null ? 'Guardar cambios' : 'Guardar Tarea',
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeProject = _activeProject;

    return Scaffold(
      backgroundColor: AppTheme.lightBg,
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Buscar tareas o notas…',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    isDense: true,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 16),
                            onPressed: () =>
                                setState(() => _searchQuery = ''),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildCatPill(
                          'all', '📥 Todas', _countCategoryPending('all')),
                      _buildCatPill(
                          'work', '💼 Trabajo', _countCategoryPending('work')),
                      _buildCatPill('personal', '👤 Personal',
                          _countCategoryPending('personal')),
                      _buildCatPill(
                          'note', '📝 Notas', _countCategoryPending('note')),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ..._projects.map(_buildProjectPill),
                      ActionChip(
                        avatar: const Icon(Icons.add,
                            size: 16, color: AppTheme.primaryGreen),
                        label: const Text(
                          'Proyecto',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                        backgroundColor: const Color(0xFFEDF5F0),
                        side: const BorderSide(color: Color(0xFFBDDECB)),
                        onPressed: () => _showProjectSheet(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildStatusChip('all', 'Todas'),
                      _buildStatusChip('pending', '⏳ Pendientes'),
                      _buildStatusChip('completed', '✅ Completadas'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (activeProject != null) _buildProjectHeaderBanner(activeProject),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadData,
                    child: _filteredTasks.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              SizedBox(height: 70),
                              Center(
                                child: Column(
                                  children: [
                                    Text('🍃', style: TextStyle(fontSize: 40)),
                                    SizedBox(height: 10),
                                    Text(
                                      'No hay tareas en esta vista',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: _filteredTasks.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 10),
                            itemBuilder: (ctx, idx) {
                              final task = _filteredTasks[idx];
                              return _buildTaskCard(task, activeProject);
                            },
                          ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nueva'),
        onPressed: () => _showTaskSheet(),
      ),
    );
  }

  Widget _buildProjectHeaderBanner(ProjectItem project) {
    final accent = project.parsedColor ?? AppTheme.primaryGreen;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Container(
            width: 5,
            height: 34,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${project.displayIcon} ${project.name}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark,
                  ),
                ),
                if (project.description != null &&
                    project.description!.trim().isNotEmpty)
                  Text(
                    project.description!.trim(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 19),
            tooltip: 'Editar proyecto',
            onPressed: () => _showProjectSheet(editing: project),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline,
                size: 19, color: AppTheme.accentDanger),
            tooltip: 'Eliminar proyecto',
            onPressed: () => _confirmDeleteProject(project),
          ),
        ],
      ),
    );
  }

  Widget _buildCatPill(String catKey, String label, int count) {
    final isSelected = _selectedProjectId == null && _selectedCat == catKey;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: isSelected,
        label: Text('$label ($count)'),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? Colors.white : AppTheme.textDark,
        ),
        selectedColor: AppTheme.primaryGreen,
        backgroundColor: const Color(0xFFF1F6F3),
        showCheckmark: false,
        onSelected: (_) => setState(() {
          _selectedProjectId = null;
          _selectedCat = catKey;
        }),
      ),
    );
  }

  Widget _buildProjectPill(ProjectItem project) {
    final isSelected = _selectedProjectId == project.id;
    final count = _countProjectPending(project.id);
    final accent = project.parsedColor ?? AppTheme.primaryGreen;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: isSelected,
        label: Text('${project.displayIcon} ${project.name} ($count)'),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? Colors.white : AppTheme.textDark,
        ),
        selectedColor: accent,
        backgroundColor: const Color(0xFFF1F6F3),
        showCheckmark: false,
        onSelected: (_) => setState(() {
          _selectedProjectId = project.id;
        }),
      ),
    );
  }

  Widget _buildStatusChip(String key, String label) {
    final isSelected = _selectedStatus == key;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        labelStyle: TextStyle(
          fontSize: 11.5,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? AppTheme.primaryGreen : AppTheme.textMuted,
        ),
        selectedColor: const Color(0xFFDFF3E7),
        backgroundColor: Colors.white,
        showCheckmark: false,
        visualDensity: VisualDensity.compact,
        onSelected: (_) => setState(() => _selectedStatus = key),
      ),
    );
  }

  Widget _buildTaskCard(TaskItem task, ProjectItem? activeProject) {
    Color tagColor = AppTheme.accentWork;
    String tagLabel = '💼 Trabajo';
    if (activeProject != null) {
      tagColor = activeProject.parsedColor ?? AppTheme.primaryGreen;
      tagLabel = '${activeProject.displayIcon} ${activeProject.name}';
    } else if (task.category == 'personal') {
      tagColor = AppTheme.accentPersonal;
      tagLabel = '👤 Personal';
    } else if (task.category == 'note') {
      tagColor = AppTheme.accentNote;
      tagLabel = '📝 Nota';
    }

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showTaskSheet(editing: task),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: task.isDone,
                activeColor: AppTheme.primaryGreen,
                onChanged: (_) => _toggleDone(task),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        decoration:
                            task.isDone ? TextDecoration.lineThrough : null,
                        color: task.isDone
                            ? AppTheme.textMuted
                            : AppTheme.textDark,
                      ),
                    ),
                    if (task.description != null &&
                        task.description!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        task.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: tagColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            tagLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: tagColor,
                            ),
                          ),
                        ),
                        if (task.priority == 'high' ||
                            task.priority == 'urgent')
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF0ED),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              task.priority == 'urgent'
                                  ? '🔥 Urgente'
                                  : '⚡ Alta',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.accentDanger,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert,
                    size: 20, color: AppTheme.textMuted),
                onSelected: (val) {
                  if (task.id == null) return;
                  if (val == 'edit') {
                    _showTaskSheet(editing: task);
                  } else if (val == 'soft') {
                    _deleteTask(task.id!, false);
                  } else if (val == 'hard') {
                    _deleteTask(task.id!, true);
                  }
                },
                itemBuilder: (ctx) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Editar'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'soft',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, size: 18),
                        SizedBox(width: 8),
                        Text('Mover a papelera'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'hard',
                    child: Row(
                      children: [
                        Icon(Icons.delete_forever,
                            size: 18, color: AppTheme.accentDanger),
                        SizedBox(width: 8),
                        Text('Eliminar definitivo',
                            style: TextStyle(color: AppTheme.accentDanger)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
