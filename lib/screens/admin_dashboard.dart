import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import '../models/quiz.dart';
import '../models/user.dart';
import 'create_edit_item_screen.dart';
import 'login_screen.dart';
import 'tracker_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;
  final DatabaseHelper _db = DatabaseHelper();
  
  List<Quiz> _quizzes = [];
  List<User> _users = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

      Future<void> _loadData() async {
    try {
      final quizzes = await _db.getAllQuizzes();
      final users = await _db.getAllUsers();
      
      // ADD THIS PRINT LINE:
      print("DEBUG: Found ${quizzes.length} quizzes and ${users.length} users in DB.");
      
      if (!mounted) return;
      setState(() {
        _quizzes = quizzes;
        _users = users;
        _loading = false;
      });
    } catch (e) {
      print("=========== DATABASE ERROR: $e ===========");
      if (!mounted) return;
      setState(() => _loading = false); 
    }
  }

  Future<void> _deleteQuiz(String id) async {
    await _db.deleteQuiz(id);
    _loadData(); // Refresh everything
  }

  Future<void> _deleteUser(int id) async {
    await _db.deleteUser(id);
    _loadData(); // Refresh everything
  }

  Future<void> _openCreateQuiz() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CreateEditItemScreen()),
    );
    if (created == true) _loadData();
  }

  Future<void> _openEditQuiz(Quiz quiz) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CreateEditItemScreen(quizToEdit: quiz)),
    );
    if (updated == true) _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedIndex == 0 
            ? "Quizzes" 
            : _selectedIndex == 1 
                ? "Registered Users" 
                : "Tracker"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            tooltip: 'Logout',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Logout"),
                  content: const Text("Are you sure you want to logout?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancel"),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                          (route) => false,
                        );
                      },
                      child: const Text("Logout", style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      
      // 3 TABS NOW
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Quizzes'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Users'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Tracker'),
        ],
      ),
      
      // Body Switcher
      body: _selectedIndex == 0 
          ? _buildQuizTab() 
          : _selectedIndex == 1 
              ? _buildUsersTab() 
              : const TrackerScreen(),
      
      // Only show FAB on Quizzes tab
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF7C4DFF),
              onPressed: _openCreateQuiz,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildQuizTab() {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return Column(
      children: [
        // Stats Header
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1C2341),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade800),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  const Text("Total Quizzes", style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 8),
                  Text(
                    "${_quizzes.length}",
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF46C2CB)),
                  ),
                ],
              ),
              Column(
                children: [
                  const Text("Active Users", style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 8),
                  Text(
                    "${_users.length}", // Now reads from DB!
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF7C4DFF)),
                  ),
                ],
              ),
            ],
          ),
        ),
        
        // Quiz List
        Expanded(
          child: _quizzes.isEmpty
              ? const Center(
                  child: Text("No quizzes yet. Tap + to add one.", style: TextStyle(color: Colors.grey)),
                )
              : ListView.builder(
                  itemCount: _quizzes.length,
                  itemBuilder: (context, index) {
                    final quiz = _quizzes[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      color: const Color(0xFF1C2341),
                      child: ListTile(
                        onTap: () => _openEditQuiz(quiz), // TAP TO EDIT
                        leading: const Icon(Icons.question_answer, color: Color(0xFF46C2CB)),
                        title: Text(quiz.title),
                        subtitle: Text('${quiz.sdgName} · ${quiz.difficulty}', style: const TextStyle(color: Colors.grey)),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteQuiz(quiz.id),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildUsersTab() {
    if (_loading) return const Center(child: CircularProgressIndicator());

    if (_users.isEmpty) {
      return const Center(
        child: Text("No users registered yet.", style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView.builder(
      itemCount: _users.length,
      itemBuilder: (context, index) {
        final user = _users[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: const Color(0xFF1C2341),
          child: ListTile(
            leading: const Icon(Icons.person, color: Color(0xFF46C2CB)),
            title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(user.email, style: const TextStyle(color: Colors.grey)),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteUser(user.id!),
            ),
          ),
        );
      },
    );
  }
}