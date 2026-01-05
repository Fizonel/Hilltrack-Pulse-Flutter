import 'package:flutter/material.dart';
import '../../data/mock/mock_emergency_contacts.dart';
import '../widgets/emergency_banner.dart';
import '../widgets/contact_card.dart';

class EmergencyContactsView extends StatefulWidget {
  const EmergencyContactsView({super.key});

  @override
  State<EmergencyContactsView> createState() => _EmergencyContactsViewState();
}

class _EmergencyContactsViewState extends State<EmergencyContactsView> {
  String selectedLocation = "Jurachhari Valley";

  @override
  Widget build(BuildContext context) {
    final contacts = MockEmergencyContacts.contactDB[selectedLocation] ?? [];
    final locations = MockEmergencyContacts.locations;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EmergencyBanner(
            selectedLocation: selectedLocation,
            locations: locations,
            onLocationChanged: (v) => setState(() => selectedLocation = v!),
          ),
          const SizedBox(height: 24),
          Text(
            "Contacts in $selectedLocation",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: constraints.maxWidth > 800
                      ? 3
                      : (constraints.maxWidth > 500 ? 2 : 1),
                  childAspectRatio: 1.5,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: contacts.length,
                itemBuilder: (context, index) {
                  final contact = contacts[index];
                  return ContactCard(
                    contact: contact,
                    onCall: () {
                      // Implement call functionality
                    },
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
