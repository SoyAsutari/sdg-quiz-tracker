import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import '../models/quiz.dart';
import 'login_screen.dart';
import 'tracker_screen.dart';

class QuizzCategoryScreen extends StatefulWidget {
  const QuizzCategoryScreen({super.key});

  @override
  State<QuizzCategoryScreen> createState() => _QuizzCategoryScreenState();
}

class _QuizzCategoryScreenState extends State<QuizzCategoryScreen> {
  int _selectedIndex = 0;
  final DatabaseHelper _db = DatabaseHelper();
  
  List<Quiz> _quizzes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadQuizzes();
  }

  Future<void> _loadQuizzes() async {
    final quizzes = await _db.getAllQuizzes();
    if (!mounted) return;
    setState(() {
      _quizzes = quizzes;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedIndex == 0 ? "Select a Quiz" : "My Tracker"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            tooltip: 'Logout',
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.quiz), label: 'Quizzes'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'My Tracker'),
        ],
      ),

      body: _selectedIndex == 0
          ? _buildQuizGrid()
          : const TrackerScreen(), 
    );
  }

  Widget _buildQuizGrid() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_quizzes.isEmpty) {
      return const Center(
        child: Text("No quizzes available yet.", style: TextStyle(color: Colors.grey)),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ), 
        itemCount: _quizzes.length, // NOW READS FROM DB
        itemBuilder: (context, index){
          final quiz = _quizzes[index];
          return Card(
            color: const Color(0xFF1C2341),
            child: GestureDetector(
              onTap: (){
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Starting ${quiz.title}...")),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.question_answer, size: 40, color: Color(0xFF46C2CB)),
                    const SizedBox(height: 12),
                    Text(
                      quiz.title, 
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      quiz.sdgName, 
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              )
            )
          );
        }
      ),
    );
  }
}