import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:todo/features/home/data/model/task_model.dart';
import 'package:todo/features/home/presentation/cubit/task_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TaskCubit extends Cubit<TaskState> {
  TaskCubit() : super(TaskInit());

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  Future<void> loadTasks() async {
    emit(TaskLoading());
    print('loaaaad');
    try {
      final snapshot = await _firestore.collection('tasks').get();
      final tasks = snapshot.docs
          .map((doc) => TaskModel.fromMap(doc.id, doc.data()))
          .toList();
      print(tasks);
      emit(TaskSuccess(tasks));
    } on FirebaseException catch (e) {
      print(e.toString());
      emit(TaskError(e.message ?? "Unable to load data"));
    }
  }

  Future<void> addTask(TaskModel task) async {
    emit(TaskLoading());
    try {
      final docRef = await _firestore.collection('tasks').doc(task.id);
      await docRef.set({
        'id': task.id,
        'title': task.title,
        'desc': task.desc,
        'completed': task.completed,
      });

      await loadTasks();
    } on FirebaseException catch (e) {
      emit(TaskError(e.message ?? "Unable to add task"));
    }
  }

  Future<void> deleteTask(String id) async {
    print(id);
    if (id == null || id!.isEmpty) {
      print("Error: Attempted to delete task with null or empty ID.");
      emit(TaskError("Task ID is missing. Cannot delete."));
      return;
    }

    emit(TaskLoading());
    try {
      await _firestore.collection('tasks').doc(id).delete();
      await loadTasks();
    } on FirebaseException catch (e) {
      emit(TaskError(e.message ?? "Unable to delete task"));
    }
  }

  Future<void> updateTask(TaskModel task) async {
    emit(TaskLoading());
    try {
      final docRef = _firestore.collection('tasks').doc(task.id);
      await docRef.update({
        'title': task.title,
        'desc': task.desc,
        'completed': task.completed,
      });
      await loadTasks();
    } on FirebaseException catch (e) {
      emit(TaskError(e.message ?? "Unable to update task"));
    }
  }

  Future<void> toggleComplete(TaskModel task) async {
    emit(TaskLoading());
    try {
      final docRef = _firestore.collection('tasks').doc(task.id);
      await docRef.update({'completed': !task.completed});
      await loadTasks();
    } on FirebaseException catch (e) {
      emit(TaskError(e.message ?? "Unable to change data"));
    }
  }
}
