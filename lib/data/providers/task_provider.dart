import 'package:flutter/material.dart';
import '../../models/task_model.dart';
import '../../services/task_service.dart';


class TaskProvider extends ChangeNotifier {

  final TaskService _taskService = TaskService();

  Stream<List<TaskModel>> getAllTasks() {
    return _taskService.getAllTasks();
  }

  Stream<List<TaskModel>> getEmployeeTasks(String uid) {
    return _taskService.getEmployeeTasks(uid);
  }

  Future<void> createTask(TaskModel task) async {
    await _taskService.createTask(task);
  }

  Future<void> updateStatus(String id, String status) async {
    await _taskService.updateStatus(id, status);
  }

  Future<void> deleteTask(String id) async {
    await _taskService.deleteTask(id);
  }

  Future<void> updateTask(TaskModel task) async {
    await _taskService.updateTask(task);
  }
  Future<void> deleteTaskById(String id) async {
      await _taskService.deleteTask(id);
      notifyListeners();

  }

  Future<void> addComment(String taskId, String comment) async {
    await _taskService.addComment(taskId, comment);
    notifyListeners();
  }

}
