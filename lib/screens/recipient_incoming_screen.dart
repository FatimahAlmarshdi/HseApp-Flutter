import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/modern_ui.dart';
import 'recipient_view_screen.dart';

class RecipientIncomingScreen extends StatefulWidget {
  const RecipientIncomingScreen({super.key});

  @override
  State<RecipientIncomingScreen> createState() =>
      _RecipientIncomingScreenState();
}

class _RecipientIncomingScreenState extends State<RecipientIncomingScreen> {
  List<dynamic> _reports = [];
  bool _isLoading = true;

  bool _isInit = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      _fetchReports();
      _isInit = false;
    }
  }

  Future<void> _fetchReports() async {
    final email = ModalRoute.of(context)?.settings.arguments as String?;
    if (email == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    final reports = await ApiService.getMyAssignedReports(email);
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
      title: 'Inbox Tasks',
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
                'No messages or tasks in inbox',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _reports.length,
              itemBuilder: (context, index) {
                final report = _reports[index];
                final bool isClosed = report['status'] == 'Closed';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RecipientViewScreen(report: report),
                        ),
                      ).then((value) => _fetchReports());
                    },
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isClosed
                              ? Colors.greenAccent.withOpacity(0.2)
                              : Colors.orangeAccent.withOpacity(0.2),
                        ),
                        child: Icon(
                          isClosed
                              ? Icons.verified_user_outlined
                              : Icons.assignment_outlined,
                          color: isClosed
                              ? Colors.greenAccent
                              : Colors.orangeAccent,
                        ),
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              report['incidentType'] ?? 'Untitled',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isClosed ? Colors.green : Colors.orange,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              isClosed ? 'Solved' : 'Work Task',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      subtitle: Text(
                        isClosed
                            ? 'Solved and Closed'
                            : (report['supervisorNote'] != null &&
                                  report['supervisorNote']
                                      .toString()
                                      .isNotEmpty)
                            ? 'Supervisor Note: ${report['supervisorNote']}'
                            : 'Urgent Corrective Action Required',
                        style: TextStyle(
                          color: isClosed
                              ? Colors.white.withOpacity(0.6)
                              : Colors.amberAccent,
                          fontWeight: isClosed
                              ? FontWeight.normal
                              : FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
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
