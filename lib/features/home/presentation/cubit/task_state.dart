import 'package:todo/features/home/data/model/task_model.dart';

abstract class TaskState {}

class TaskInit extends TaskState {}

class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState{}

class TaskSuccess extends TaskState {
  final List<TaskModel> tasks;
  TaskSuccess(this.tasks);
}

class TaskError extends TaskState {
  final String error;
  TaskError(this.error);
}
