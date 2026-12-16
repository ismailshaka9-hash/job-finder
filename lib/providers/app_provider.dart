import 'package:flutter/foundation.dart';

import '../models/job.dart';
import '../models/application.dart';

class AppProvider extends ChangeNotifier {
  bool isLoading = false;
  bool isAdmin = false;
  bool isLoggedIn = false;
  bool hasOnboarded = false;
  String userName = 'Ayaan';
  Set<String> savedJobIds = {};

  final List<String> categories = [
    'Design',
    'Technology',
    'Marketing',
    'Finance',
    'Healthcare',
    'Education',
  ];
  final List<String> companies = [
    'Safi Studio',
    'Nexus Tech',
    'Bright Digital',
    'SomBank',
    'Cura Health',
  ];

  late List<Job> jobs;
  final List<JobApplication> applications = [];

  AppProvider() {
    final now = DateTime.now();
    jobs = [
      Job(
        id: 'j1',
        title: 'Senior Product Designer',
        company: 'Safi Studio',
        location: 'Mogadishu Headquarters',
        region: 'Banaadir',
        city: 'Mogadishu',
        category: 'Design',
        salary: r'$2,500 - $3,200',
        jobType: 'Full-time',
        workType: 'Hybrid',
        posted: now.subtract(const Duration(hours: 3)),
        deadline: now.add(const Duration(days: 12)),
        description: 'Design thoughtful digital products for global clients.',
        responsibilities: [
          'Lead product discovery',
          'Create polished interfaces',
          'Collaborate with engineers',
        ],
        requirements: ['4+ years of product design', 'Strong Figma portfolio'],
        benefits: ['Health insurance', 'Remote flexibility', 'Learning budget'],
        popular: true,
      ),
      Job(
        id: 'j2',
        title: 'Flutter Developer',
        company: 'Nexus Tech',
        location: 'Hargeisa Office',
        region: 'Woqooyi Galbeed',
        city: 'Hargeisa',
        category: 'Technology',
        salary: r'$1,800 - $2,600',
        jobType: 'Full-time',
        workType: 'Remote',
        posted: now.subtract(const Duration(days: 1)),
        deadline: now.add(const Duration(days: 18)),
        description: 'Build beautiful cross-platform applications used across East Africa.',
        responsibilities: [
          'Develop Flutter features',
          'Integrate APIs',
          'Write maintainable code',
        ],
        requirements: ['2+ years Flutter', 'REST API experience'],
        benefits: ['Flexible hours', 'Health cover'],
        popular: true,
      ),
      Job(
        id: 'j3',
        title: 'Digital Marketing Lead',
        company: 'Bright Digital',
        location: 'Mogadishu Office',
        region: 'Banaadir',
        city: 'Mogadishu',
        category: 'Marketing',
        salary: r'$1,200 - $1,900',
        jobType: 'Contract',
        workType: 'On-site',
        posted: now.subtract(const Duration(days: 4)),
        deadline: now.add(const Duration(days: 6)),
        description: 'Own campaigns and grow customer communities across digital channels.',
        responsibilities: [
          'Plan campaigns',
          'Analyze performance',
          'Manage brand channels',
        ],
        requirements: ['3+ years marketing', 'Analytics experience'],
        benefits: ['Performance bonus', 'Training'],
        popular: true,
      ),
      Job(
        id: 'j4',
        title: 'Financial Analyst',
        company: 'SomBank',
        location: 'Kismayo Branch',
        region: 'Jubbada Hoose',
        city: 'Kismayo',
        category: 'Finance',
        salary: r'$1,500 - $2,100',
        jobType: 'Full-time',
        workType: 'On-site',
        posted: now.subtract(const Duration(days: 12)),
        deadline: now.subtract(const Duration(days: 1)),
        description:
            'Support strategic decisions through accurate financial analysis.',
        responsibilities: [
          'Prepare reports',
          'Forecast performance',
          'Review budgets',
        ],
        requirements: ['Finance degree', 'Excel proficiency'],
        benefits: ['Pension', 'Annual leave'],
      ),
      Job(
        id: 'j5',
        title: 'Junior Product Designer',
        company: 'Safi Studio',
        location: 'Mogadishu Office',
        region: 'Banaadir',
        city: 'Mogadishu',
        category: 'Design',
        salary: r'$1,800 - $2,400',
        jobType: 'Internship',
        workType: 'On-site',
        posted: now.subtract(const Duration(days: 10)),
        deadline: now.add(const Duration(days: 20)),
        description: 'Assist in designing user-centered digital products.',
        responsibilities: [
          'Support product discovery',
          'Create wireframes and prototypes',
          'Collaborate with senior designers',
        ],
        requirements: ['Basic design knowledge', 'Familiarity with Figma'],
        benefits: ['Mentorship', 'Portfolio development'],
      ),
    ];
  }

  void completeOnboarding() {
    hasOnboarded = true;
    notifyListeners();
  }

  void login({required String email, required String role}) {
    isLoggedIn = true;
    isAdmin = role == 'admin';
    userName = email.split('@').first;
    notifyListeners();
  }

  void logout() {
    isLoggedIn = false;
    isAdmin = false;
    notifyListeners();
  }

  void toggleSaved(String id) {
    savedJobIds.contains(id) ? savedJobIds.remove(id) : savedJobIds.add(id);
    notifyListeners();
  }

  Future<void> submitApplication(Job job, Map<String, dynamic> data) async {
    if (job.isExpired)
      throw Exception('This job has expired and cannot accept applications.');
    if (applications.any((a) => a.jobId == job.id))
      throw Exception('You have already applied for this job.');
    applications.insert(
      0,
      JobApplication(
        id: 'a${applications.length + 1}',
        jobId: job.id,
        jobTitle: job.title,
        company: job.company,
        applicantName: data['name'],
        email: data['email'],
        status: 'Pending',
        submitted: DateTime.now(),
        region: job.region,
        city: job.city,
      ),
    );
    notifyListeners();
  }

  void addJob(Job job) {
    jobs.insert(0, job);
    notifyListeners();
  }

  void updateJob(Job job) {
    final i = jobs.indexWhere((j) => j.id == job.id);
    if (i >= 0) jobs[i] = job;
    notifyListeners();
  }

  void deleteJob(String id) {
    jobs.removeWhere((j) => j.id == id);
    notifyListeners();
  }

  void setApplicationStatus(String id, String status) {
    final i = applications.indexWhere((a) => a.id == id);
    if (i < 0) return;
    applications[i] = JobApplication(
      id: applications[i].id,
      jobId: applications[i].jobId,
      jobTitle: applications[i].jobTitle,
      company: applications[i].company,
      applicantName: applications[i].applicantName,
      email: applications[i].email,
      status: status,
      submitted: applications[i].submitted,
      region: applications[i].region,
      city: applications[i].city,
    );
    notifyListeners();
  }
}
