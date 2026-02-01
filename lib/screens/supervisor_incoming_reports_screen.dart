import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'supervisor_view_report_screen.dart';

class SupervisorIncomingReportsScreen extends StatefulWidget {
  final String? filterReportType; // 'CAPA', 'Accident', 'Normal'

  const SupervisorIncomingReportsScreen({super.key, this.filterReportType});

  @override
  State<SupervisorIncomingReportsScreen> createState() =>
      _SupervisorIncomingReportsScreenState();
}

class _SupervisorIncomingReportsScreenState
    extends State<SupervisorIncomingReportsScreen> {
  List<dynamic> _reports = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchReports();
  }

  Future<void> _fetchReports() async {
    final reports = await ApiService.getSupervisorIncoming();
    if (mounted) {
      setState(() {
        if (widget.filterReportType != null) {
          _reports = reports
              .where((r) => r['reportType'] == widget.filterReportType)
              .toList();
        } else {
          _reports = reports;
        }
        _isLoading = false;
      });
    }
  }

  String get _title {
    if (widget.filterReportType == null) return 'Supervisor - Incoming';
    if (widget.filterReportType == 'CAPA') return 'Review CAPA Forms';
    if (widget.filterReportType == 'Accident') return 'Review Accidents';
    return 'Review Normal Forms';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _fetchReports),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _reports.isEmpty
          ? Center(
              child: Text(
                'No reports ${widget.filterReportType ?? ''} for review',
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _reports.length,
              itemBuilder: (context, index) {
                final report = _reports[index];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.indigo,
                      child: Icon(Icons.assignment_ind, color: Colors.white),
                    ),
                    title: Text(report['incidentType'] ?? 'Report'),
                    subtitle: Text('Employee: ${report['employeeName']}'),
                    trailing: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                SupervisorViewReportScreen(report: report),
                          ),
                        ).then((value) => _fetchReports());
                      },
                      child: const Text('Take Action'),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
