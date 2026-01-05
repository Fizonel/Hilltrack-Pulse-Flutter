class PatientContextModel {
  final String name;
  final String symptom;
  final String severity;
  final bool isActive;

  const PatientContextModel({
    required this.name,
    required this.symptom,
    required this.severity,
    this.isActive = false,
  });
}
