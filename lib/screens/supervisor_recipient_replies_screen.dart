import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/modern_ui.dart';
import 'supervisor_view_solved_screen.dart';

class SupervisorRecipientRepliesScreen extends StatefulWidget {
  const SupervisorRecipientRepliesScreen({super.key});

  @override
  State<SupervisorRecipientRepliesScreen> createState() =>
      _SupervisorRecipientRepliesScreenState();
}

class _SupervisorRecipientRepliesScreenState
    extends State<SupervisorRecipientRepliesScreen> {
  List<dynamic> _reports = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchReports();
  }

  Future<void> _fetchReports() async {
    final reports = await ApiService.getSupervisorSolved();
    if (mounted) {
      setState(() {
        _reports = reports;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Recipient Replies (Solutions)',
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.white),
          onPressed: _fetchReports,
        ),
      ],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : _reports.isEmpty
          ? const Center(
              child: Text(
                'No new replies from recipients',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _reports.length,
              itemBuilder: (context, index) {
                final report = _reports[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              SupervisorViewSolvedScreen(report: report),
                        ),
                      ).then((value) => _fetchReports());
                    },
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.greenAccent.withOpacity(0.2),
                          border: Border.all(color: Colors.greenAccent),
                        ),
                        child: const Icon(
                          Icons.check_circle_outline,
                          color: Colors.greenAccent,
                        ),
                      ),
                      title: Text(
                        report['incidentType'] ?? 'Processed Report',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reply from: ${report['assignedTo'] ?? 'Recipient'}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Solution: ${report['solutionReply'] ?? report['correctiveAction'] ?? 'No details'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.white38,
                        size: 16,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
