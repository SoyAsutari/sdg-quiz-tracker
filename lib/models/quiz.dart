class Quiz {
  final String id;
  final String title;
  final String sdgName;
  final String difficulty;
  final String? description;

  const Quiz({
    required this.id,
    required this.title,
    required this.sdgName,
    required this.difficulty,
    this.description,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'sdg_name': sdgName,
        'difficulty': difficulty,
        'description': description,
      };

  factory Quiz.fromMap(Map<String, dynamic> map) => Quiz(
        id: map['id'] as String,
        title: map['title'] as String,
        sdgName: map['sdg_name'] as String,
        difficulty: map['difficulty'] as String,
        description: map['description'] as String?,
      );
}