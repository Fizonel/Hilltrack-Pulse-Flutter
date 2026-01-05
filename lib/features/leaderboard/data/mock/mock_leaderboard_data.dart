import '../models/volunteer_model.dart';

class MockLeaderboardData {
  static const String currentUserId = 'V12345';

  static final List<VolunteerModel> volunteers = [
    const VolunteerModel(
      id: 'V10023',
      name: 'Rahim Ahmed',
      submissions: 156,
      region: 'Rangamati',
    ),
    const VolunteerModel(
      id: 'V10045',
      name: 'Fatima Begum',
      submissions: 142,
      region: 'Khagrachhari',
    ),
    const VolunteerModel(
      id: 'V10012',
      name: 'Kamal Hossain',
      submissions: 128,
      region: 'Bandarban',
    ),
    const VolunteerModel(
      id: 'V10078',
      name: 'Shirin Akter',
      submissions: 115,
      region: 'Rangamati',
    ),
    const VolunteerModel(
      id: 'V10034',
      name: 'Abdul Karim',
      submissions: 98,
      region: 'Khagrachhari',
    ),
    const VolunteerModel(
      id: 'V12345',
      name: 'Current User',
      submissions: 87,
      region: 'Chittagong Hill Tracts',
    ),
    const VolunteerModel(
      id: 'V10089',
      name: 'Nusrat Jahan',
      submissions: 76,
      region: 'Bandarban',
    ),
    const VolunteerModel(
      id: 'V10056',
      name: 'Mohammad Ali',
      submissions: 65,
      region: 'Rangamati',
    ),
  ];
}
