class JobApplication {
  final String id;
  final String jobId;
  final String jobTitle;
  final String company;
  final String applicantName;
  final String email;
  final String status;
  final DateTime submitted;
  final String region;
  final String city;

  JobApplication({
    required this.id,
    required this.jobId,
    required this.jobTitle,
    required this.company,
    required this.applicantName,
    required this.email,
    required this.status,
    required this.submitted,
    required this.region,
    required this.city,
  });
}
