class CredentialModel {
  final String volunteerId;
  final String volunteerName;
  final String organization;
  final String issueDate;
  final String expiryDate;
  final String authorizedRegion;
  final String status;

  const CredentialModel({
    required this.volunteerId,
    required this.volunteerName,
    required this.organization,
    required this.issueDate,
    required this.expiryDate,
    required this.authorizedRegion,
    required this.status,
  });
}
