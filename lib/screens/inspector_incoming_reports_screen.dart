import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/modern_ui.dart';
import 'inspector_view_report_screen.dart';

class InspectorIncomingReportsScreen extends StatefulWidget {
  const InspectorIncomingReportsScreen({super.key});

  @override
  State<InspectorIncomingReportsScreen> createState() =>
      _InspectorIncomingReportsScreenState();
}

class _InspectorIncomingReportsScreenState
    extends State<InspectorIncomingReportsScreen> {
  List<dynamic> _reports = [];
  List<dynamic> _filteredReports = [];
  bool _isLoading = true;
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();
    _fetchReports();
  }

  Future<void> _fetchReports() async {
    final reports = await ApiService.getInspectorIncoming();
    if (mounted) {
      setState(() {
        _reports = reports;
        _filterReports();
        _isLoading = false;
      });
    }
  }

  void _filterReports() {
    if (_selectedDateRange == null) {
      _filteredReports = _reports;
    } else {
      _filteredReports = _reports.where((r) {
        // Assume 'createdAt' or 'date' field exists, parsing it.
        // Fallback to now if missing for safety.
        final dateStr =
            r['createdAt'] ?? r['date'] ?? DateTime.now().toIso8601String();
        final date = DateTime.tryParse(dateStr) ?? DateTime.now();
        return date.isAfter(
              _selectedDateRange!.start.subtract(const Duration(days: 1)),
            ) &&
            date.isBefore(_selectedDateRange!.end.add(const Duration(days: 1)));
      }).toList();
    }
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: kColorAccentPurple,
              onPrimary: Colors.white,
              surface: kColorBackgroundDark,
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: kColorBackgroundLight,
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDateRange = picked;
        _filterReports();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Incoming for Review',
      actions: [
        IconButton(
          icon: const Icon(Icons.calendar_month, color: Colors.white),
          onPressed: _pickDateRange,
        ),
        if (_selectedDateRange != null)
          IconButton(
            icon: const Icon(Icons.filter_alt_off, color: Colors.redAccent),
            onPressed: () {
              setState(() {
                _selectedDateRange = null;
                _filterReports();
              });
            },
          ),
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.white),
          onPressed: _fetchReports,
        ),
      ],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : Column(
              children: [
                if (_selectedDateRange != null)
                  Container(
                    width: double.infinity,
                    color: Colors.white.withOpacity(0.1),
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      'Filter by Date: ${_selectedDateRange!.start.toString().split(' ')[0]} - ${_selectedDateRange!.end.toString().split(' ')[0]}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                Expanded(
                  child: _filteredReports.isEmpty
                      ? const Center(
                          child: Text(
                            'No New Tasks',
                            style: TextStyle(color: Colors.white),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredReports.length,
                          itemBuilder: (context, index) {
                            final report = _filteredReports[index];
                            final dateStr =
                                report['createdAt'] ??
                                report['date'] ??
                                'Unspecified';
                            // Extract just YYYY-MM-DD
                            final dateDisplay = dateStr.toString().split(
                              'T',
                            )[0];

                            return GlassCard(
                              child: ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withOpacity(0.2),
                                  ),
                                  child: const Icon(
                                    Icons.priority_high,
                                    color: Colors.yellowAccent,
                                  ),
                                ),
                                title: Text(
                                  report['incidentType'] ?? 'Untitled',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Report ID: #${report['id']}',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.7),
                                      ),
                                    ),
                                    Text(
                                      'Date: $dateDisplay',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.5),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: Colors.black,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  onPressed: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            InspectorViewReportScreen(
                                              report: report,
                                            ),
                                      ),
                                    );
                                    _fetchReports();
                                  },
                                  child: const Text('Review'),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
