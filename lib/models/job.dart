class Job {
  String id;
  String title;
  String company;
  String location;
  String region;
  String city;
  String category;
  String salary;
  String jobType;
  String workType;
  DateTime posted;
  DateTime deadline;
  bool published;
  String description;
  List<String> responsibilities;
  List<String> requirements;
  List<String> benefits;
  bool popular;

  Job({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.region,
    required this.city,
    required this.category,
    required this.salary,
    required this.jobType,
    required this.workType,
    required this.posted,
    required this.deadline,
    this.published = true,
    required this.description,
    required this.responsibilities,
    required this.requirements,
    required this.benefits,
    this.popular = false,
  });

  bool get isExpired {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final deadlineDay = DateTime(deadline.year, deadline.month, deadline.day);
    return deadlineDay.isBefore(today) || deadlineDay.isAtSameMomentAs(today);
  }

  // Deadline is expired at the start of deadline day, while future means active.
  bool get isActive => published && !isExpired;
}
