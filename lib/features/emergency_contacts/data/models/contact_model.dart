class ContactModel {
  final String role;
  final String name;
  final String phone;

  const ContactModel({
    required this.role,
    required this.name,
    required this.phone,
  });

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      role: json['role'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'role': role, 'name': name, 'phone': phone};
  }
}
