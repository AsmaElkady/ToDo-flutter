import 'package:todo/features/home/data/model/task_model.dart';

abstract class TaskRepositories {
  Future<List<TaskModel>> getTask();

  Future<void> addTask(TaskModel task);
  Future<void> editTask(TaskModel task);
  Future<void> deleteTask(TaskModel task);
}
