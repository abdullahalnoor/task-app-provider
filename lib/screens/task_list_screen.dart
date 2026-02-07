import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../providers/auth_provider.dart';
import 'add_task_screen.dart';
import 'update_task_screen.dart';
import 'update_profile_screen.dart';
import 'login_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  String status = "New";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    await taskProvider.fetchTasks(status);
    await taskProvider.fetchStatusCount();
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: SafeArea(
        child: Column(
          children: [
            header(authProvider),
            summary(taskProvider),
            Expanded(
              child: taskProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: taskProvider.tasks.length,
                      itemBuilder: (_, i) => taskCard(taskProvider.tasks[i]),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF27AE60),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTaskScreen()),
          );
          _loadData();
        },
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: nav(),
    );
  }

  // ------------------- Header -------------------
  Widget header(AuthProvider authProvider) => Container(
        padding: const EdgeInsets.all(16),
        color: const Color(0xFF27AE60),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: const [
                CircleAvatar(radius: 22),
                SizedBox(width: 12),
                Text(
                  "Task Dashboard",
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ],
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.person, color: Colors.white),
                  tooltip: "Edit Profile",
                  onPressed: () async {
                    if (authProvider.user != null) {
                      final updated = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              UpdateProfileScreen(user: authProvider.user!),
                        ),
                      );
                      if (updated == true) {
                        await authProvider.loadUserData();
                      }
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  tooltip: "Sign Out",
                  onPressed: () async {
                    await authProvider.logout();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      );

  // ------------------- Summary -------------------
  Widget summary(TaskProvider taskProvider) => Container(
        padding: const EdgeInsets.all(12),
        color: const Color(0xFF27AE60),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            box("Canceled", taskProvider),
            box("Completed", taskProvider),
            box("Progress", taskProvider),
            box("New", taskProvider),
          ],
        ),
      );

  Widget box(String s, TaskProvider provider) => Container(
        width: 75,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              "${provider.statusCount[s] ?? 0}",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(s, style: const TextStyle(fontSize: 10)),
          ],
        ),
      );

  // ------------------- Task Card -------------------
  Widget taskCard(task) => Card(
        child: ListTile(
          title: Text(task.title),
          subtitle: Text(task.description),
          onTap: () async {
            final updated = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => UpdateTaskScreen(task: task)),
            );
            if (updated == true) _loadData();
          },
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<String>(
                value: task.status,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: "New", child: Text("New")),
                  DropdownMenuItem(value: "Progress", child: Text("Progress")),
                  DropdownMenuItem(value: "Completed", child: Text("Completed")),
                  DropdownMenuItem(value: "Canceled", child: Text("Canceled")),
                ],
                onChanged: (v) async {
                  final taskProvider =
                      Provider.of<TaskProvider>(context, listen: false);
                  await taskProvider.updateTaskStatus(task.id, v!);
                  _loadData();
                },
              ),
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.green),
                onPressed: () async {
                  final updated = await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => UpdateTaskScreen(task: task)),
                  );
                  if (updated == true) _loadData();
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () async {
                  final taskProvider =
                      Provider.of<TaskProvider>(context, listen: false);
                  await taskProvider.deleteTask(task.id);
                  _loadData();
                },
              ),
            ],
          ),
        ),
      );

  // ------------------- Bottom Nav -------------------
  BottomNavigationBar nav() => BottomNavigationBar(
        currentIndex: ["New", "Completed", "Canceled", "Progress"].indexOf(status),
        onTap: (i) {
          status = ["New", "Completed", "Canceled", "Progress"][i];
          _loadData();
        },
        selectedItemColor: const Color(0xFF27AE60),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.add), label: "New"),
          BottomNavigationBarItem(icon: Icon(Icons.done), label: "Completed"),
          BottomNavigationBarItem(icon: Icon(Icons.close), label: "Canceled"),
          BottomNavigationBarItem(icon: Icon(Icons.refresh), label: "Progress"),
        ],
      );
}
