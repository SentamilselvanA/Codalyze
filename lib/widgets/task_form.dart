import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';
import '../utils/app_colors.dart';

class TaskForm extends StatefulWidget {
  final Task? task;

  const TaskForm({super.key, this.task});

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  late String _description;
  late TaskCategory _category;
  late bool _isImportant;
  late TaskPriority _priority;
  late RecurrenceType _recurrence;
  late List<SubTask> _subTasks;
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    _title = widget.task?.title ?? '';
    _description = widget.task?.description ?? '';
    _category = widget.task?.category ?? TaskCategory.daily;
    _isImportant = widget.task?.isImportant ?? false;
    _priority = widget.task?.priority ?? TaskPriority.medium;
    _recurrence = widget.task?.recurrence ?? RecurrenceType.none;
    _subTasks = widget.task != null ? List.from(widget.task!.subTasks) : [];
    _dueDate = widget.task?.dueDate;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 20,
        left: 20,
        right: 20,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.task == null ? 'New Task' : 'Edit Task',
                    style: const TextStyle(
                      color: AppColors.textMain,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: AppColors.textDim),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextFormField(
                initialValue: _title,
                style: const TextStyle(color: AppColors.textMain),
                decoration: _inputDecoration('Title', Icons.title),
                validator: (val) => val == null || val.isEmpty ? 'Title is required' : null,
                onSaved: (val) => _title = val!,
              ),
              const SizedBox(height: 15),
              TextFormField(
                initialValue: _description,
                style: const TextStyle(color: AppColors.textMain),
                maxLines: 2,
                decoration: _inputDecoration('Description (Optional)', Icons.description),
                onSaved: (val) => _description = val ?? '',
              ),
              const SizedBox(height: 20),
              const Text('Category', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Row(
                children: TaskCategory.values.map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: ChoiceChip(
                      label: Text(cat.name.toUpperCase()),
                      selected: _category == cat,
                      onSelected: (selected) {
                        if (selected) setState(() => _category = cat);
                      },
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.card,
                      labelStyle: TextStyle(
                        color: _category == cat ? Colors.white : AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              const Text('Priority', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Row(
                children: TaskPriority.values.map((p) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: ChoiceChip(
                      label: Text(p.name.toUpperCase()),
                      selected: _priority == p,
                      onSelected: (selected) {
                        if (selected) setState(() => _priority = p);
                      },
                      selectedColor: _getPriorityColor(p),
                      backgroundColor: AppColors.card,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<RecurrenceType>(
                      value: _recurrence,
                      decoration: _inputDecoration('Recurrence', Icons.repeat),
                      dropdownColor: AppColors.surface,
                      items: RecurrenceType.values.map((r) {
                        return DropdownMenuItem(
                          value: r,
                          child: Text(r.name.toUpperCase(), style: const TextStyle(color: AppColors.textMain)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _recurrence = val);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildSubTasksSection(),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _dueDate ?? DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                        );
                        if (date != null && context.mounted) {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                          );
                          if (time != null) {
                            setState(() => _dueDate = DateTime(date.year, date.month, date.day, time.hour, time.minute));
                          } else {
                            setState(() => _dueDate = date);
                          }
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.access_time, color: AppColors.primaryLight, size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _dueDate == null ? 'Set Due Time' : DateFormat('MMM d, h:mm a').format(_dueDate!),
                                style: TextStyle(
                                  color: _dueDate == null ? AppColors.textDim : AppColors.textMain,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  GestureDetector(
                    onTap: () => setState(() => _isImportant = !_isImportant),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _isImportant ? AppColors.important.withOpacity(0.1) : AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _isImportant ? AppColors.important : Colors.transparent,
                        ),
                      ),
                      child: Icon(
                        _isImportant ? Icons.star : Icons.star_border,
                        color: _isImportant ? AppColors.important : AppColors.textDim,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _saveTask,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    widget.task == null ? 'Create Task' : 'Update Task',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
              if (widget.task != null) ...[
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      context.read<TaskProvider>().deleteTask(widget.task!);
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.delete_outline, color: AppColors.error),
                    label: const Text('Delete Task', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.error),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.textDim),
      labelStyle: const TextStyle(color: AppColors.textDim),
      filled: true,
      fillColor: AppColors.card,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
    );
  }

  Widget _buildSubTasksSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Checklist', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
            TextButton.icon(
              onPressed: () {
                setState(() => _subTasks.add(SubTask(id: DateTime.now().toString(), title: '')));
              },
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add Item'),
            )
          ],
        ),
        if (_subTasks.isNotEmpty) const SizedBox(height: 10),
        ..._subTasks.asMap().entries.map((entry) {
          final index = entry.key;
          final subTask = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              children: [
                Icon(subTask.isCompleted ? Icons.check_circle : Icons.circle_outlined, 
                  color: subTask.isCompleted ? AppColors.success : AppColors.textDim, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    initialValue: subTask.title,
                    style: TextStyle(
                      color: subTask.isCompleted ? AppColors.textDim : AppColors.textMain,
                      decoration: subTask.isCompleted ? TextDecoration.lineThrough : null,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Subtask title...',
                      hintStyle: const TextStyle(color: AppColors.textDim, fontSize: 14),
                      isDense: true,
                      border: InputBorder.none,
                    ),
                    onChanged: (val) => subTask.title = val,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 18, color: AppColors.error),
                  onPressed: () => setState(() => _subTasks.removeAt(index)),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return AppColors.success;
      case TaskPriority.medium:
        return AppColors.warning;
      case TaskPriority.high:
        return AppColors.error;
    }
  }

  void _saveTask() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      
      final provider = context.read<TaskProvider>();
      
      if (widget.task == null) {
        final newTask = Task.create(
          title: _title,
          description: _description,
          category: _category,
          isImportant: _isImportant,
          priority: _priority,
          recurrence: _recurrence,
          dueDate: _dueDate,
          subTasks: _subTasks.where((s) => s.title.isNotEmpty).toList(),
        );
        provider.addTask(newTask);
      } else {
        final updatedTask = widget.task!.copyWith(
          title: _title,
          description: _description,
          category: _category,
          isImportant: _isImportant,
          priority: _priority,
          recurrence: _recurrence,
          dueDate: _dueDate,
          subTasks: _subTasks.where((s) => s.title.isNotEmpty).toList(),
        );
        provider.updateTask(updatedTask);
      }
      
      Navigator.pop(context);
    }
  }
}
