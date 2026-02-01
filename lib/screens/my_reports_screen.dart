import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/modern_ui.dart';

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  List<dynamic> _reports = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchReports();
  }

  Future<void> _fetchReports() async {
    final reports = await ApiService.getMyReports();
    if (mounted) {
      setState(() {
        _reports = reports;
        _isLoading = false;
      });
    }
  }

  Color _getStatusColor(String status) {
    if (status == 'Approved' || status == 'FinalApproved' || status == 'Closed')
      return Colors.greenAccent;
    if (status == 'Rejected') return Colors.redAccent;
    if (status == 'Returned') return Colors.orangeAccent;
    if (status == 'Directed') return Colors.blueAccent;
    if (status == 'Solved') return Colors.cyanAccent;
    return Colors.white;
  }

  IconData _getReportIcon(String? reportType) {
    if (reportType == 'Accident') return Icons.warning_amber_rounded;
    if (reportType == 'CAPA') return Icons.build_circle_outlined;
    if (reportType == 'Training') return Icons.school;
    return Icons.article;
  }

  String _getTranslatedStatus(String status) {
    if (status == 'Submitted') return 'Submitted (New)';
    if (status == 'Reviewed') return 'Reviewed';
    if (status == 'Returned') return 'Returned';
    if (status == 'FinalApproved') return 'Final Approved';
    if (status == 'Rejected') return 'Rejected';
    if (status == 'Directed') return 'In Progress (Directed)';
    if (status == 'Solved') return 'Solved';
    if (status == 'Closed') return 'Closed';
    return status;
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'My Reports',
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : _reports.isEmpty
          ? const Center(
              child: Text(
                "No Reports Found",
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
                    leading: CircleAvatar(
                      backgroundColor: Colors.white.withOpacity(0.2),
                      child: Icon(
                        _getReportIcon(report['reportType']),
                        color: _getStatusColor(report['status'] ?? ''),
                      ),
                    ),
                    title: Text(
                      report['incidentType'] ?? 'Untitled',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          report['description'] ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(
                              report['status'] ?? '',
                            ).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _getStatusColor(
                                report['status'] ?? '',
                              ).withOpacity(0.5),
                            ),
                          ),
                          child: Text(
                            _getTranslatedStatus(report['status'] ?? ''),
                            style: TextStyle(
                              fontSize: 10,
                              color: _getStatusColor(report['status'] ?? ''),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
