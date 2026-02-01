import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/modern_ui.dart';

class SupervisorViewSolvedScreen extends StatefulWidget {
  final Map<String, dynamic> report;
  const SupervisorViewSolvedScreen({super.key, required this.report});

  @override
  State<SupervisorViewSolvedScreen> createState() =>
      _SupervisorViewSolvedScreenState();
}

class _SupervisorViewSolvedScreenState
    extends State<SupervisorViewSolvedScreen> {
  final _noteController = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final report = widget.report;

    return GradientScaffold(
      title: 'Review Resolution',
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
                color: Colors.greenAccent.withOpacity(0.1),
                border: Border.all(color: Colors.greenAccent.withOpacity(0.5)),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.greenAccent),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Resolved by recipient. Please review and decide.',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            _buildSectionTitle('Original Report Details'),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoRow('Title', report['incidentType']),
                  _buildInfoRow('Employee', report['employeeName']),
                  _buildInfoRow('Description', report['description']),
                ],
              ),
            ),

            const SizedBox(height: 20),
            _buildSectionTitle('Recipient Reply (Solution)'),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoRow('From', report['assignedTo']),
                  if (report['solutionReply'] != null)
                    _buildInfoRow('General Reply', report['solutionReply']),
                  if (report['correctiveAction'] != null)
                    _buildInfoRow(
                      'Corrective Action',
                      report['correctiveAction'],
                    ),
                  if (report['preventiveAction'] != null)
                    _buildInfoRow(
                      'Preventive Action',
                      report['preventiveAction'],
                    ),
                ],
              ),
            ),

            if (report['photoUrl'] != null &&
                report['photoUrl'].toString().isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.network(
                    _getImageUrl(report['photoUrl']),
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox(),
                  ),
                ),
              ),

            const SizedBox(height: 24),
            GlassTextField(
              hint: 'Supervisor Notes (For archive or recipient if rejected)',
              controller: _noteController,
              maxLines: 3,
            ),

            const SizedBox(height: 24),
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(color: Colors.white),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: GradientButton(
                      text: 'Return to Recipient',
                      icon: Icons.reply,
                      colors: const [Colors.orange, Colors.deepOrange],
                      onPressed: () => _submitDecision('Return'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GradientButton(
                      text: 'Approve & Close',
                      icon: Icons.done_all,
                      colors: const [Colors.green, Colors.teal],
                      onPressed: () => _submitDecision('Approve'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  String _getImageUrl(String path) {
    if (path.startsWith('http')) return path;
    final base = ApiService.baseUrl.endsWith('/api')
        ? ApiService.baseUrl.substring(0, ApiService.baseUrl.length - 4)
        : ApiService.baseUrl;
    return '$base$path';
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4, right: 4),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitDecision(String decision) async {
    if (_noteController.text.isEmpty && decision == 'Return') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter reason for return to recipient'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Note: If decision is Approve, we treat it as confirming solution -> Close.
    // If Return, we reject solution -> Back to Recipient (Directed).

    final success = await ApiService.evaluateSolution(
      widget.report['id'],
      decision,
      _noteController.text.isEmpty && decision == 'Approve'
          ? 'Solution approved and report closed'
          : _noteController.text,
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            decision == 'Approve'
                ? 'Report closed successfully'
                : 'Report returned to recipient',
          ),
          backgroundColor: decision == 'Approve' ? Colors.green : Colors.orange,
        ),
      );
      Navigator.pop(context, true); // Return true to refresh list
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error executing operation'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
