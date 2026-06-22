class User {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? barcode;
  final String role;
  final int libraryId;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.barcode,
    required this.role,
    required this.libraryId,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      barcode: json['barcode'],
      role: json['role'] ?? 'member',
      libraryId: json['library_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'barcode': barcode,
      'role': role,
      'library_id': libraryId,
    };
  }
}
