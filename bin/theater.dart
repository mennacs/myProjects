import 'dart:io';

void main() {
  List<List<bool>> seats = List.generate(
    5,
    (int index) => List.filled(5, false),
  );
  Map<List<int>, Map<String, String>> bookings = {};

  bool flag = true;
  while (flag) {
    displayOptions();
    int choice = userInput();
    switch (choice) {
      case 1:
        displaySeats(seats);
        break;
      case 2:
        newBook(seats, bookings);
        break;
      case 3:
        displayBookings(bookings);
        break;
      case 4:
        flag = false;
        break;
      default:
        print("Invalid choice");
    }
  }
}

int userInput() {
  return int.parse(stdin.readLineSync()!);
}

void displayOptions() {
  print("1 Show seats");
  print("2 Book seat");
  print("3 Show bookings");
  print("4 Exit");
}

void displaySeats(List<List<bool>> seats) {
  for (int i = 0; i < seats.length; i++) {
    for (int j = 0; j < seats[i].length; j++) {
      if (seats[i][j]) {
        stdout.write("B ");
      } else {
        stdout.write("E ");
      }
    }
    print("");
  }
}

void newBook(
  List<List<bool>> seats,
  Map<List<int>, Map<String, String>> bookings,
) {
  print("Enter row (1-5)");
  int r = userInput() - 1;

  print("Enter col (1-5)");
  int c = userInput() - 1;

  if (!seats[r][c]) {
    print("Enter name");
    String name = stdin.readLineSync()!;

    print("Enter phone");
    String phone = stdin.readLineSync()!;

    seats[r][c] = true;

    List<int> key = [r + 1, c + 1];
    bookings[key] = {"name": name, "phone": phone};

    print("Seat booked");
  } else {
    print("Seat already booked");
  }
}

void displayBookings(Map<List<int>, Map<String, String>> bookings) {
  if (bookings.isEmpty) {
    print("No bookings yet");
    return;
  }

  bookings.forEach((seat, data) {
    print("Seat ${seat[0]},${seat[1]}: ${data["name"]} - ${data["phone"]}");
  });
}
