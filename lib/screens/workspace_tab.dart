import 'package:material_ui/material_ui.dart';
import '../core/theme.dart';
import '../models/task.dart';
import '../services/tasks_service.dart';

class WorkspaceTab extends StatefulWidget {
  const WorkspaceTab({super.key});

  @override
  State<WorkspaceTab> createState() => _WorkspaceTabState();
}

class _WorkspaceTabState extends State<WorkspaceTab> {
  final _service = TasksService();
  List<TaskItem> _tasks = [];
  bool _loading = true;
  String _selectedCat = 'all'; // 'all', 'work', 'personal', 'note'
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() => _loading = true);
    try {
      final list = await _service.getAllTasks();
      if (mounted) {
        setState(() {
          _tasks = list;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<TaskItem> get _filteredTasks {
    return _tasks.where((t) {
      if (_selectedCat != 'all' && t.category != _selectedCat) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchTitle = t.title.toLowerCase().contains(q);
        final matchDesc = t.description?.toLowerCase().contains(q) ?? false;
        if (!matchTitle && !matchDesc) return false;
      }
      return true;
    }).toList();
  }

  int _countPending(String cat) {
    return _tasks.where((t) {
      if (t.isDone) return false;
      if (cat == 'all') return true;
      return t.category == cat;
    }).length;
  }

  Future<void> _toggleDone(TaskItem task) async {
    if (task.id == null) return;
    final nextDone = !task.isDone;

    setState(() {
      _tasks = _tasks.map((t) {
        return t.id == task.id ? t.copyWith(isDone: nextDone) : t;
      }).toList();
    });

    try {
      await _service.updateTask(task.id!, {'isDone': nextDone});
    } catch (_) {
      _loadTasks();
    }
  }

  Future<void> _deleteTask(String id, bool permanent) async {
    setState(() {
      _tasks = _tasks.where((t) => t.id != id).toList();
    });

    try {
      await _service.deleteTask(id, permanent: permanent);
    } catch (_) {
      _loadTasks();
    }
  }

  void _showCreateTaskSheet() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String category = _selectedCat == 'all' ? 'work' : _selectedCat;
    String priority = 'medium';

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
                top: 24,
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
                        const Text(
                          'Nueva Tarea o Nota',
                          style: TextStyle(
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
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: '¿Qué necesitas hacer o anotar?',
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Categoría:',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('💼 Trabajo'),
                          selected: category == 'work',
                          onSelected: (val) =>
                              setSheetState(() => category = 'work'),
                        ),
                        ChoiceChip(
                          label: const Text('👤 Personal'),
                          selected: category == 'personal',
                          onSelected: (val) =>
                              setSheetState(() => category = 'personal'),
                        ),
                        ChoiceChip(
                          label: const Text('📝 Nota'),
                          selected: category == 'note',
                          onSelected: (val) =>
                              setSheetState(() => category = 'note'),
                        ),
                      ],
                    ),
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
                          onSelected: (val) =>
                              setSheetState(() => priority = 'low'),
                        ),
                        ChoiceChip(
                          label: const Text('Media'),
                          selected: priority == 'medium',
                          onSelected: (val) =>
                              setSheetState(() => priority = 'medium'),
                        ),
                        ChoiceChip(
                          label: const Text('Alta'),
                          selected: priority == 'high',
                          onSelected: (val) =>
                              setSheetState(() => priority = 'high'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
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
                        if (title.isEmpty) return;

                        Navigator.pop(ctx);

                        final newTask = TaskItem(
                          title: title,
                          category: category,
                          priority: priority,
                          description: descCtrl.text.trim().isEmpty
                              ? null
                              : descCtrl.text.trim(),
                        );

                        final messenger = ScaffoldMessenger.of(context);
                        try {
                          final created = await _service.createTask(newTask);
                          if (!mounted) return;
                          setState(() {
                            _tasks.insert(0, created);
                          });
                        } catch (e) {
                          if (!mounted) return;
                          messenger.showSnackBar(
                            SnackBar(content: Text('Error: $e')),
                          );
                        }
                      },
                      child: const Text('Guardar Tarea'),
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
    return Scaffold(
      backgroundColor: AppTheme.lightBg,
      body: Column(
        children: [
          // HEADER Y CATEGORÍAS
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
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
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildCatPill('all', '📥 Todas', _countPending('all')),
                      _buildCatPill(
                          'work', '💼 Trabajo', _countPending('work')),
                      _buildCatPill(
                          'personal', '👤 Personal', _countPending('personal')),
                      _buildCatPill('note', '📝 Notas', _countPending('note')),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // LISTA DE TAREAS
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadTasks,
                    child: _filteredTasks.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              SizedBox(height: 80),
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
                              return _buildTaskCard(task);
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
        onPressed: _showCreateTaskSheet,
      ),
    );
  }

  Widget _buildCatPill(String catKey, String label, int count) {
    final isSelected = _selectedCat == catKey;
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
        onSelected: (_) => setState(() => _selectedCat = catKey),
      ),
    );
  }

  Widget _buildTaskCard(TaskItem task) {
    Color catColor = AppTheme.accentWork;
    String catLabel = '💼 Trabajo';
    if (task.category == 'personal') {
      catColor = AppTheme.accentPersonal;
      catLabel = '👤 Personal';
    } else if (task.category == 'note') {
      catColor = AppTheme.accentNote;
      catLabel = '📝 Nota';
    }

    return Card(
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
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: catColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          catLabel,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: catColor,
                          ),
                        ),
                      ),
                      if (task.priority == 'high' || task.priority == 'urgent')
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF0ED),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            '⚡ Alta',
                            style: TextStyle(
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
              icon: const Icon(Icons.more_vert, size: 20, color: AppTheme.textMuted),
              onSelected: (val) {
                if (task.id == null) return;
                if (val == 'soft') {
                  _deleteTask(task.id!, false);
                } else if (val == 'hard') {
                  _deleteTask(task.id!, true);
                }
              },
              itemBuilder: (ctx) => [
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
                      Icon(Icons.delete_forever, size: 18, color: AppTheme.accentDanger),
                      SizedBox(width: 8),
                      Text('Eliminar definitivo', style: TextStyle(color: AppTheme.accentDanger)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
