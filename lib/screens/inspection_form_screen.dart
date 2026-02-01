import 'package:flutter/material.dart';
import '../widgets/modern_ui.dart';
import '../services/api_service.dart';

class InspectionFormScreen extends StatefulWidget {
  final String fullName;
  final String email;

  const InspectionFormScreen({
    super.key,
    required this.fullName,
    required this.email,
  });

  @override
  State<InspectionFormScreen> createState() => _InspectionFormScreenState();
}

class _InspectionFormScreenState extends State<InspectionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = true;
  bool _isSubmitting = false;
  List<dynamic> _questions = [];

  // Stores answers: QuestionID -> Answer Value
  final Map<int, dynamic> _answers = {};

  // Additional Report Fields
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() => _isLoading = true);
    final questions = await ApiService.getInspectionQuestions();
    setState(() {
      _questions = questions;
      _isLoading = false;
    });
  }

  Future<void> _submitSurvey() async {
    if (!_formKey.currentState!.validate()) return;

    // Check if Q20 implies skipping
    bool skipMaintenance = false;
    if (_answers.containsKey(20) &&
        _answers[20].toString().contains("لا، لا حاجة")) {
      skipMaintenance = true;
    }

    // Prepare responses list
    List<Map<String, dynamic>> responsesPayload = [];

    for (var q in _questions) {
      int id = q['id'];

      // Skip logic for Q21-25 if maintenance is not needed
      if (skipMaintenance && id >= 21 && id <= 25) continue;

      if (_answers.containsKey(id)) {
        responsesPayload.add({
          'questionId': id,
          'answer': _answers[id].toString(),
        });
      }
    }

    setState(() => _isSubmitting = true);

    final reportData = {
      'employeeName': widget.fullName,
      'email': widget.email,
      'reportType': 'Inspection',
      'incidentType': 'Inspection Checklist',
      'location': _locationController.text,
      'description': _descriptionController.text, // Any extra notes
      'status': 'Submitted',
    };

    final success = await ApiService.submitInspection(
      reportData,
      responsesPayload,
    );

    setState(() => _isSubmitting = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Survey submitted successfully')),
      );
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Submission failed, please try again')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Inspection Survey',
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildInfoCard(),
                  const SizedBox(height: 16),
                  ..._questions.map((q) => _buildQuestionCard(q)),
                  const SizedBox(height: 24),
                  GradientButton(
                    text: _isSubmitting ? 'Submitting...' : 'Submit Survey',
                    onPressed: _isSubmitting ? () {} : _submitSurvey,
                    icon: Icons.send,
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoCard() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Inspector: ${widget.fullName}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Email: ${widget.email}',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 16),
          GlassTextField(
            controller: _locationController,
            hint: 'Location / Area',
            icon: Icons.location_on,
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 12),
          GlassTextField(
            controller: _descriptionController,
            hint: 'General Notes (Optional)',
            icon: Icons.note,
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(dynamic question) {
    int id = question['id'];
    String text = question['questionText'];
    String type = question['questionType'];
    String optionsRaw = question['options'] ?? "";
    List<String> options = optionsRaw.split(',');

    // Logic: Hide Q21-25 if Q20 is "No..."
    if (id >= 21 && id <= 25) {
      if (_answers[20] != null &&
          _answers[20].toString().contains("لا، لا حاجة")) {
        return const SizedBox.shrink();
      }
    }

    return Card(
      color: Colors.white.withOpacity(0.1),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$id. $text',
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 8),
            if (type == 'Choice')
              ...options.map(
                (opt) => RadioListTile<String>(
                  contentPadding: EdgeInsets.zero, // Reduce padding
                  title: Text(
                    opt,
                    style: const TextStyle(color: Colors.white70),
                    softWrap: true,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  value: opt,
                  groupValue: _answers[id],
                  activeColor: kColorAccentPurple,
                  onChanged: (val) {
                    setState(() {
                      _answers[id] = val;
                    });
                  },
                ),
              ),
            if (type == 'Text')
              TextFormField(
                initialValue: _answers[id],
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Enter text here',
                  hintStyle: TextStyle(color: Colors.white30),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white30),
                  ),
                ),
                onChanged: (val) => _answers[id] = val,
              ),
            if (type == 'Upload')
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      // Simulate upload for now
                      setState(() {
                        _answers[id] = "File Uploaded (Simulated)";
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Image attached (Simulated)'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.camera_alt),
                    label: Text(
                      _answers[id] != null
                          ? 'Image Attached'
                          : 'Take Photo (Optional)',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _answers[id] != null
                          ? Colors.green
                          : kColorAccentPurple,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  if (_answers[id] == null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0, right: 8.0),
                      child: Text(
                        'You can skip adding an image and submit the form',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 12,
                        ),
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
