import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../services/api_service.dart';
import '../widgets/modern_ui.dart';

class RecipientViewScreen extends StatefulWidget {
  final Map<String, dynamic> report;
  const RecipientViewScreen({super.key, required this.report});

  @override
  State<RecipientViewScreen> createState() => _RecipientViewScreenState();
}

class _RecipientViewScreenState extends State<RecipientViewScreen> {
  final _correctiveActionController = TextEditingController();
  final _preventiveActionController = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    final bool isCapa = report['reportType'] == 'CAPA';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isCapa ? 'CAPA #${report['id']}' : 'Report #${report['id']}',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image View (Base64 or URL)
            if (report['photoUrl'] != null &&
                report['photoUrl'].toString().isNotEmpty)
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          FullScreenImage(imageData: report['photoUrl']),
                    ),
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: _buildImage(report['photoUrl']),
                ),
              )
            else
              Container(
                height: 200,
                color: Colors.grey[800],
                child: const Center(
                  child: Text(
                    "No images attached",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),

            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _generateAndSharePdf(report),
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('Download / Send as PDF'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
            ),

            const SizedBox(height: 16),
            _buildSectionTitle('Report Details:'),
            Text(
              'Report Code: #${report['id']}',
              style: const TextStyle(
                color: kColorAccentPink,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isCapa
                  ? (report['incidentType'] ?? 'CAPA')
                  : (report['description'] ?? ''),
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),

            if (isCapa) ...[
              const SizedBox(height: 8),
              _buildInfoRow('Location:', report['location']),
              _buildInfoRow('Equipment:', report['equipmentNumber']),
              _buildInfoRow('Incident Type:', report['incidentType']),
              _buildInfoRow('Risk Level:', report['riskLevel']),
            ],

            if (report['reportType'] == 'Inspection') ...[
              const SizedBox(height: 16),
              _buildSectionTitle('Inspection Survey Results:'),
              _buildInspectionResponsesSummary(report),
            ],

            const SizedBox(height: 16),

            // Show Feedback/Result Section if Closed or Has Reply
            if (report['status'] == 'Closed' ||
                report['recipientReply'] != null) ...[
              _buildSectionTitle('Resolution Result:'),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: Colors.greenAccent.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (report['recipientReply'] != null) ...[
                      const Text(
                        'Recipient Actions:',
                        style: TextStyle(
                          color: Colors.greenAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        report['recipientReply'],
                        style: const TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                    ],
                    const Text(
                      'Final Management Note:',
                      style: TextStyle(
                        color: Colors.greenAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      report['finalNote'] ??
                          report['supervisorNote'] ??
                          'Report closed successfully',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Assigned Task View - Show Supervisor Notes
              _buildSectionTitle('Supervisor / Management Note:'),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Text(
                  report['supervisorNote'] ??
                      report['inspectorComment'] ??
                      'No additional notes',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],

            const SizedBox(height: 32),

            // Only show input fields if NOT Closed
            if (report['status'] != 'Closed') ...[
              if (isCapa) ...[
                _buildSectionTitle('Actions Required for Closure:'),
                const SizedBox(height: 8),
                _buildActionField(
                  'Corrective Action',
                  _correctiveActionController,
                ),
                const SizedBox(height: 16),
                _buildActionField(
                  'Preventive Action',
                  _preventiveActionController,
                ),
              ] else ...[
                _buildSectionTitle('Reply to Report:'),
                TextField(
                  controller: _correctiveActionController,
                  decoration: InputDecoration(
                    hintText: 'Type details of action taken here...',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    fillColor: Colors.white.withOpacity(0.05),
                    filled: true,
                  ),
                  maxLines: 4,
                  style: const TextStyle(color: Colors.white),
                ),
              ],

              const SizedBox(height: 24),
              _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  : GradientButton(
                      text: 'Send Reply to Supervisor',
                      onPressed: _sendReply,
                      icon: Icons.check_circle_outline,
                    ),
            ] else ...[
              // Closed View Action
              Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.verified,
                      color: Colors.greenAccent,
                      size: 48,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'This report is closed',
                      style: TextStyle(
                        color: Colors.greenAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white24),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 12,
                        ),
                      ),
                      child: const Text(
                        'Return to Inbox',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInspectionResponsesSummary(Map<String, dynamic> report) {
    final responses = report['inspectionResponses'] as List<dynamic>? ?? [];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: responses.map((resp) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Text(
              'Question #${resp['questionId']}: ${resp['answer']}',
              style: const TextStyle(color: Colors.white70),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 17,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Text(
            '$label ',
            style: TextStyle(color: Colors.white.withOpacity(0.6)),
          ),
          Text(value ?? '-', style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildActionField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        fillColor: Colors.black26,
        filled: true,
      ),
      maxLines: 2,
      style: const TextStyle(color: Colors.white),
    );
  }

  Widget _buildImage(String data) {
    if (data.startsWith('http')) {
      return Image.network(data, height: 250, fit: BoxFit.cover);
    } else {
      try {
        return Image.memory(base64Decode(data), height: 250, fit: BoxFit.cover);
      } catch (e) {
        return const Center(child: Text("Error loading image"));
      }
    }
  }

  Future<void> _generateAndSharePdf(Map<String, dynamic> report) async {
    // 1. If official PDF exists, download and share it
    if (report['pdfUrl'] != null && report['pdfUrl'].toString().isNotEmpty) {
      final pdfUrl = _getImageUrl(
        report['pdfUrl'],
      ); // Use same helper logic for URL
      try {
        final response = await http.get(Uri.parse(pdfUrl));
        if (response.statusCode == 200) {
          await Printing.sharePdf(
            bytes: response.bodyBytes,
            filename: 'Official_Report_${report['id']}.pdf',
          );
          return;
        }
      } catch (e) {
        // Fallback to local generation if download fails
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to download official file, generating local copy...',
              ),
            ),
          );
        }
      }
    }

    // 2. Fallback: Local Generation
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.cairoRegular();
    pw.MemoryImage? pdfImage;
    if (report['photoUrl'] != null &&
        !report['photoUrl'].toString().startsWith('http')) {
      try {
        pdfImage = pw.MemoryImage(base64Decode(report['photoUrl']));
      } catch (_) {}
    } else if (report['photoUrl'] != null &&
        report['photoUrl'].toString().startsWith('http')) {
      // Try fetching network image for PDF
      try {
        final resp = await http.get(
          Uri.parse(_getImageUrl(report['photoUrl'])),
        );
        if (resp.statusCode == 200) pdfImage = pw.MemoryImage(resp.bodyBytes);
      } catch (_) {}
    }

    pdf.addPage(
      pw.Page(
        theme: pw.ThemeData.withFont(base: font),
        textDirection: pw.TextDirection.rtl,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text(
                  "Accident / Safety Report",
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text("Report ID: ${report['id']}"),
              pw.Text("Type: ${report['incidentType']}"),
              if (report['location'] != null)
                pw.Text("Location: ${report['location']}"),
              if (report['status'] == 'Closed')
                pw.Text(
                  "Status: Closed (Approved)",
                  style: pw.TextStyle(color: PdfColors.green),
                ),

              pw.SizedBox(height: 20),
              pw.Text(
                "Description:",
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.Text(report['description'] ?? ''),

              if (report['solutionReply'] != null) ...[
                pw.SizedBox(height: 10),
                pw.Text(
                  "Resolution Reply:",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(report['solutionReply']),
              ],

              if (report['supervisorNote'] != null) ...[
                pw.SizedBox(height: 10),
                pw.Text(
                  "Supervisor Notes:",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(report['supervisorNote']),
              ],

              pw.SizedBox(height: 20),
              if (pdfImage != null)
                pw.Container(height: 300, child: pw.Image(pdfImage)),
            ],
          );
        },
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'report_${report['id']}.pdf',
    );
  }

  String _getImageUrl(String path) {
    if (path.startsWith('http')) return path;
    final base = ApiService.baseUrl.endsWith('/api')
        ? ApiService.baseUrl.substring(0, ApiService.baseUrl.length - 4)
        : ApiService.baseUrl;
    return '$base$path';
  }

  Future<void> _sendReply() async {
    if (_correctiveActionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete required fields')),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Determine if it's CAPA or General
    bool isCapa = widget.report['reportType'] == 'CAPA';

    final success = await ApiService.submitCapaResponse(
      widget.report['id'],
      _correctiveActionController.text,
      isCapa ? _preventiveActionController.text : '',
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Reply sent to Supervisor')));
      Navigator.pop(context);
    }
  }
}

class FullScreenImage extends StatelessWidget {
  final String imageData;
  const FullScreenImage({super.key, required this.imageData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: InteractiveViewer(
          child: imageData.startsWith('http')
              ? Image.network(imageData)
              : Image.memory(base64Decode(imageData)),
        ),
      ),
    );
  }
}
