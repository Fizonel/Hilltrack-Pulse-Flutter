import '../models/contact_model.dart';

class MockEmergencyContacts {
  static const Map<String, List<ContactModel>> contactDB = {
    "Jurachhari Valley": [
      ContactModel(role: "UNO", name: "Md. Rafiqul", phone: "+880 1712-345678"),
      ContactModel(
        role: "Boat Ambulance",
        name: "Lake Emergency",
        phone: "+880 1812-987654",
      ),
      ContactModel(
        role: "Police",
        name: "Insp. Kamal",
        phone: "+880 1912-456789",
      ),
    ],
    "Rangamati Sadar": [
      ContactModel(
        role: "DC Office",
        name: "Mohammad Hasan",
        phone: "+880 1734-567890",
      ),
      ContactModel(
        role: "Hospital",
        name: "Dr. Nasreen",
        phone: "+880 1834-678901",
      ),
    ],
  };

  static List<String> get locations => contactDB.keys.toList();
}
