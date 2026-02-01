import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/modern_ui.dart';

class SupervisorReviewReportsScreen extends StatefulWidget {
  const SupervisorReviewReportsScreen({super.key});

  @override
  State<SupervisorReviewReportsScreen> createState() =>
      _SupervisorReviewReportsScreenState();
}

class _SupervisorReviewReportsScreenState
    extends State<SupervisorReviewReportsScreen> {
  List<dynamic> _reports = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchReports();
  }

  Future<void> _fetchReports() async {
    // We assume getSupervisorSolved returns reports redirected to recipients that are now solved
    final reports = await ApiService.getSupervisorSolved();
    if (mounted) {
      setState(() {
        _reports = reports;
        _isLoading = false;
      });
    }
  }

  Future<void> _notifyEmployee(int reportId) async {
    final noteController = TextEditingController(text: 'Solved');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Close and Send to Employee'),
        content: TextField(
          controller: noteController,
          decoration: const InputDecoration(labelText: 'Supervisor Comment'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await ApiService.evaluateSolution(
                reportId,
                'Approve',
                noteController.text,
              );
              if (success && mounted) {
                Navigator.pop(context);
                _fetchReports();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Report closed and employee notified'),
                  ),
                );
              }
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Review Solved Reports',
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : _reports.isEmpty
          ? const Center(
              child: Text(
                'No solved reports for review',
                style: TextStyle(color: Colors.white),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _reports.length,
              itemBuilder: (context, index) {
                final report = _reports[index];
                return GlassCard(
                  child: ListTile(
                    leading: const Icon(
                      Icons.check_circle,
                      color: Colors.greenAccent,
                    ),
                    title: Text(
                      report['incidentType'] ?? 'Untitled',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      'Employee: ${report['employeeName']}\nSolution: ${report['recipientReply'] ?? ''}',
                      style: TextStyle(color: Colors.white.withOpacity(0.7)),
                    ),
                    trailing: ElevatedButton(
                      onPressed: () => _notifyEmployee(report['id']),
                      child: const Text('Direct to Employee'),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// 8. شاشة اعتماد المشرف
class SupervisorApprovalScreen extends StatelessWidget {
  const SupervisorApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Approve Report')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Full report details will appear here...',
              style: TextStyle(color: Colors.grey),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    child: const Text('Reject (with reason)'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                    child: const Text('Final Approve'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// 9. شاشة البلاغات المعتمدة نهائياً
class FinalReportsScreen extends StatelessWidget {
  const FinalReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Approved Reports Archive')),
      body: const Center(child: Text('Approved Reports Table (View Only)')),
    );
  }
}

// 11. شاشة إرسال التوعية
class SendAwarenessScreen extends StatelessWidget {
  const SendAwarenessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Send Awareness Message')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextFormField(
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Awareness Message Text',
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: 'All',
              items: const [
                DropdownMenuItem(value: 'All', child: Text('All Employees')),
                DropdownMenuItem(
                  value: 'Field Employees',
                  child: Text('Field Employees'),
                ),
              ],
              onChanged: (v) {},
              decoration: const InputDecoration(labelText: 'Target Audience'),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.send),
              label: const Text('Send Awareness'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
