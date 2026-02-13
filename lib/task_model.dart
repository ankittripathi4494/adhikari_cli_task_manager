class StudyTask {
  final int? id;
  final String subject;
  final String topic;
  final String status;
  final int revisionCount;
  final DateTime? lastStudied;
  final int priority;

  StudyTask({
    this.id,
    required this.subject,
    required this.topic,
    this.status = 'Pending',
    this.revisionCount = 0,
    this.lastStudied,
    this.priority = 2,
  });

  // Factory constructor to create a Task from SQL Row
  factory StudyTask.fromRow(Map<String, dynamic> row) {
    return StudyTask(
      id: row['id'],
      subject: row['subject'],
      topic: row['topic'],
      status: row['status'],
      revisionCount: row['revision_count'],
      // Agar 0 hai (null), toh null return karo, warna DateTime convert karo
      lastStudied: row['last_studied'] == 0 
          ? null 
          : DateTime.fromMillisecondsSinceEpoch(row['last_studied']),
      priority: row['priority'],
    );
  }
}

