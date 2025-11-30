import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo/core/resources/appColors.dart';
import 'package:todo/features/home/data/model/task_model.dart';
import 'package:todo/features/home/presentation/cubit/task_cubit.dart';
import 'package:todo/features/home/presentation/cubit/task_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    context.read<TaskCubit>().loadTasks();
  }
  @override
  Widget build(BuildContext context) {
    final taskCubit = context.read<TaskCubit>();
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalAddTodoBox(context);
        },
        child: const Icon(Icons.add),
      ),
      appBar: AppBar(
        title: Text('ToDo', style: TextStyle(color: AppColors.whiteColor)),
        centerTitle: true,
        backgroundColor: AppColors.primaryColor,
      ),
      body: BlocBuilder<TaskCubit, TaskState>(
        builder: (context, state) {
          if (state is TaskLoading) {
            return Center(child: CircularProgressIndicator());
          } else if (state is TaskError) {
            return Center(child: Text(state.error));
          } else if (state is TaskSuccess) {
            if (state.tasks.isEmpty) {
              return Center(child: Text("There is no data to show"));
            }
            return ListView.builder(
              itemCount: state.tasks.length,
              itemBuilder: (context, index) {
                final todo = state.tasks[index];
                return Container(
                  margin: EdgeInsets.symmetric(vertical: 5, horizontal: 20),
                  child: Card(
                    elevation: 3,
                    shadowColor: AppColors.primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.0),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ListTile(
                          title: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                todo.title,
                                style: TextStyle(
                                  color: todo.completed
                                      ? AppColors.redColor
                                      : AppColors.blackColor,
                                  decoration: todo.completed
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                              ),
                              Text(todo.desc, style: TextStyle(
                                color: todo.completed
                                    ? AppColors.redColor
                                    : AppColors.blackColor,
                                decoration: todo.completed
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),),
                            ],
                          ),
                          leading: Checkbox(
                            value: todo.completed,
                            onChanged: (value) => taskCubit.toggleComplete(todo),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 25,
                                child: IconButton(
                                  onPressed: () {
                                    showModalEditTodoBox(context, todo);
                                    //taskCubit.updateTask(todo);
                                  },
                                  icon: Icon(Icons.edit),
                                ),
                              ),
                              SizedBox(
                                width: 25,
                                child: IconButton(
                                  onPressed: () {
                                    showModalDelete(context, todo);
                                    //taskCubit.deleteTask(todo.id);
                                  },
                                  icon: Icon(Icons.delete),
                                  color: AppColors.redColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }
          return Center(child: Text('No Tasks Available'));
        },
      ),
    );
  }

  void showModalDelete(BuildContext context, todo) {
    final taskCubit = context.read<TaskCubit>();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Delete Task', textAlign: TextAlign.center, style: TextStyle(color: AppColors.primaryColor),),
          content: SizedBox(
            height: 120,
            child: Column(
              children: [
                Text("Are you sure that you want to delete this task from your list ?"),
                SizedBox(height: 20),
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      BlocProvider(
                        create: (context) => TaskCubit(),
                        child: ElevatedButton(
                          onPressed: () {
                            taskCubit.deleteTask(todo.id);
                            Navigator.of(context).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryColor,
                          ),
                          child: Text(
                            'Delete',
                            style: TextStyle(color: AppColors.whiteColor),
                          ),
                        ),
                      ),
                      SizedBox(width: 20),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: Text('Cancel'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void showModalAddTodoBox(BuildContext context) {
    final taskCubit = context.read<TaskCubit>();
    final TextEditingController titleController = TextEditingController();
    final TextEditingController descController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Add Task', style: TextStyle(color: AppColors.primaryColor),),
          content: SizedBox(
            height: 180,
            child: Column(
              children: [
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    hintText: 'Task Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 20),
                TextField(
                  maxLines: 2,
                  controller: descController,
                  decoration: InputDecoration(
                    hintText: 'Task Description',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            BlocProvider(
              create: (context) => TaskCubit(),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final newTask = TaskModel(
                      id: DateTime.now().microsecondsSinceEpoch.toString(),
                      title: titleController.text,
                      desc: descController.text,
                    );
                    taskCubit.addTask(newTask);
                    titleController.clear();
                    descController.clear();
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                  ),
                  child: Text(
                    'Add',
                    style: TextStyle(color: AppColors.whiteColor),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void showModalEditTodoBox(BuildContext context, todo) {
    final taskCubit = context.read<TaskCubit>();
    final TextEditingController titleController = TextEditingController(text: todo.title);
    final TextEditingController descController = TextEditingController(text: todo.desc);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Edit Task', style: TextStyle(color: AppColors.primaryColor),),
          content: SizedBox(
            height: 180,
            child: Column(
              children: [
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    hintText: 'Task Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 20),
                TextField(
                  maxLines: 2,
                  controller: descController,
                  decoration: InputDecoration(
                    hintText: 'Task Description',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            BlocProvider(
              create: (context) => TaskCubit(),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final newTask = TaskModel(
                      id: todo.id,
                      title: titleController.text,
                      desc: descController.text,
                    );
                    taskCubit.updateTask(newTask);
                    titleController.clear();
                    descController.clear();
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                  ),
                  child: Text(
                    'Edit',
                    style: TextStyle(color: AppColors.whiteColor),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
