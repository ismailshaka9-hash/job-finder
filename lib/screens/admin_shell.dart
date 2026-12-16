import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../core/theme.dart';
import '../core/somalia_locations.dart';
import '../models/job.dart';
import '../providers/app_provider.dart';
import 'auth_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = const [
      AdminDashboard(),
      AdminJobs(),
      AdminApplications(),
      AdminUsers(),
      AdminSettings(),
    ];
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: index, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (v) => setState(() => index = v),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Dashboard',
          ),
          NavigationDestination(icon: Icon(Icons.work_outline), label: 'Jobs'),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            label: 'Applications',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            label: 'Users',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final apps = p.applications;
    final regionCounts = <String, int>{};
    for (final job in p.jobs) {
      regionCounts[job.region] = (regionCounts[job.region] ?? 0) + 1;
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Admin dashboard',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                  ),
                  Text(
                    'Monday, ${DateFormat('d MMMM').format(DateTime.now())}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
            const CircleAvatar(
              backgroundColor: AppTheme.primary,
              child: Text('A', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
        const SizedBox(height: 20),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.45,
          children: [
            _stat(
              'Total jobs',
              '${p.jobs.length}',
              Icons.work_outline,
              AppTheme.primary,
            ),
            _stat(
              'Active jobs',
              '${p.jobs.where((j) => j.isActive).length}',
              Icons.check_circle_outline,
              AppTheme.success,
            ),
            _stat(
              'Expired',
              '${p.jobs.where((j) => j.isExpired).length}',
              Icons.timer_off_outlined,
              AppTheme.expired,
            ),
            _stat(
              'Applications',
              '${apps.length}',
              Icons.description_outlined,
              Colors.orange,
            ),
            _stat('Users', '124', Icons.people_outline, AppTheme.primary),
            _stat(
              'Pending',
              '${apps.where((a) => a.status == 'Pending').length}',
              Icons.pending_outlined,
              Colors.deepPurple,
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          'Recent applications',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        if (apps.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('No applications submitted yet'),
            ),
          )
        else
          ...apps
              .take(3)
              .map(
                (a) => Card(
                  child: ListTile(
                    title: Text(a.applicantName),
                    subtitle: Text(a.jobTitle),
                    trailing: Text(a.status),
                  ),
                ),
              ),
        const SizedBox(height: 20),
        const Text(
          'Jobs by region',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: regionCounts.entries.take(6).map((entry) {
                final regionName = entry.key;
                final jobCount = entry.value;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Expanded(child: Text(regionName)),
                      Text(
                        '$jobCount',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primary,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _stat(String label, String value, IconData icon, Color color) =>
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ],
            ),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      );
}

class AdminJobs extends StatelessWidget {
  const AdminJobs({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Manage jobs',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                ),
              ),
              FilledButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const JobEditor()),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Add job'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: p.jobs.length,
            itemBuilder: (_, i) {
              final j = p.jobs[i];
              return Card(
                child: ListTile(
                  title: Text(
                    j.title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    '${j.company} • ${j.isExpired ? 'Expired' : 'Active'}',
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'edit')
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => JobEditor(job: j)),
                        );
                      if (v == 'delete')
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Delete job?'),
                            content: const Text(
                              'This action cannot be undone.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cancel'),
                              ),
                              FilledButton(
                                onPressed: () {
                                  p.deleteJob(j.id);
                                  Navigator.pop(context);
                                },
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        );
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(
                        value: 'publish',
                        child: Text('Publish / unpublish'),
                      ),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class JobEditor extends StatefulWidget {
  final Job? job;
  const JobEditor({super.key, this.job});

  @override
  State<JobEditor> createState() => _JobEditorState();
}

class _JobEditorState extends State<JobEditor> {
  late TextEditingController title;
  late TextEditingController company;
  late TextEditingController location;
  late TextEditingController salary;
  late TextEditingController description;
  late DateTime deadline;
  bool published = true;
  String region = 'Banaadir';
  String city = 'Mogadishu';

  @override
  void initState() {
    super.initState();
    title = TextEditingController(text: widget.job?.title);
    company = TextEditingController(text: widget.job?.company);
    location = TextEditingController(text: widget.job?.location);
    salary = TextEditingController(text: widget.job?.salary);
    description = TextEditingController(text: widget.job?.description);
    deadline =
        widget.job?.deadline ?? DateTime.now().add(const Duration(days: 30));
    published = widget.job?.published ?? true;
    region = widget.job?.region ?? 'Banaadir';
    city = widget.job?.city ?? 'Mogadishu';
  }

  void save() {
    final p = context.read<AppProvider>();
    final now = DateTime.now();
    final job = Job(
      id: widget.job?.id ?? 'j${now.microsecondsSinceEpoch}',
      title: title.text,
      company: company.text,
      location: location.text,
      region: region,
      city: city,
      category: 'Technology',
      salary: salary.text,
      jobType: 'Full-time',
      workType: 'Hybrid',
      posted: widget.job?.posted ?? now,
      deadline: deadline,
      published: published,
      description: description.text,
      responsibilities: const [
        'Create quality work',
        'Collaborate with the team',
      ],
      requirements: const ['Relevant experience'],
      benefits: const ['Competitive benefits'],
    );
    widget.job == null ? p.addJob(job) : p.updateJob(job);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.job == null ? 'Add new job' : 'Edit job'),
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextField(
          controller: title,
          decoration: const InputDecoration(labelText: 'Job title'),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: company,
          decoration: const InputDecoration(labelText: 'Company'),
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          initialValue: region,
          decoration: const InputDecoration(labelText: 'Region'),
          items: SomaliaLocations.regionNames
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: (v) => setState(() {
            region = v ?? 'Banaadir';
            city = SomaliaLocations.citiesFor(region).first;
          }),
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          initialValue: city,
          decoration: const InputDecoration(labelText: 'City'),
          items: SomaliaLocations.citiesFor(region)
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: (v) => setState(() => city = v ?? city),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: location,
          decoration: const InputDecoration(labelText: 'Company location'),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: salary,
          decoration: const InputDecoration(labelText: 'Salary range'),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: description,
          maxLines: 4,
          decoration: const InputDecoration(labelText: 'Description'),
        ),
        const SizedBox(height: 14),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Application deadline'),
          subtitle: Text(DateFormat('d MMM yyyy').format(deadline)),
          trailing: const Icon(Icons.calendar_month),
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: deadline,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (d != null) setState(() => deadline = d);
          },
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: published,
          onChanged: (v) => setState(() => published = v),
          title: const Text('Published'),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 54,
          child: FilledButton(onPressed: save, child: const Text('Save job')),
        ),
      ],
    ),
  );
}

class AdminApplications extends StatefulWidget {
  const AdminApplications({super.key});

  @override
  State<AdminApplications> createState() => _AdminApplicationsState();
}

class _AdminApplicationsState extends State<AdminApplications> {
  String region = SomaliaLocations.allSomalia;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Applications',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                ),
              ),
              DropdownButton<String>(
                value: region,
                items:
                    [
                          SomaliaLocations.allSomalia,
                          ...SomaliaLocations.regionNames,
                        ]
                        .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                        .toList(),
                onChanged: (v) => setState(() {
                  region = v ?? SomaliaLocations.allSomalia;
                }),
                underline: Container(),
                isExpanded: true,
                hint: const Text('Select region'),
              ),
            ],
          ),
        ),
        Expanded(
          child: p.applications.isEmpty
              ? const Center(child: Text('No applications yet'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: p.applications.length,
                  itemBuilder: (_, i) {
                    final a = p.applications[i];
                    if (region != SomaliaLocations.allSomalia &&
                        a.region != region)
                      return const SizedBox();
                    return Card(
                      child: ListTile(
                        title: Text(a.applicantName),
                        subtitle: Text(
                          '${a.jobTitle} • ${a.city}, ${a.region} • ${a.status}',
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (v) => p.setApplicationStatus(a.id, v),
                          itemBuilder: (_) =>
                              [
                                    'Pending',
                                    'Reviewed',
                                    'Shortlisted',
                                    'Accepted',
                                    'Rejected',
                                  ]
                                  .map(
                                    (s) =>
                                        PopupMenuItem(value: s, child: Text(s)),
                                  )
                                  .toList(),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class AdminUsers extends StatelessWidget {
  const AdminUsers({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.all(20),
        child: Text(
          'Manage users',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
        ),
      ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            _user(context, 'Ayaan Maxamed', 'ayaan@example.com'),
            _user(context, 'Hodan Ali', 'hodan@example.com'),
            _user(context, 'Khalid Omar', 'khalid@example.com'),
          ],
        ),
      ),
    ],
  );

  Widget _user(BuildContext context, String name, String email) => Card(
    child: ListTile(
      leading: CircleAvatar(child: Text(name[0])),
      title: Text(name),
      subtitle: Text(email),
      trailing: OutlinedButton(
        onPressed: () => showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Manage user'),
            content: const Text(
              'Block this user from accessing the application?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Block user'),
              ),
            ],
          ),
        ),
        child: const Text('Block'),
      ),
    ),
  );
}

class AdminSettings extends StatelessWidget {
  const AdminSettings({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const Text(
        'Settings',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
      ),
      const SizedBox(height: 20),
      Card(
        child: ListTile(
          title: const Text('Manage categories'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Job categories'),
              content: const Text(
                'Design, Technology, Marketing, Finance, Healthcare, Education',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
        ),
      ),
      Card(
        child: ListTile(
          title: const Text('Manage companies'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Companies'),
              content: const Text(
                'Safi Studio, Nexus Tech, Bright Digital, SomBank, Cura Health',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
        ),
      ),
      Card(
        child: SwitchListTile(
          value: true,
          onChanged: (v) {},
          title: const Text('Email notifications'),
        ),
      ),
      const SizedBox(height: 16),
      SizedBox(
        height: 54,
        child: OutlinedButton.icon(
          onPressed: () {
            context.read<AppProvider>().logout();
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const AuthScreen()),
              (r) => false,
            );
          },
          icon: const Icon(Icons.logout),
          label: const Text('Logout'),
        ),
      ),
    ],
  );
}
