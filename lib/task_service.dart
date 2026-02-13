import 'package:dcli/dcli.dart';
import 'database_helper.dart';
import 'task_model.dart';

class TaskService {
  final _dbHelper = DatabaseHelper();

  // 1. ADD TASK
  void addTask(String subject, String topic, int priority) {
    final stmt = _dbHelper.db.prepare(
      'INSERT INTO tasks (subject, topic, priority) VALUES (?, ?, ?)'
    );
    stmt.execute([subject, topic, priority]);
    stmt.dispose();
    print(green('Success! Added topic: "$topic" in $subject'));
  }

  // 2. MARK AS STUDIED (Complete/Revise)
  void markStudied(int id) {
    final now = DateTime.now().millisecondsSinceEpoch;
    
    // Pehle check karo current status
    final result = _dbHelper.db.select('SELECT revision_count FROM tasks WHERE id = ?', [id]);
    if(result.isEmpty) {
      print(red('Task ID $id not found!'));
      return;
    }
    
    int currentRev = result.first['revision_count'];

    // Update Query: Status Done, Increase Revision Count, Update Time
    final stmt = _dbHelper.db.prepare(
      '''UPDATE tasks 
         SET status = 'Done', 
             last_studied = ?, 
             revision_count = ? 
         WHERE id = ?'''
    );
    
    stmt.execute([now, currentRev + 1, id]);
    stmt.dispose();
    print(green('Great job! Topic Studied. Revision Count: ${currentRev + 1}'));
  }

  // 3. SHOW ALL TASKS (Dashboard)
  void listAll() {
    final result = _dbHelper.db.select('SELECT * FROM tasks');
    
    if (result.isEmpty) {
      print(yellow('No tasks found. Use "add" to start your journey!'));
      return;
    }

    print(white('Your Adhikari Study Plan:', bold: true));
    
    // Table Header
    print('-' * 60);
    print('${"ID".padRight(5)} | ${"Subject".padRight(15)} | ${"Topic".padRight(20)} | ${"Rev".padRight(5)} | ${"Status"}');
    print('-' * 60);

    for (final row in result) {
      final t = StudyTask.fromRow(row);
      final color = t.status == 'Done' ? green : red;
      
      print(
        '${t.id.toString().padRight(5)} | '
        '${t.subject.padRight(15)} | '
        '${t.topic.padRight(20)} | '
        '${t.revisionCount.toString().padRight(5)} | '
        '${color(t.status)}'
      );
    }
    print('-' * 60);
  }

  // 4. INTELLIGENT REVISION ALGORITHM
  void showDueRevisions() {
    final result = _dbHelper.db.select("SELECT * FROM tasks WHERE status = 'Done'");
    final now = DateTime.now();
    bool found = false;

    print(blue('\n--- Topics Due for Revision ---\n', bold: true));

    for (final row in result) {
      final t = StudyTask.fromRow(row);
      if (t.lastStudied == null) continue;

      final daysDiff = now.difference(t.lastStudied!).inDays;
      bool due = false;

      // Spaced Repetition Logic
      // Rev 1 (First time padha): Revise after 1 day
      // Rev 2: Revise after 3 days
      // Rev 3+: Revise after 7 days
      if (t.revisionCount == 1 && daysDiff >= 1) due = true;
      else if (t.revisionCount == 2 && daysDiff >= 3) due = true;
      else if (t.revisionCount > 2 && daysDiff >= 7) due = true;

      if (due) {
        found = true;
        print(red('ID: ${t.id} - ${t.subject}: ${t.topic} (Studied $daysDiff days ago)'));
      }
    }

    if (!found) {
      print(green('No pending revisions! You are up to date.'));
    }
  }
}

