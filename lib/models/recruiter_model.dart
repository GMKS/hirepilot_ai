class RecruiterModel {
  const RecruiterModel({
    required this.id,
    required this.name,
    required this.email,
    required this.company,
    required this.role,
  });

  final String id;
  final String name;
  final String email;
  final String company;
  final String role;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'company': company,
      'role': role,
    };
  }

  factory RecruiterModel.fromMap(Map<String, dynamic> map) {
    return RecruiterModel(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      company: map['company']?.toString() ?? '',
      role: map['role']?.toString() ?? 'recruiter',
    );
  }
}
