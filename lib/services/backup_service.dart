import 'dart:convert';
import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/task_model.dart';
import '../models/leetcode_model.dart';

class BackupService {
  Future<void> exportTasksToPdf(List<Task> tasks) async {
    try {
      final pdf = pw.Document();
      final now = DateTime.now();
      final dayFormat = DateFormat('yyyy-MM-dd HH:mm');

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return [
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Personal Task Tracker - Export', 
                      style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                    pw.Text(dayFormat.format(now)),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              ..._buildPdfTaskList(tasks),
            ];
          },
        ),
      );

      await Printing.sharePdf(bytes: await pdf.save(), filename: 'my_tasks_${now.millisecondsSinceEpoch}.pdf');
    } catch (e) {
      print('PDF Export failed: $e');
    }
  }

  List<pw.Widget> _buildPdfTaskList(List<Task> tasks) {
    List<pw.Widget> widgets = [];
    
    // Group by category
    for (var category in TaskCategory.values) {
      final catTasks = tasks.where((t) => t.category == category && !t.isDeleted).toList();
      if (catTasks.isEmpty) continue;

      widgets.add(pw.Header(level: 1, text: category.name.toUpperCase()));
      
      for (var task in catTasks) {
        widgets.add(
          pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 10),
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(task.title, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                    pw.Text(task.status.name.toUpperCase(), 
                      style: pw.TextStyle(color: task.status == TaskStatus.completed ? PdfColors.green : PdfColors.orange)),
                  ],
                ),
                if (task.description.isNotEmpty) 
                  pw.Text(task.description, style: const pw.TextStyle(color: PdfColors.grey700, fontSize: 12)),
                pw.SizedBox(height: 5),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Priority: ${task.priority.name}', style: const pw.TextStyle(fontSize: 10)),
                    if (task.dueDate != null)
                      pw.Text('Due: ${DateFormat('MMM d, yyyy').format(task.dueDate!)}', 
                        style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
                if (task.subTasks.isNotEmpty) ...[
                  pw.SizedBox(height: 5),
                  pw.Text('Checklist:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                  ...task.subTasks.map((s) => pw.Bullet(
                    text: s.title,
                    style: pw.TextStyle(
                      fontSize: 10,
                      decoration: s.isCompleted ? pw.TextDecoration.lineThrough : null,
                      color: s.isCompleted ? PdfColors.grey : PdfColors.black,
                    ),
                  )),
                ],
              ],
            ),
          ),
        );
      }
      widgets.add(pw.SizedBox(height: 20));
    }
    
    return widgets;
  }

  Future<void> exportTasks(List<Task> tasks) async {
    try {
      final List<Map<String, dynamic>> taskList = tasks.map((t) => {
        'id': t.id,
        'title': t.title,
        'description': t.description,
        'category': t.category.name,
        'status': t.status.name,
        'isImportant': t.isImportant,
        'createdAt': t.createdAt.toIso8601String(),
        'updatedAt': t.updatedAt.toIso8601String(),
        'dueDate': t.dueDate?.toIso8601String(),
        'completedAt': t.completedAt?.toIso8601String(),
        'priority': t.priority.name,
        'recurrence': t.recurrence.name,
        'isArchived': t.isArchived,
        'isDeleted': t.isDeleted,
        'tags': t.tags,
        'subTasks': t.subTasks.map((s) => {
          'id': s.id,
          'title': s.title,
          'isCompleted': s.isCompleted,
        }).toList(),
      }).toList();

      final jsonString = jsonEncode(taskList);
      
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/tasks_backup.json');
      await file.writeAsString(jsonString);

      await Share.shareXFiles([XFile(file.path)], text: 'My Task Tracker Backup');
    } catch (e) {
      print('Backup failed: $e');
    }
  }

  Future<List<Task>?> importTasks(String jsonString) async {
    try {
      final List<dynamic> decoded = jsonDecode(jsonString);
      return decoded.map((item) {
        return Task(
          id: item['id'],
          title: item['title'],
          description: item['description'] ?? '',
          category: TaskCategory.values.firstWhere((c) => c.name == item['category']),
          status: TaskStatus.values.firstWhere((s) => s.name == item['status']),
          isImportant: item['isImportant'] ?? false,
          createdAt: DateTime.parse(item['createdAt']),
          updatedAt: DateTime.parse(item['updatedAt']),
          dueDate: item['dueDate'] != null ? DateTime.parse(item['dueDate']) : null,
          completedAt: item['completedAt'] != null ? DateTime.parse(item['completedAt']) : null,
          priority: TaskPriority.values.firstWhere((p) => p.name == item['priority'], orElse: () => TaskPriority.medium),
          recurrence: RecurrenceType.values.firstWhere((r) => r.name == item['recurrence'], orElse: () => RecurrenceType.none),
          isArchived: item['isArchived'] ?? false,
          isDeleted: item['isDeleted'] ?? false,
          tags: List<String>.from(item['tags'] ?? []),
          subTasks: (item['subTasks'] as List? ?? []).map((s) => SubTask(
            id: s['id'],
            title: s['title'],
            isCompleted: s['isCompleted'] ?? false,
          )).toList(),
        );
      }).toList();
    } catch (e) {
      print('Import failed: $e');
      return null;
    }
  }

  Future<void> exportLeetCodeToPdf(LeetCodeProfile profile, List<LeetCodeQuestion> questions) async {
    try {
      final pdf = pw.Document();
      final now = DateTime.now();
      final dayFormat = DateFormat('yyyy-MM-dd HH:mm');

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          header: (pw.Context context) => pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('LeetCode Progress Report', 
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.orange)),
                pw.Text(dayFormat.format(now)),
              ],
            ),
          ),
          build: (pw.Context context) {
            return [
              pw.SizedBox(height: 20),
              _buildPdfLeetCodeProfile(profile),
              pw.SizedBox(height: 30),
              pw.Header(level: 1, text: 'Question Log', textStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18)),
              pw.SizedBox(height: 10),
              ..._buildPdfQuestionLog(questions),
            ];
          },
        ),
      );

      await Printing.sharePdf(bytes: await pdf.save(), filename: 'leetcode_stats_${profile.username}_${now.millisecondsSinceEpoch}.pdf');
    } catch (e) {
      print('LeetCode PDF Export failed: $e');
    }
  }

  pw.Widget _buildPdfLeetCodeProfile(LeetCodeProfile profile) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(15),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.orange200, width: 2),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Profile: ${profile.username}', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.Divider(color: PdfColors.orange100),
          pw.SizedBox(height: 10),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Total Solved', profile.totalSolved.toString()),
              _buildStatItem('Global Rank', '#${profile.globalRanking}'),
              _buildStatItem('Rating', profile.currentRating.toStringAsFixed(0)),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Easy', profile.easySolved.toString(), color: PdfColors.green),
              _buildStatItem('Medium', profile.mediumSolved.toString(), color: PdfColors.orange),
              _buildStatItem('Hard', profile.hardSolved.toString(), color: PdfColors.red),
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget _buildStatItem(String label, String value, {PdfColor? color}) {
    return pw.Column(
      children: [
        pw.Text(value, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: color)),
        pw.Text(label, style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
      ],
    );
  }

  List<pw.Widget> _buildPdfQuestionLog(List<LeetCodeQuestion> questions) {
    final sorted = questions..sort((a, b) => b.solvedAt.compareTo(a.solvedAt));
    
    return [
      pw.TableHelper.fromTextArray(
        headers: ['Date', 'Title', 'Difficulty', 'Tags'],
        data: sorted.map((q) => [
          DateFormat('MMM d, yyyy').format(q.solvedAt),
          q.title,
          q.difficulty.name.toUpperCase(),
          q.tags.take(2).join(', '),
        ]).toList(),
        headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
        headerDecoration: const pw.BoxDecoration(color: PdfColors.orange),
        cellHeight: 30,
        cellAlignments: {
          0: pw.Alignment.centerLeft,
          1: pw.Alignment.centerLeft,
          2: pw.Alignment.center,
          3: pw.Alignment.centerLeft,
        },
      ),
    ];
  }
}
