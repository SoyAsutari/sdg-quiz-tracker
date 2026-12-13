import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import '../models/quiz.dart';
import '../utils/validators.dart';
import '../theme/app_theme.dart';

class CreateEditItemScreen extends StatefulWidget {
  // If this is null, we are Creating. If it has a quiz, we are Editing.
  final Quiz? quizToEdit;

  const CreateEditItemScreen({super.key, this.quizToEdit});

  @override
  State<CreateEditItemScreen> createState() => _CreateEditItemScreenState();
}

class _CreateEditItemScreenState extends State<CreateEditItemScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;
  String? _selectedSdg;
  String _selectedDifficulty = 'Easy';

  final List<Map<String, String>> _sdgList = [
    {'id': '1', 'title': 'No Poverty'},
    {'id': '2', 'title': 'Zero Hunger'},
    {'id': '3', 'title': 'Good Health & Well-Being'},
    {'id': '4', 'title': 'Quality Education'},
    {'id': '13', 'title': 'Climate Action'},
  ];

  bool get isEditing => widget.quizToEdit != null;

  @override
  void initState() {
    super.initState();
    // If we are editing, fill the text fields with the existing quiz data
    _titleController = TextEditingController(text: isEditing ? widget.quizToEdit!.title : '');
    _descController = TextEditingController(text: isEditing ? widget.quizToEdit!.description ?? '' : '');
    _selectedDifficulty = isEditing ? widget.quizToEdit!.difficulty : 'Easy';

    if (isEditing) {
      // Find the SDG ID from the saved string (e.g., "SDG 13 · Climate Action")
      final savedSdgString = widget.quizToEdit!.sdgName;
      for (var sdg in _sdgList) {
        if (savedSdgString.contains('SDG ${sdg['id']}')) {
          _selectedSdg = sdg['id'];
          break;
        }
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

   Future<void> _saveItem() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_selectedSdg == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an SDG category')),
      );
      return;
    }

    final sdgTitle = _sdgList.firstWhere((s) => s['id'] == _selectedSdg)['title']!;
    
    final quiz = Quiz(
      id: isEditing ? widget.quizToEdit!.id : 'Q${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      sdgName: 'SDG $_selectedSdg · $sdgTitle',
      difficulty: _selectedDifficulty,
      description: _descController.text.trim(),
    );

    try {
      if (isEditing) {
        await DatabaseHelper().updateQuiz(quiz);
      } else {
        await DatabaseHelper().insertQuiz(quiz);
      }
      print("DEBUG: Successfully saved quiz: ${quiz.title}"); // <-- ADD THIS
    } catch (e) {
      print("=========== SAVE ERROR: $e ==========="); // <-- ADD THIS
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isEditing ? 'Quiz updated!' : 'Quiz created!')),
    );
    
    Navigator.pop(context, true); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Quiz Item' : 'Create Quiz Item'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C2341),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade800),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(labelText: 'Quiz Title'),
                      validator: Validators.title,
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _descController,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Description'),
                      validator: Validators.description,
                    ),
                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      value: _selectedDifficulty,
                      decoration: const InputDecoration(labelText: 'Difficulty'),
                      items: ['Easy', 'Medium', 'Hard'].map((String val) {
                        return DropdownMenuItem(value: val, child: Text(val));
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedDifficulty = val!),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Text(
                'Select SDG Category',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),

              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _sdgList.length,
                itemBuilder: (context, index) {
                  final sdg = _sdgList[index];
                  final isSelected = _selectedSdg == sdg['id'];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: InkWell(
                      onTap: () => setState(() => _selectedSdg = sdg['id']),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSelected ? AppTheme.primaryBlue.withOpacity(0.1) : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? AppTheme.primaryBlue : Colors.grey.shade300,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: isSelected ? AppTheme.primaryBlue : Colors.grey.shade300,
                              foregroundColor: Colors.white,
                              child: Text(sdg['id']!),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                sdg['title']!,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  color: isSelected ? AppTheme.primaryBlue : Colors.black87,
                                ),
                              ),
                            ),
                            if (isSelected) const Icon(Icons.check_circle, color: AppTheme.primaryBlue),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: _saveItem,
                child: Text(isEditing ? 'Update Item' : 'Create Item'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}