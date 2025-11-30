// ignore_for_file: public_member_api_docs, sort_constructors_first
class TaskModel {
  final String id;
  final String title;
  final String desc;
  final bool completed;

  TaskModel({
    required this.id,
    required this.title,
    required this.desc,
    this.completed = false,
  });

  TaskModel copyWith({
    String? id,
    String? title,
    String? desc,
    bool? completed,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      desc: desc ?? this.desc,
      completed: completed ?? this.completed,
    );
  }

  factory TaskModel.fromMap(String id, Map<String, dynamic> data) {
    return TaskModel(
      id: data['id'] ?? '',
      title: data['title'] ?? '',
      desc: data['desc'] ?? '',
      completed: data['completed'] ?? false,
    );
  }
}

// TaskModel ToggleCompleted() {
//   return TaskModel(id: id, title: title, desc: desc, completed: !completed);
// }
