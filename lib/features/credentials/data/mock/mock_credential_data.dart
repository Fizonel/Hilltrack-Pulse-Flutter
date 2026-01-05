import '../models/credential_model.dart';

class MockCredentialData {
  static const CredentialModel currentCredential = CredentialModel(
    volunteerId: 'V12345',
    volunteerName: 'Volunteer User',
    organization: 'Ministry of Health',
    issueDate: 'Jan 1, 2024',
    expiryDate: 'Dec 31, 2024',
    authorizedRegion: 'Chittagong Hill Tracts',
    status: 'Active',
  );
}
