class UserModel {
  final String id;
  final String name;
  final String email;
  final int age;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.age,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'age': age,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawAge = json['age'];
    return UserModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      age: rawAge is num ? rawAge.toInt() : int.tryParse('$rawAge') ?? 0,
    );
  }
}
