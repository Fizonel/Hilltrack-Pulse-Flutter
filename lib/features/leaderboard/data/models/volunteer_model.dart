class VolunteerModel {
  final String id;
  final String name;
  final int submissions;
  final String region;

  const VolunteerModel({
    required this.id,
    required this.name,
    required this.submissions,
    required this.region,
  });

  factory VolunteerModel.fromJson(Map<String, dynamic> json) {
    return VolunteerModel(
      id: json['id'] as String,
      name: json['name'] as String,
      submissions: json['submissions'] as int,
      region: json['region'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'submissions': submissions,
      'region': region,
    };
  }
}
