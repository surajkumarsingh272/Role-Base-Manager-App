import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';

class TaskService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<TaskModel>> getAllTasks() {
    return _firestore.collection("tasks").snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => TaskModel.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  Stream<List<TaskModel>> getEmployeeTasks(String uid) {
    return _firestore
        .collection("tasks")
        .where("assignedTo", isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => TaskModel.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  Future<void> createTask(TaskModel task) async {
    await _firestore.collection("tasks").add(task.toMap());
  }

  Future<void> updateStatus(String id, String status) async {
    await _firestore.collection("tasks").doc(id).update({
      "status": status,
    });
  }

  Future<void> deleteTask(String id) async {
    await _firestore.collection("tasks").doc(id).delete();
  }

  Future<void> updateTask(TaskModel task) async {
    await _firestore
        .collection("tasks")
        .doc(task.id)
        .update(task.toMap());
  }

  Future<void> addComment(String taskId, String comment) async {
    final doc = _firestore.collection("tasks").doc(taskId);
    final snapshot = await doc.get();
    List<String> comments = List<String>.from(snapshot.data()?['comments'] ?? []);
    comments.add(comment);
    await doc.update({'comments': comments});
  }
}
