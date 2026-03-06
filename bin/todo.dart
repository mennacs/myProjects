import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

class Task {
  String? createdAt;
  String? discription;
  int? id;
  String? imagePath;
  String? title;

  Task({this.createdAt, this.discription, this.id, this.imagePath, this.title});

  Task.fromJson(Map<String, dynamic> json) {
    createdAt = json['created_at'];
    discription = json['description'];
    id = json['id'];
    imagePath = json['image_path'];
    title = json['title'];
  }

  Map<String, dynamic> toJson() {
    return {
      'created_at': createdAt,
      'description': discription,
      'id': id,
      'image_path': imagePath,
      'title': title,
    };
  }
}

var dio = Dio(
  BaseOptions(baseUrl: 'https://ntitodo-production-779a.up.railway.app/api/'),
);

void displayAuthMenu() {
  print('1. login');
  print('2. register');
  print('3. exit');
}

void displayTasksMenu() {
  print('1. get tasks');
  print('2. add task');
  print('3. update task');
  print('4. delete task');
  print('5. exit');
}

T userInput<T>(T? Function(String input) validator) {
  while (true) {
    String input = stdin.readLineSync() ?? "";
    T? result = validator(input);
    if (result != null) {
      return result;
    }
  }
}

String? validateNonEmpty(String input) {
  if (input.isNotEmpty) {
    return input;
  }
  return null;
}

Future<Either<String, Map<String, dynamic>>> login() async {
  print("Enter username");
  String username = userInput(validateNonEmpty);

  print("Enter password");
  String password = userInput(validateNonEmpty);

  try {
    var loginResponse = await dio.post(
      'login',
      data: FormData.fromMap({'username': username, 'password': password}),
    );

    var successResponse = loginResponse.data as Map<String, dynamic>;
    return Right(successResponse);
  } catch (e) {
    if (e is DioException) {
      var errorResponse = e.response?.data as Map<String, dynamic>;
      return Left(errorResponse['message'] ?? 'Unknown error');
    } else {
      return Left('An Error occurred.\nTry again later');
    }
  }
}

Future<Either<String, String>> register() async {
  print("Enter username");
  String username = userInput(validateNonEmpty);

  print("Enter password");
  String password = userInput(validateNonEmpty);

  try {
    var registerResponse = await dio.post(
      'register',
      data: FormData.fromMap({'username': username, 'password': password}),
    );

    var successResponse = registerResponse.data as Map<String, dynamic>;
    return Right(successResponse['message'] ?? 'Registration successful');
  } catch (e) {
    if (e is DioException) {
      var errorResponse = e.response?.data as Map<String, dynamic>;
      return Left(errorResponse['message'] ?? 'Unknown error');
    } else {
      return Left('An Error occurred.\nTry again later');
    }
  }
}

Future<Either<String, List<Task>>> getTasks(String accessToken) async {
  try {
    var tasksResponse = await dio.get(
      'my_tasks',
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );

    var response = tasksResponse.data as Map<String, dynamic>;

    List<Task> tasks = [];

    for (var taskJson in response['tasks']) {
      tasks.add(Task.fromJson(taskJson));
    }

    return Right(tasks);
  } catch (e) {
    if (e is DioException) {
      var errorResponse = e.response?.data as Map<String, dynamic>;
      return Left(errorResponse['message'] ?? 'Unknown error');
    } else {
      return Left('An Error occurred.\nTry again later');
    }
  }
}

Future<Either<String, String>> addTask(String accessToken) async {
  print("Enter task title");
  String newTitle = userInput(validateNonEmpty);

  print("Enter task description");
  String newDescription = userInput(validateNonEmpty);

  Task newTask = Task(title: newTitle, discription: newDescription);

  try {
    var addResponse = await dio.post(
      'new_task',
      data: FormData.fromMap(newTask.toJson()),
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );

    var response = addResponse.data as Map<String, dynamic>;

    return Right(response['message'] ?? 'Task added successfully');
  } catch (e) {
    if (e is DioException) {
      var errorResponse = e.response?.data as Map<String, dynamic>;
      return Left(errorResponse['message'] ?? 'Unknown error');
    } else {
      return Left('An Error occurred.\nTry again later');
    }
  }
}

Future<Either<String, Map<String, dynamic>>> updateTask(
  String accessToken,
) async {
  print("Enter task id");

  int taskId = userInput((String input) {
    int? choice = int.tryParse(input);
    if (choice != null) {
      if (choice > 0) {
        return choice;
      }
    }
    return null;
  });

  print("Enter new title");
  String newTitle = userInput(validateNonEmpty);

  print("Enter new description");
  String newDescription = userInput(validateNonEmpty);

  try {
    var updateResponse = await dio.put(
      'tasks/$taskId',
      data: FormData.fromMap({
        'title': newTitle,
        'description': newDescription,
      }),
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );

    return Right(updateResponse.data as Map<String, dynamic>);
  } catch (e) {
    if (e is DioException) {
      var errorResponse = e.response?.data as Map<String, dynamic>;
      return Left(errorResponse['message'] ?? 'Unknown error');
    } else {
      return Left('An Error occurred.\nTry again later');
    }
  }
}

Future<Either<String, String>> deleteTask(String accessToken) async {
  print("Enter task id");

  int taskId = userInput((String input) {
    int? id = int.tryParse(input);
    if (id != null) {
      if (id > 0) {
        return id;
      }
    }
    return null;
  });

  try {
    var deleteResponse = await dio.delete(
      'tasks/$taskId',
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );

    var response = deleteResponse.data as Map<String, dynamic>;

    return Right(response['message'] ?? 'Task deleted successfully');
  } catch (e) {
    if (e is DioException) {
      var errorResponse = e.response?.data as Map<String, dynamic>;
      return Left(errorResponse['message'] ?? 'Unknown error');
    } else {
      return Left('An Error occurred.\nTry again later');
    }
  }
}

Future<Map<String, dynamic>> auth() async {
  Map<String, dynamic> userData = {};

  while (true) {
    displayAuthMenu();

    int authChoice = userInput((String input) {
      int? choice = int.tryParse(input);

      if (choice != null) {
        if (choice >= 1 && choice <= 3) {
          return choice;
        }
      }

      return null;
    });

    if (authChoice == 1) {
      var result = await login();
      bool loggedInFlag = false;

      result.fold(
        (String errorMsg) {
          print("Login Failed: $errorMsg");
        },

        (Map<String, dynamic> userResponse) {
          loggedInFlag = true;
          userData = userResponse;
        },
      );

      if (loggedInFlag == true) {
        print("Login successful");
        break;
      }
    } else if (authChoice == 2) {
      var result = await register();

      result.fold(
        (String errorMsg) {
          print("Registration Failed: $errorMsg");
        },

        (String successMsg) {
          print(successMsg);
        },
      );
    } else {
      print("See you later!");
      exit(0);
    }
  }

  return userData;
}

void main() async {
  Map<String, dynamic> userData = await auth();

  print(userData.toString());

  while (true) {
    displayTasksMenu();

    int mainChoice = userInput((String input) {
      int? choice = int.tryParse(input);

      if (choice != null) {
        if (choice >= 1 && choice <= 5) {
          return choice;
        }
      }

      return null;
    });

    if (mainChoice == 1) {
      var tasksResponse = await getTasks(userData['access_token']);

      tasksResponse.fold(
        (String errorMsg) {
          print("Failed to fetch tasks: $errorMsg");
        },

        (List<Task> tasks) {
          for (var task in tasks) {
            print(task.id);
            print(task.title);
            print(task.discription);
            print(task.imagePath);
            print(task.createdAt);
            print('----------------');
          }
        },
      );
    } else if (mainChoice == 2) {
      var addTaskResponse = await addTask(userData['access_token']);

      addTaskResponse.fold(
        (String errorMsg) {
          print("Failed to add task: $errorMsg");
        },

        (String successMsg) {
          print(successMsg);
        },
      );
    } else if (mainChoice == 3) {
      var updateTaskResponse = await updateTask(userData['access_token']);

      updateTaskResponse.fold(
        (String errorMsg) {
          print("Failed to update task: $errorMsg");
        },

        (Map<String, dynamic> updatedTask) {
          print(updatedTask.toString());
        },
      );
    } else if (mainChoice == 4) {
      var deleteTaskResponse = await deleteTask(userData['access_token']);

      deleteTaskResponse.fold(
        (String errorMsg) {
          print("Failed to delete task: $errorMsg");
        },

        (String successMsg) {
          print(successMsg);
        },
      );
    } else if (mainChoice == 5) {
      print("See you later!");
      exit(0);
    }
  }
}
