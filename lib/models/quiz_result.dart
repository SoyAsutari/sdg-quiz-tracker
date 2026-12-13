class QuizResult {
  final int? id;            // auto-increment PK, null before insert
  final String quizId;      // FK → quizzes.id
  final int score;
  final int totalQuestions;
  final DateTime completedAt;

  // Display-only fields (filled by JOIN query, not stored here)
  final String? title;
  final String? sdgName;

  const QuizResult({
    this.id,
    required this.quizId,
    required this.score,
    required this.totalQuestions,
    required this.completedAt,
    this.title,
    this.sdgName,
  });

  double get percentage =>
      totalQuestions == 0 ? 0 : score / totalQuestions * 100;

  Map<String, dynamic> toMap() => {
        'quiz_id': quizId,
        'score': score,
        'total_questions': totalQuestions,
        'completed_at': completedAt.toIso8601String(),
      };

  factory QuizResult.fromMap(Map<String, dynamic> map) => QuizResult(
        id: map['id'] as int?,
        quizId: map['quiz_id'] as String,
        score: map['score'] as int,
        totalQuestions: map['total_questions'] as int,
        completedAt: DateTime.parse(map['completed_at'] as String),
        title: map['title'] as String?,
        sdgName: map['sdg_name'] as String?,
      );
}