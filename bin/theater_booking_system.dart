import 'dart:io';

void main() {
  List<List<String>> seats = List.generate(
    5,
    (_) => List.generate(5, (_) => "E"),
  );

  Map<String, Map<String, String>> bookings = {};

  while (true) {
    showMenu();
    int choice = int.parse(stdin.readLineSync()!);

    if (choice == 1) {
      bookSeat(seats, bookings);
    } else if (choice == 2) {
      showSeats(seats);
    } else if (choice == 3) {
      showUsers(bookings);
    } else if (choice == 4) {
      print("See You Back");
      break;
    }
  }
}

void showMenu() {
  print("1 book seat");
  print("2 show seats");
  print("3 show users");
  print("4 exit");
}

void bookSeat(
  List<List<String>> seats,
  Map<String, Map<String, String>> bookings,
) {
  print("enter row (1-5)");
  int r = int.parse(stdin.readLineSync()!);

  print("enter col (1-5)");
  int c = int.parse(stdin.readLineSync()!);

  r--;
  c--;

  if (seats[r][c] == "E") {
    print("enter name");
    String name = stdin.readLineSync()!;

    print("enter phone");
    String phone = stdin.readLineSync()!;

    seats[r][c] = "B";

    String key = "${r + 1},${c + 1}";
    bookings[key] = {"name": name, "phone": phone};

    print("seat booked");
  } else {
    print("seat already booked");
  }
}

void showSeats(List<List<String>> seats) {
  for (var row in seats) {
    print(row.join(" "));
  }
}

void showUsers(Map<String, Map<String, String>> bookings) {
  bookings.forEach((seat, data) {
    print("Seat $seat: ${data["name"]} - ${data["phone"]}");
  });
}
