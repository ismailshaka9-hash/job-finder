import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';

import '../core/theme.dart';
import '../models/job.dart';
import '../providers/app_provider.dart';

class JobDetailsScreen extends StatelessWidget {
  final Job job;
  const JobDetailsScreen({super.key, required this.job});
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final saved = provider.savedJobIds.contains(job.id);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Job details'),
        actions: [
          IconButton(
            onPressed: () => provider.toggleSaved(job.id),
            icon: Icon(
              saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: saved ? AppTheme.expired : null,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.business_rounded,
                    color: AppTheme.primary,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 14),
                Text(job.title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 5),
                Text(job.company, style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _detailChip(
                      Icons.location_on_outlined,
                      '${job.city}, ${job.region}',
                    ),
                    _detailChip(Icons.business_outlined, job.location),
                    _detailChip(Icons.work_outline, job.jobType),
                    _detailChip(Icons.public_outlined, job.workType),
                    _detailChip(Icons.payments_outlined, job.salary),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Deadline: ${DateFormat('d MMM yyyy').format(job.deadline)}',
                  style: TextStyle(
                    color: job.isExpired ? AppTheme.expired : Colors.grey,
                    fontWeight: job.isExpired
                        ? FontWeight.w800
                        : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _section('About the role', job.description),
          _sectionList('Responsibilities', job.responsibilities),
          _sectionList('Requirements', job.requirements),
          _sectionList('Benefits', job.benefits),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: job.isExpired
                  ? null
                  : () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ApplyJobScreen(job: job),
                      ),
                    ),
              style: FilledButton.styleFrom(
                backgroundColor: job.isExpired ? Colors.grey : AppTheme.primary,
              ),
              child: Text(job.isExpired ? 'JOB EXPIRED' : 'Apply now'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailChip(IconData icon, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFFF5F7FC),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppTheme.primary),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
  Widget _section(String title, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(text, style: const TextStyle(color: Colors.grey, height: 1.55)),
      ],
    ),
  );
  Widget _sectionList(String title, List<String> items) =>
      _section(title, items.map((e) => '• $e').join('\n'));
}

class ApplyJobScreen extends StatefulWidget {
  final Job job;
  const ApplyJobScreen({super.key, required this.job});
  @override
  State<ApplyJobScreen> createState() => _ApplyJobScreenState();
}

class _ApplyJobScreenState extends State<ApplyJobScreen> {
  final name = TextEditingController(text: 'Ayaan Maxamed');
  final email = TextEditingController(text: 'ayaan@example.com');
  final phone = TextEditingController();
  final letter = TextEditingController();
  PlatformFile? cv;
  bool loading = false;

  Future<void> pickCv() async {
    final r = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );
    if (r != null) setState(() => cv = r.files.single);
  }

  Future<void> submit() async {
    if (name.text.isEmpty ||
        !email.text.contains('@') ||
        phone.text.isEmpty ||
        cv == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Complete all fields and attach a PDF resume'),
        ),
      );
      return;
    }
    setState(() => loading = true);
    try {
      await context.read<AppProvider>().submitApplication(widget.job, {
        'name': name.text,
        'email': email.text,
        'phone': phone.text,
        'letter': letter.text,
        'cv': cv!.name,
      });
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          icon: const Icon(
            Icons.check_circle_rounded,
            color: AppTheme.success,
            size: 64,
          ),
          title: const Text('Application submitted'),
          content: const Text(
            'Your application was sent successfully. You can track its status in My Applications.',
          ),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Apply for job')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(widget.job.title, style: Theme.of(context).textTheme.titleLarge),
        Text(widget.job.company, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 24),
        TextField(
          controller: name,
          decoration: const InputDecoration(
            labelText: 'Full name',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Email address',
            prefixIcon: Icon(Icons.mail_outline),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: phone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Phone number',
            prefixIcon: Icon(Icons.phone_outlined),
          ),
        ),
        const SizedBox(height: 14),
        InkWell(
          onTap: pickCv,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE3E7EF)),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.upload_file_rounded, color: AppTheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    cv?.name ?? 'Upload CV / Resume (PDF)',
                    style: TextStyle(
                      color: cv == null ? Colors.grey : AppTheme.text,
                    ),
                  ),
                ),
                const Icon(Icons.attach_file_rounded, color: Colors.grey),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: letter,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'Cover letter',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 54,
          child: FilledButton(
            onPressed: loading ? null : submit,
            child: loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Submit application'),
          ),
        ),
      ],
    ),
  );
}
