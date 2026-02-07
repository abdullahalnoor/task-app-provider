import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/task_model.dart';
import '../app_url.dart';
import 'auth_provider.dart';

class TaskProvider extends ChangeNotifier {
  final AuthProvider authProvider;

  TaskProvider({required this.authProvider});

  List<TaskModel> _tasks = [];
  Map<String, int> _statusCount = {};
  bool _isLoading = false;
  String? _error;

  List<TaskModel> get tasks => _tasks;
  Map<String, int> get statusCount => _statusCount;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Map<String, String> get _headers => {
        "token": authProvider.token!,
        "Content-Type": "application/json",
      };

  Future<void> fetchTasks(String status) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await http.get(
        Uri.parse("${AppUrl.listTaskByStatus}/$status"),
        headers: _headers,
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        _tasks =
            List<TaskModel>.from(data['data'].map((e) => TaskModel.fromJson(e)));
      } else {
        _error = 'Failed to fetch tasks';
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addTask(String title, String description) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await http.post(
        Uri.parse(AppUrl.createTask),
        headers: _headers,
        body: jsonEncode({"title": title, "description": description, "status": "New"}),
      );

      if (res.statusCode == 200) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = 'Failed to add task';
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> updateTaskStatus(String id, String status) async {
    try {
      await http.get(
        Uri.parse("${AppUrl.updateTaskStatus}/$id/$status"),
        headers: _headers,
      );
      await fetchTasks(status); // refresh tasks after update
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await http.get(
        Uri.parse("${AppUrl.deleteTask}/$id"),
        headers: _headers,
      );
      _tasks.removeWhere((task) => task.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> fetchStatusCount() async {
    try {
      final res = await http.get(Uri.parse(AppUrl.taskStatusCount), headers: _headers);
      final data = jsonDecode(res.body);

      _statusCount = {};
      for (var item in data['data']) {
        _statusCount[item['_id']] = item['sum'];
      }

      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<bool> updateTask(
  String id,
  String title,
  String description,
  String status,
) async {
  _isLoading = true;
  _error = null;
  notifyListeners();

  try {
    final res = await http.post(
      Uri.parse("${AppUrl.updateTask}/$id"),
      headers: _headers,
      body: jsonEncode({
        "title": title,
        "description": description,
        "status": status,
      }),
    );

    if (res.statusCode == 200) {
      // Optional: refresh list after update
      await fetchTasks(status);

      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _error = 'Failed to update task';
    }
  } catch (e) {
    _error = e.toString();
  }

  _isLoading = false;
  notifyListeners();
  return false;
}

}
