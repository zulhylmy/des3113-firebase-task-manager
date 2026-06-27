import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TaskService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get userId {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('No logged in user');
    }

    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get taskCollection {
    return _firestore.collection('users').doc(userId).collection('tasks');
  }

  Future<void> addTask({
    required String title,
    required String description,
  }) async {
    await taskCollection.add({
      'title': title.trim(),
      'description': description.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getTasks() {
    return taskCollection.orderBy('createdAt', descending: true).snapshots();
  }

  Future<void> updateTask({
    required String taskId,
    required String title,
    required String description,
  }) async {
    await taskCollection.doc(taskId).update({
      'title': title.trim(),
      'description': description.trim(),
    });
  }

  Future<void> deleteTask(String taskId) async {
    await taskCollection.doc(taskId).delete();
  }
}