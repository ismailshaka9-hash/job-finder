import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../widgets/job_card.dart';
import 'job_screen.dart';
import 'auth_screen.dart';
import '../core/theme.dart';
import '../core/somalia_locations.dart';

class UserShell extends StatefulWidget {
  const UserShell({super.key});
  @override
  State<UserShell> createState() => _UserShellState();
}

class _UserShellState extends State<UserShell> {
  int index = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomeTab(),
      const ExploreTab(),
      const SavedTab(),
      const ApplicationsTab(),
      const ProfileTab(),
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
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment_rounded),
            label: 'Applications',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final recent = p.jobs
        .where(
          (j) => j.posted.isAfter(
            DateTime.now().subtract(const Duration(days: 7)),
          ),
        )
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back 👋',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    p.userName,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              ),
              icon: const Icon(Icons.notifications_none_rounded),
            ),
            const CircleAvatar(
              radius: 21,
              backgroundColor: AppTheme.primary,
              child: Text(
                'A',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const TextField(
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.search_rounded),
            hintText: 'Search jobs, companies, locations',
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Explore categories',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: p.categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => Container(
              width: 82,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    [
                      Icons.brush_outlined,
                      Icons.computer_outlined,
                      Icons.campaign_outlined,
                      Icons.account_balance_outlined,
                      Icons.medical_services_outlined,
                      Icons.school_outlined,
                    ][i],
                    color: AppTheme.primary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    p.categories[i],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        _section(context, 'NEW JOBS', recent, compact: true),
        const SizedBox(height: 12),
        _section(
          context,
          'ACTIVE JOBS',
          p.jobs.where((j) => j.isActive).toList(),
        ),
        const SizedBox(height: 12),
        _section(
          context,
          'POPULAR JOBS',
          p.jobs.where((j) => j.popular).toList(),
          compact: true,
        ),
      ],
    );
  }

  Widget _section(
    BuildContext context,
    String title,
    List<dynamic> jobs, {
    bool compact = false,
  }) {
    final cards = compact
        ? SizedBox(
            height: 180,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: jobs.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) => JobCard(
                job: jobs[i],
                compact: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => JobDetailsScreen(job: jobs[i]),
                  ),
                ),
              ),
            ),
          )
        : Column(
            children: jobs
                .map(
                  (j) => JobCard(
                    job: j,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => JobDetailsScreen(job: j),
                      ),
                    ),
                  ),
                )
                .toList(),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        if (jobs.isEmpty)
          const Text('No jobs available', style: TextStyle(color: Colors.grey))
        else
          cards,
      ],
    );
  }
}

class ExploreTab extends StatefulWidget {
  const ExploreTab({super.key});
  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  String query = '';
  String category = 'All';
  String region = SomaliaLocations.allSomalia;
  String city = SomaliaLocations.allSomalia;
  String jobType = 'All';

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final cityOptions = [
      SomaliaLocations.allSomalia,
      ...SomaliaLocations.citiesFor(region),
    ];
    if (region == SomaliaLocations.allSomalia ||
        !SomaliaLocations.citiesFor(region).contains(city)) {
      city = SomaliaLocations.allSomalia;
    }

    final jobs = p.jobs.where((j) {
      final matchesCategory = category == 'All' || j.category == category;
      final matchesType = jobType == 'All' || j.jobType == jobType;
      final matchesRegion =
          region == SomaliaLocations.allSomalia || j.region == region;
      final matchesCity = city == SomaliaLocations.allSomalia || j.city == city;
      final haystack =
          '${j.title} ${j.company} ${j.location} ${j.region} ${j.city}'
              .toLowerCase();
      final matchesQuery =
          query.isEmpty || haystack.contains(query.toLowerCase());
      return matchesCategory &&
          matchesType &&
          matchesRegion &&
          matchesCity &&
          matchesQuery;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Explore jobs',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 14),
              TextField(
                onChanged: (v) => setState(() => query = v),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Job title, company, city or region',
                ),
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  final fieldWidth = constraints.maxWidth < 700
                      ? (constraints.maxWidth - 10) / 2
                      : (constraints.maxWidth - 30) / 4;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      SizedBox(
                        width: fieldWidth,
                        child: DropdownButtonFormField<String>(
                          initialValue: category,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                          ),
                          items: ['All', ...p.categories]
                              .map(
                                (e) =>
                                    DropdownMenuItem(value: e, child: Text(e)),
                              )
                              .toList(),
                          onChanged: (v) =>
                              setState(() => category = v ?? 'All'),
                        ),
                      ),
                      SizedBox(
                        width: fieldWidth,
                        child: DropdownButtonFormField<String>(
                          initialValue: jobType,
                          decoration: const InputDecoration(
                            labelText: 'Job type',
                          ),
                          items: ['All', 'Full-time', 'Part-time', 'Contract']
                              .map(
                                (e) =>
                                    DropdownMenuItem(value: e, child: Text(e)),
                              )
                              .toList(),
                          onChanged: (v) =>
                              setState(() => jobType = v ?? 'All'),
                        ),
                      ),
                      SizedBox(
                        width: fieldWidth,
                        child: DropdownButtonFormField<String>(
                          initialValue: region,
                          decoration: const InputDecoration(
                            labelText: 'Region',
                          ),
                          items:
                              [
                                    SomaliaLocations.allSomalia,
                                    ...SomaliaLocations.regionNames,
                                  ]
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (v) => setState(() {
                            region = v ?? SomaliaLocations.allSomalia;
                            city = SomaliaLocations.allSomalia;
                          }),
                        ),
                      ),
                      SizedBox(
                        width: fieldWidth,
                        child: DropdownButtonFormField<String>(
                          initialValue: city,
                          decoration: const InputDecoration(labelText: 'City'),
                          items: cityOptions
                              .map(
                                (e) =>
                                    DropdownMenuItem(value: e, child: Text(e)),
                              )
                              .toList(),
                          onChanged: region == SomaliaLocations.allSomalia
                              ? null
                              : (v) => setState(
                                  () => city = v ?? SomaliaLocations.allSomalia,
                                ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: jobs.isEmpty
              ? const Center(child: Text('No matching jobs'))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  children: jobs
                      .map(
                        (j) => JobCard(
                          job: j,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => JobDetailsScreen(job: j),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }
}

class SavedTab extends StatelessWidget {
  const SavedTab({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final jobs = p.jobs.where((j) => p.savedJobIds.contains(j.id)).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'Saved jobs',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
        ),
        Expanded(
          child: jobs.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.favorite_border_rounded,
                        size: 64,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 12),
                      Text('No saved jobs yet'),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: jobs
                      .map(
                        (j) => JobCard(
                          job: j,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => JobDetailsScreen(job: j),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }
}

class ApplicationsTab extends StatelessWidget {
  const ApplicationsTab({super.key});
  @override
  Widget build(BuildContext context) {
    final apps = context.watch<AppProvider>().applications;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'My applications',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
        ),
        Expanded(
          child: apps.isEmpty
              ? const Center(
                  child: Text('You have not applied to any jobs yet'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: apps.length,
                  itemBuilder: (_, i) {
                    final a = apps[i];
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(14),
                        title: Text(
                          a.jobTitle,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text('${a.company} • ${a.status}'),
                        trailing: _status(a.status),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _status(String s) {
    final c = s == 'Accepted'
        ? AppTheme.success
        : s == 'Rejected'
        ? AppTheme.expired
        : s == 'Pending'
        ? AppTheme.primary
        : Colors.orange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: c.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        s,
        style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final items = [
      (
        'Edit profile',
        Icons.edit_outlined,
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const EditProfileScreen()),
        ),
      ),
      (
        'Notifications',
        Icons.notifications_outlined,
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NotificationsScreen()),
        ),
      ),
      (
        'Settings',
        Icons.settings_outlined,
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SettingsScreen()),
        ),
      ),
      (
        'Logout',
        Icons.logout_rounded,
        () {
          p.logout();
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const AuthScreen()),
            (_) => false,
          );
        },
      ),
    ];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Profile',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 22),
        Center(
          child: Column(
            children: [
              const CircleAvatar(
                radius: 48,
                backgroundColor: AppTheme.primary,
                child: Text(
                  'A',
                  style: TextStyle(
                    fontSize: 34,
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                p.userName,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Text(
                'Product Designer',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        ...items.map(
          (item) => Card(
            child: ListTile(
              leading: Icon(item.$2),
              title: Text(item.$1),
              trailing: const Icon(Icons.chevron_right),
              onTap: item.$3,
            ),
          ),
        ),
      ],
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Notifications')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const CircleAvatar(
              child: Icon(Icons.assignment_turned_in_outlined),
            ),
            title: const Text('Application update'),
            subtitle: const Text(
              'Your profile is ready to submit applications.',
            ),
            trailing: Text(
              'Now',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
            ),
          ),
        ),
      ],
    ),
  );
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final name = TextEditingController(text: 'Ayaan Maxamed');
  final phone = TextEditingController();
  final title = TextEditingController(text: 'Product Designer');

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Edit profile')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextField(
          controller: name,
          decoration: const InputDecoration(labelText: 'Full name'),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: phone,
          decoration: const InputDecoration(labelText: 'Phone number'),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: title,
          decoration: const InputDecoration(labelText: 'Professional title'),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 54,
          child: FilledButton(
            onPressed: () {
              context.read<AppProvider>().userName = name.text;
              Navigator.pop(context);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Profile updated')));
            },
            child: const Text('Save changes'),
          ),
        ),
      ],
    ),
  );
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool applicationNotifications = true;
  bool marketingNotifications = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwitchListTile(
          value: applicationNotifications,
          onChanged: (v) => setState(() => applicationNotifications = v),
          title: const Text('Application notifications'),
        ),
        SwitchListTile(
          value: marketingNotifications,
          onChanged: (v) => setState(() => marketingNotifications = v),
          title: const Text('Marketing updates'),
        ),
      ],
    ),
  );
}
