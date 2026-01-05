class PatientData {
  final int id;
  final String name;
  final String age;
  final String symptoms;
  final String severity;
  final String status;
  final String location;
  final DateTime timestamp;
  final String? volunteerNotes; // Additional notes from volunteer

  PatientData({
    required this.id,
    required this.name,
    required this.age,
    required this.symptoms,
    required this.severity,
    required this.status,
    required this.location,
    required this.timestamp,
    this.volunteerNotes,
  });

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'symptoms': symptoms,
      'severity': severity,
      'status': status,
      'location': location,
      'timestamp': timestamp.toIso8601String(),
      'volunteerNotes': volunteerNotes,
    };
  }

  /// Create from JSON
  factory PatientData.fromJson(Map<String, dynamic> json) {
    return PatientData(
      id: json['id'],
      name: json['name'],
      age: json['age'],
      symptoms: json['symptoms'],
      severity: json['severity'],
      status: json['status'],
      location: json['location'],
      timestamp: DateTime.parse(json['timestamp']),
      volunteerNotes: json['volunteerNotes'],
    );
  }
}
