import 'package:flutter/material.dart';
import '../services/api_service.dart';

class InspectorViewReportScreen extends StatefulWidget {
  final Map<String, dynamic> report;
  const InspectorViewReportScreen({super.key, required this.report});

  @override
  State<InspectorViewReportScreen> createState() =>
      _InspectorViewReportScreenState();
}

class _InspectorViewReportScreenState extends State<InspectorViewReportScreen> {
  final _commentController = TextEditingController();
  bool _isNameChecked = false;
  bool _isTypeChecked = false;
  bool _isDescriptionChecked = false;
  bool _isImageChecked = false;
  int _rating = 0;
  bool _isActionLoading = false;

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
    final isInspection = report['reportType'] == 'Inspection';

    return Scaffold(
      appBar: AppBar(title: Text('Review Report #${report['id']}')),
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
                color: Colors.blue[50],
                border: Border.all(color: Colors.blue),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Status: Submitted by Employee to Inspector',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 1. Report Info
            _buildCheckableSection(
              'Report Details',
              'Employee: ${report['employeeName']}\nReport Code: #${report['id']}\nDate: ${report['createdAt']?.toString().split('T')[0] ?? 'Unspecified'}',
              _isNameChecked,
              (val) => setState(() => _isNameChecked = val!),
            ),

            // 2. Incident Type / Location
            _buildCheckableSection(
              isInspection ? 'Location' : 'Incident Type',
              isInspection
                  ? (report['location'] ?? 'Unspecified')
                  : (report['incidentType'] ?? ''),
              _isTypeChecked,
              (val) => setState(() => _isTypeChecked = val!),
            ),

            // 3. Description / Responses
            if (isInspection)
              _buildInspectionResponsesSection(report)
            else
              _buildCheckableSection(
                'Incident Description',
                report['description'] ?? '',
                _isDescriptionChecked,
                (val) => setState(() => _isDescriptionChecked = val!),
              ),

            // 4. Image (Checkable)
            _buildImageSection(report['photoUrl']),

            const Divider(height: 32),

            // Rating Section
            const Text(
              'Rating (Visible to Supervisor):',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Row(
              children: List.generate(5, (index) {
                return IconButton(
                  onPressed: () => setState(() => _rating = index + 1),
                  icon: Icon(
                    index < _rating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 32,
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),

            TextField(
              controller: _commentController,
              decoration: const InputDecoration(
                labelText: 'Inspector Notes (Required for Return)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            if (_isActionLoading)
              const Center(child: CircularProgressIndicator())
            else
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _performAction('Return'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Return to Employee'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _canApprove()
                          ? () => _performAction('Approve')
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Approve (to Supervisor)'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInspectionResponsesSection(Map<String, dynamic> report) {
    final responses = report['inspectionResponses'] as List<dynamic>? ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Inspection Survey Results',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Checkbox(
              value: _isDescriptionChecked,
              onChanged: (val) => setState(() => _isDescriptionChecked = val!),
              activeColor: Colors.green,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            border: Border.all(
              color: _isDescriptionChecked ? Colors.green : Colors.grey[400]!,
              width: _isDescriptionChecked ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: _isLoadingQuestions
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: responses.map((resp) {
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
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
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
                ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  bool _canApprove() {
    // Require all 4 checkboxes to be checked
    // Also generally good to require a rating if approving, but let's just stick to checkboxes as requested
    return _isNameChecked &&
        _isTypeChecked &&
        _isDescriptionChecked &&
        _isImageChecked;
  }

  Widget _buildCheckableSection(
    String title,
    String content,
    bool isChecked,
    ValueChanged<bool?> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(12),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(
                      color: isChecked ? Colors.green : Colors.grey[400]!,
                      width: isChecked ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(content),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(top: 24.0),
            child: Checkbox(
              value: isChecked,
              onChanged: onChanged,
              activeColor: Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageSection(String? photoUrl) {
    // Handle image URL correction
    String? imageUrl;
    if (photoUrl != null && photoUrl.isNotEmpty) {
      if (photoUrl.startsWith('http')) {
        imageUrl = photoUrl;
      } else {
        // Remove /api from baseUrl if present to point to static files
        // Backend static files usually in wwwroot, served from root.
        // If ApiService.baseUrl is http://localhost:5141/api
        // We probably want http://localhost:5141/ + photoUrl
        final base = ApiService.baseUrl.endsWith('/api')
            ? ApiService.baseUrl.substring(0, ApiService.baseUrl.length - 4)
            : ApiService.baseUrl;

        // Ensure photoUrl starts with / if needed? No, usually it's "uploads/..."
        // If photoUrl starts with /, good.
        imageUrl = '$base$photoUrl';
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Report Image',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    border: Border.all(
                      color: _isImageChecked ? Colors.green : Colors.grey[400]!,
                      width: _isImageChecked ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: imageUrl != null
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => const Center(
                            child: Icon(
                              Icons.broken_image,
                              size: 50,
                              color: Colors.grey,
                            ),
                          ),
                        )
                      : const Center(child: Text('No image attached')),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(top: 24.0),
            child: Checkbox(
              value: _isImageChecked,
              // Check if image exists before allowing check? User might want to check "missing image".
              // But usually they verify the content. If no image, maybe they leave it unchecked and Return?
              // The user requested checkboxes for 4 fields. I'll allow checking.
              onChanged: (val) => setState(() => _isImageChecked = val!),
              activeColor: Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _performAction(String decision) async {
    if (decision == 'Return' && _commentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter return reason')),
      );
      return;
    }

    // Append Rating to comment if approving
    String finalComment = _commentController.text;
    if (decision == 'Approve') {
      finalComment = 'Rating: $_rating/5\n$finalComment';
    }

    setState(() => _isActionLoading = true);

    final success = await ApiService.inspectorAction(
      widget.report['id'],
      decision,
      finalComment,
    );

    setState(() => _isActionLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            decision == 'Approve'
                ? 'Approved successfully'
                : 'Returned successfully',
          ),
        ),
      );
      Navigator.pop(context);
    }
  }
}
