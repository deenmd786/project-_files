import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_animate/flutter_animate.dart';

// Models & Providers
import '../models/task_model.dart';
import '../providers/task_provider.dart';

// Widgets
import '../widgets/tasks/subtask_list.dart';
import '../widgets/tasks/task_editor_components.dart';

// Config
import '../config/constants.dart';

class TaskEditorScreen extends StatefulWidget {
  final String? taskId;
  
  const TaskEditorScreen({super.key, this.taskId});
  
  @override
  State<TaskEditorScreen> createState() => _TaskEditorScreenState();
}

class _TaskEditorScreenState extends State<TaskEditorScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final Uuid _uuid = const Uuid();
  
  Task? _task;
  bool _isNewTask = true;
  DateTime? _dueDate;
  String _priority = AppConstants.priorities[1];
  String _categoryId = '';
  String _projectId = '';
  List<Subtask> _subtasks = [];
  
  @override
  void initState() {
    super.initState();
    if (widget.taskId != null) {
      _loadTask();
    }
  }
  
  void _loadTask() {
    final provider = context.read<TaskProvider>();
    final task = provider.allTasks.firstWhere(
      (t) => t.id == widget.taskId,
      orElse: () => Task(id: ''),
    );
    if (task.id.isNotEmpty) {
      setState(() {
        _task = task;
        _isNewTask = false;
        _titleController.text = task.title;
        _descriptionController.text = task.description;
        _dueDate = task.dueDate;
        _priority = task.priority;
        _categoryId = task.categoryId;
        _projectId = task.projectId;
        _subtasks = List.from(task.subtasks);
      });
    }
  }
  
  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveTask() {
    if (_titleController.text.trim().isEmpty) return;
    
    final provider = context.read<TaskProvider>();
    
    if (_isNewTask) {
      provider.createTask(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        priority: _priority,
        dueDate: _dueDate,
        categoryId: _categoryId,
        projectId: _projectId,
      );
    } else if (_task != null) {
      final updated = _task!.copyWith(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        priority: _priority,
        dueDate: _dueDate,
        categoryId: _categoryId,
        projectId: _projectId,
        subtasks: _subtasks,
      );
      provider.updateTask(updated);
    }
  }

  void _saveAndExit() {
    _saveTask();
    Navigator.pop(context);
  }

  void _deleteTask() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.cardRadius)),
        title: Text('Delete Task', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to delete this task?', style: Theme.of(context).textTheme.bodyLarge),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext), 
            child: Text('Cancel', style: TextStyle(color: Theme.of(context).colorScheme.onSurface))
          ),
          ElevatedButton(
            onPressed: () {
              context.read<TaskProvider>().deleteTask(_task!.id);
              Navigator.pop(dialogContext); // Close dialog
              Navigator.pop(context); // Close editor
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
              elevation: 0,
            ),
            child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDueDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: Theme.of(context).colorScheme.primary, 
            ),
          ),
          child: child!,
        );
      },
    );
    if (date != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_dueDate ?? DateTime.now()),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: Theme.of(context).colorScheme.copyWith(
                primary: Theme.of(context).colorScheme.primary, 
              ),
            ),
            child: child!,
          );
        },
      );
      if (time != null) {
        setState(() {
          _dueDate = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.08),
              Theme.of(context).colorScheme.surface,
            ],
            stops: const [0.0, 0.2],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              EditorAppBar(
                isNewTask: _isNewTask,
                onBackTap: () => Navigator.pop(context), 
                onDeleteTap: _isNewTask ? null : _deleteTask,
              ).animate().fadeIn().slideY(begin: -0.2),
              
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // TITLE INPUT
                      TextField(
                        controller: _titleController,
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Task title...',
                          hintStyle: Theme.of(context).textTheme.headlineLarge?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.4),
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                          border: InputBorder.none,
                        ),
                        maxLength: AppConstants.maxTitleLength,
                      ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.1),
                      
                      const SizedBox(height: 8),
                      
                      // DESCRIPTION INPUT
                      TextField(
                        controller: _descriptionController,
                        style: Theme.of(context).textTheme.bodyLarge,
                        decoration: InputDecoration(
                          hintText: 'Add a detailed description...',
                          hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.5),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide(
                              color: Theme.of(context).dividerColor.withOpacity(0.1),
                              width: 1.5,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide(
                              color: Theme.of(context).dividerColor.withOpacity(0.1),
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide(
                              color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                              width: 1.5,
                            ),
                          ),
                          filled: true,
                          fillColor: Theme.of(context).colorScheme.surface,
                          contentPadding: const EdgeInsets.all(20),
                        ),
                        maxLines: 5,
                        maxLength: AppConstants.maxDescriptionLength,
                      ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.1),
                      
                      const SizedBox(height: 24),
                      
                      PrioritySelector(
                        selectedPriority: _priority,
                        onChanged: (priority) => setState(() => _priority = priority),
                      ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
                      
                      const SizedBox(height: 24),
                      
                      DueDatePicker(
                        dueDate: _dueDate,
                        onTap: _selectDueDate,
                        onClear: () => setState(() => _dueDate = null),
                      ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.1),
                      
                      const SizedBox(height: 24),
                      
                      CategorySelector(
                        selectedCategoryId: _categoryId,
                        onChanged: (id) => setState(() => _categoryId = id),
                      ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
                      
                      const SizedBox(height: 24),
                      
                      ProjectSelector(
                        selectedProjectId: _projectId,
                        onChanged: (id) => setState(() => _projectId = id),
                      ).animate().fadeIn(delay: 350.ms).slideY(begin: 0.1),
                      
                      const SizedBox(height: 32),
                      
                      // SUBTASKS
                      SubtaskListWidget(
                        subtasks: _subtasks,
                        onAdd: () => setState(() => _subtasks.add(Subtask(id: _uuid.v4()))),
                        onUpdate: (index, subtask) => setState(() => _subtasks[index] = subtask),
                        onDelete: (index) => setState(() => _subtasks.removeAt(index)),
                      ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
                      
                      const SizedBox(height: 100), 
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saveAndExit,
        icon: const Icon(Icons.check_rounded),
        label: const Text('Save Task', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        elevation: 4,
      ).animate().fadeIn(delay: 500.ms).slideY(begin: 1.0),
    );
  }
}