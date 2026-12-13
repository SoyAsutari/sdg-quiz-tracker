import '../models/quiz.dart';
import 'database_helper.dart';

/// Seeds demo quizzes into the database on first launch only.
/// Safe to call every startup — it does nothing if quizzes already exist.
Future<void> seedQuizzes() async {
  final db = DatabaseHelper();
  final existing = await db.getAllQuizzes();
  if (existing.isNotEmpty) return; // already seeded

  const seeds = [
    Quiz(
      id: 'Q001',
      title: 'Climate Change Basics',
      sdgName: 'SDG 13 · Climate Action',
      difficulty: 'Easy',
      description: 'Test your knowledge on SDG 13.',
    ),
    Quiz(
      id: 'Q002',
      title: 'Understanding Poverty',
      sdgName: 'SDG 1 · No Poverty',
      difficulty: 'Medium',
      description: 'Test your knowledge on SDG 1.',
    ),
    Quiz(
      id: 'Q003',
      title: 'Healthy Living',
      sdgName: 'SDG 3 · Good Health',
      difficulty: 'Easy',
      description: 'Test your knowledge on SDG 3.',
    ),
    Quiz(
      id: 'Q004',
      title: 'Quality Education',
      sdgName: 'SDG 4 · Quality Education',
      difficulty: 'Hard',
      description: 'Test your knowledge on SDG 4.',
    ),
    Quiz(
      id: 'Q005',
      title: 'Clean Water for Everyone',
      sdgName: 'SDG 6 · Clean Water',
      difficulty: 'Medium',
      description: 'Test your knowledge on SDG 6.',
    ),
  ];

  for (final q in seeds) {
    await db.insertQuiz(q);
  }
}