import '../models/patient_context_model.dart';

class MockPatientQueue {
  static const List<PatientContextModel> patients = [
    PatientContextModel(
      name: "Patient A",
      symptom: "Fever",
      severity: "High",
      isActive: true,
    ),
    PatientContextModel(name: "Patient B", symptom: "Cough", severity: "Low"),
    PatientContextModel(
      name: "Patient C",
      symptom: "Rash",
      severity: "Moderate",
    ),
  ];
}
