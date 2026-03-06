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

void displayOptions() {
  print("\n1. Display Seats");
  print("2. Book Seat");
  print("3. Display Bookings");
  print("4. Exit");
  print("Enter your choice:");
}

int userInput() {
  while (true) {
    String? input = stdin.readLineSync();
    int? choice = int.tryParse(input ?? "");

    if (choice == null) {
      print("Please enter a valid number:");
      continue;
    }

    if (choice >= 1 && choice <= 4) {
      return choice;
    } else {
      print("Invalid choice, try again:");
    }
  }
}

void displaySeats(List<List<bool>> seats) {
  for (int i = 0; i < seats.length; i++) {
    for (int j = 0; j < seats[i].length; j++) {
      if (seats[i][j] == true) {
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
  print("Enter row number (0-4):");
  int row = int.parse(stdin.readLineSync()!);

  print("Enter seat number (0-4):");
  int col = int.parse(stdin.readLineSync()!);

  if (seats[row][col] == true) {
    print("Seat already booked");
    return;
  }

  print("Enter your name:");
  String name = stdin.readLineSync()!;

  seats[row][col] = true;

  bookings[[row, col]] = {"name": name};

  print("Seat booked successfully");
}

void displayBookings(Map<List<int>, Map<String, String>> bookings) {
  if (bookings.isEmpty) {
    print("No bookings yet");
    return;
  }

  bookings.forEach((seat, info) {
    print("Seat Row: ${seat[0]}, Column: ${seat[1]} - Name: ${info["name"]}");
  });
}
