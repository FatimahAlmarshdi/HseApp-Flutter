import 'package:flutter/material.dart';
import '../services/api_service.dart';

class SupervisorViewReportScreen extends StatefulWidget {
  final Map<String, dynamic> report;
  const SupervisorViewReportScreen({super.key, required this.report});

  @override
  State<SupervisorViewReportScreen> createState() =>
      _SupervisorViewReportScreenState();
}

class _SupervisorViewReportScreenState
    extends State<SupervisorViewReportScreen> {
  final _noteController = TextEditingController();
  final _assignToController = TextEditingController();

  bool _showAssignField = false;
  bool _isLoading = false;

  List<dynamic> _questions = [];
  bool _isLoadingQuestions = false;

  @override
  void initState() {
    super.initState();
    if (widget.report['reportType'] == 'Inspection') {
      _loadQuestions();
    }
  }

  Future<void> _loadQuestions() async {
    setState(() => _isLoadingQuestions = true);
    final questions = await ApiService.getInspectionQuestions();
    setState(() {
      _questions = questions;
      _isLoadingQuestions = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final report = widget.report;

    return Scaffold(
      appBar: AppBar(title: Text('Approve Report #${report['id']}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.amber[50],
                border: Border.all(color: Colors.amber),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.amber),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Status: Reviewed by Inspector - Awaiting your approval',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.amber,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            _buildImageSection(report['photoUrl']),

            _buildDataSection('Employee', report['employeeName']),

            if (report['reportType'] == 'Inspection')
              _buildInspectionResponsesSection(report)
            else ...[
              _buildDataSection('Incident Type', report['incidentType']),
              _buildDataSection('Description', report['description']),
            ],

            // Highlighted Inspector Evaluation
            _buildDataSection(
              'Inspector Evaluation & Notes',
              report['inspectorComment'] ?? 'No evaluation',
              color: Colors.indigo[50],
              titleColor: Colors.indigo,
              borderColor: Colors.indigo,
            ),

            const SizedBox(height: 24),
            if (_showAssignField)
              TextField(
                controller: _assignToController,
                decoration: const InputDecoration(
                  labelText: 'Assignee Name / Email',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Color(0xFFFFF3E0),
                ),
              ),

            const SizedBox(height: 16),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Supervisor Note / Rejection Reason',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),

            const SizedBox(height: 24),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else
              Column(
                children: [
                  if (_showAssignField)
                    ElevatedButton.icon(
                      icon: const Icon(Icons.send),
                      label: const Text('Confirm Directing'),
                      onPressed: () => _performAction('Direct'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _performAction('Reject'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            child: const Text('Reject'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() => _showAssignField = true);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                            ),
                            child: const Text('Direct to Assignee'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _performAction('FinalApprove'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),
                            child: const Text('Final Approve'),
                          ),
                        ),
                      ],
                    ),

                  if (_showAssignField)
                    TextButton(
                      onPressed: () => setState(() => _showAssignField = false),
                      child: const Text('Cancel Directing'),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection(String? photoUrl) {
    if (photoUrl == null || photoUrl.isEmpty) return const SizedBox.shrink();

    String imageUrl = photoUrl;
    if (!photoUrl.startsWith('http')) {
      final base = ApiService.baseUrl.endsWith('/api')
          ? ApiService.baseUrl.substring(0, ApiService.baseUrl.length - 4)
          : ApiService.baseUrl;
      imageUrl = '$base$photoUrl';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
        image: DecorationImage(
          image: NetworkImage(imageUrl),
          fit: BoxFit.cover,
          onError: (_, __) {},
        ),
      ),
      child: null,
    );
  }

  Future<void> _performAction(String decision) async {
    if (decision == 'Direct' && _assignToController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter assignee name')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final success = await ApiService.supervisorAction(
      widget.report['id'],
      decision,
      _noteController.text,
      _assignToController.text,
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Action executed successfully')),
      );
      Navigator.pop(context);
    }
  }

  Widget _buildDataSection(
    String title,
    String content, {
    Color? color,
    Color? titleColor,
    Color? borderColor,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color ?? Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor ?? Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: titleColor ?? Colors.grey[700],
            ),
          ),
          const SizedBox(height: 4),
          Text(content, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildInspectionResponsesSection(Map<String, dynamic> report) {
    final responses = report['inspectionResponses'] as List<dynamic>? ?? [];

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Inspection Survey Results',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: Colors.blue,
            ),
          ),
          const SizedBox(height: 8),
          if (_isLoadingQuestions)
            const Center(child: CircularProgressIndicator())
          else
            ...responses.map((resp) {
              final qId = resp['questionId'];
              final answer = resp['answer'];
              final qText = _questions.firstWhere(
                (q) => q['id'] == qId,
                orElse: () => {'questionText': 'Question #$qId'},
              )['questionText'];

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(color: Colors.black87),
                    children: [
                      TextSpan(
                        text: '$qId. $qText: ',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(
                        text: answer,
                        style: const TextStyle(color: Colors.blueAccent),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
        ],
      ),
    );
  }
}
