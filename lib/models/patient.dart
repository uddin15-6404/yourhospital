class Patient {
  Patient({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.phone,
    required this.address,
    required this.ward,
    required this.doctor,
    required this.admittedOn,
    required this.due,
    required this.status,
    required this.bloodGroup,
    required this.dob,
    this.archived = false,
  });

  final String id;
  String name;
  int age;
  String gender;
  String phone;
  String address;
  String ward;
  String doctor;
  DateTime admittedOn;
  double due;
  String status;
  String bloodGroup;
  DateTime dob;
  bool archived;
}
