import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/leetcode_provider.dart';
import '../providers/timer_provider.dart';
import '../models/leetcode_model.dart';
import '../utils/app_colors.dart';
import 'focus_timer_screen.dart';

class LeetCodeQuestionLogScreen extends StatefulWidget {
  const LeetCodeQuestionLogScreen({super.key});

  @override
  State<LeetCodeQuestionLogScreen> createState() => _LeetCodeQuestionLogScreenState();
}

class _LeetCodeQuestionLogScreenState extends State<LeetCodeQuestionLogScreen> {
  String _searchQuery = '';
  LeetCodeDifficulty? _filterDifficulty;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Question Log', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Consumer<LeetCodeProvider>(
        builder: (context, provider, child) {
          final filteredQuestions = provider.questions.where((q) {
            final matchesSearch = q.title.toLowerCase().contains(_searchQuery.toLowerCase());
            final matchesDifficulty = _filterDifficulty == null || q.difficulty == _filterDifficulty;
            return matchesSearch && matchesDifficulty;
          }).toList()
            ..sort((a, b) => b.solvedAt.compareTo(a.solvedAt));

          return Column(
            children: [
              _buildFilters(),
              Expanded(
                child: filteredQuestions.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: filteredQuestions.length,
                        itemBuilder: (context, index) => _buildQuestionTile(context, filteredQuestions[index], provider),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddQuestionSheet(context),
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        children: [
          TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            style: const TextStyle(color: AppColors.textMain),
            decoration: InputDecoration(
              hintText: 'Search questions...',
              hintStyle: const TextStyle(color: AppColors.textDim),
              prefixIcon: const Icon(Icons.search, color: Colors.orange),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(null, 'All'),
                const SizedBox(width: 8),
                _buildFilterChip(LeetCodeDifficulty.easy, 'Easy'),
                const SizedBox(width: 8),
                _buildFilterChip(LeetCodeDifficulty.medium, 'Medium'),
                const SizedBox(width: 8),
                _buildFilterChip(LeetCodeDifficulty.hard, 'Hard'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(LeetCodeDifficulty? difficulty, String label) {
    final isSelected = _filterDifficulty == difficulty;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (v) => setState(() => _filterDifficulty = difficulty),
      selectedColor: Colors.orange,
      labelStyle: TextStyle(color: isSelected ? Colors.white : AppColors.textMain),
      backgroundColor: AppColors.surface,
    );
  }

  Widget _buildQuestionTile(BuildContext context, LeetCodeQuestion question, LeetCodeProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.card),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          question.title,
          style: const TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                _buildDifficultyTag(question.difficulty),
                const SizedBox(width: 8),
                Text(
                  DateFormat('MMM d, yyyy').format(question.solvedAt),
                  style: const TextStyle(color: AppColors.textDim, fontSize: 12),
                ),
              ],
            ),
            if (question.tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                children: question.tags.take(3).map((t) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(4)),
                  child: Text(t, style: const TextStyle(color: AppColors.textDim, fontSize: 10)),
                )).toList(),
              ),
            ],
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.play_circle_outline, color: Colors.orange),
              onPressed: () {
                context.read<TimerProvider>().startLeetCodeTimer(question);
                Navigator.push(context, MaterialPageRoute(builder: (_) => FocusTimerScreen()));
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: () => provider.deleteQuestion(question.id),
            ),
          ],
        ),
        onTap: () => _showAddQuestionSheet(context, question: question),
      ),
    );
  }

  Widget _buildDifficultyTag(LeetCodeDifficulty difficulty) {
    Color color;
    switch (difficulty) {
      case LeetCodeDifficulty.easy: color = Colors.green; break;
      case LeetCodeDifficulty.medium: color = Colors.orange; break;
      case LeetCodeDifficulty.hard: color = Colors.red; break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
      child: Text(difficulty.name.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_edu, size: 80, color: AppColors.textDim.withOpacity(0.3)),
          const SizedBox(height: 20),
          const Text('No questions logged yet', style: TextStyle(color: AppColors.textDim)),
        ],
      ),
    );
  }

  void _showAddQuestionSheet(BuildContext context, {LeetCodeQuestion? question}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddQuestionSheet(question: question),
    );
  }
}

class _AddQuestionSheet extends StatefulWidget {
  final LeetCodeQuestion? question;
  const _AddQuestionSheet({this.question});

  @override
  State<_AddQuestionSheet> createState() => _AddQuestionSheetState();
}

class _AddQuestionSheetState extends State<_AddQuestionSheet> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  LeetCodeDifficulty _difficulty = LeetCodeDifficulty.medium;

  @override
  void initState() {
    super.initState();
    if (widget.question != null) {
      _titleController.text = widget.question!.title;
      _notesController.text = widget.question!.notes;
      _difficulty = widget.question!.difficulty;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.question == null ? 'Log New Question' : 'Edit Question',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textMain),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _titleController,
              style: const TextStyle(color: AppColors.textMain),
              decoration: const InputDecoration(labelText: 'Question Title', labelStyle: TextStyle(color: AppColors.textDim)),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<LeetCodeDifficulty>(
              value: _difficulty,
              items: LeetCodeDifficulty.values.map((d) => DropdownMenuItem(value: d, child: Text(d.name.toUpperCase()))).toList(),
              onChanged: (v) => setState(() => _difficulty = v!),
              decoration: const InputDecoration(labelText: 'Difficulty', labelStyle: TextStyle(color: AppColors.textDim)),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _notesController,
              maxLines: 3,
              style: const TextStyle(color: AppColors.textMain),
              decoration: const InputDecoration(labelText: 'Notes / Approach', labelStyle: TextStyle(color: AppColors.textDim)),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  final provider = context.read<LeetCodeProvider>();
                  if (widget.question == null) {
                    provider.logQuestion(LeetCodeQuestion.create(
                      title: _titleController.text,
                      difficulty: _difficulty,
                      notes: _notesController.text,
                    ));
                  } else {
                    provider.updateQuestion(widget.question!.copyWith(
                      title: _titleController.text,
                      difficulty: _difficulty,
                      notes: _notesController.text,
                    ));
                  }
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Save Entry', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
