import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import '../widgets/modern_ui.dart';

class CreateReportScreen extends StatefulWidget {
  final String fullName;
  final String email;
  final String
  reportType; // 'General' (Employee), 'CAPA', 'Training', 'Normal' (Inspector)

  const CreateReportScreen({
    super.key,
    this.fullName = 'محمد أحمد',
    this.email = 'emp@test.com',
    this.reportType = 'General',
  });

  @override
  State<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends State<CreateReportScreen> {
  final _formKey = GlobalKey<FormState>();

  // General Fields
  String? _selectedOption;
  final TextEditingController _descriptionController = TextEditingController();

  // CAPA Fields
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _equipmentController = TextEditingController();
  String _capaType = 'Health & Safety (HS)';
  String _riskLevel = 'Low';
  String _unsafeCase = 'Unsafe Act';

  // Accident Fields
  final TextEditingController _accidentTimeController = TextEditingController();
  final TextEditingController _injuredPersonController =
      TextEditingController();
  final TextEditingController _actionTakenController = TextEditingController();
  String _injuryType = 'First Aid';

  bool _isLoading = false;
  XFile? _pickedFile;
  final ImagePicker _picker = ImagePicker();

  // Options
  final List<String> _employeeOptions = [
    'HIRA',
    'Near Miss',
    'Report Other Issue',
  ];
  final List<String> _capaTypes = ['Health & Safety (HS)', 'Environmental'];
  final List<String> _riskLevels = ['High', 'Medium', 'Low'];
  final List<String> _unsafeCases = ['Unsafe Act', 'Unsafe Condition'];
  final List<String> _injuryTypes = [
    'First Aid',
    'Medical Treatment',
    'Lost Time Injury',
    'Fatality',
    'Near Miss',
    'Property Damage',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.reportType == 'General' || widget.reportType == 'Normal') {
      _selectedOption = _employeeOptions[0];
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        setState(() => _pickedFile = pickedFile);
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  void _showImageSourceActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Color(0xFF2A2D3E),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.white),
                title: const Text(
                  'Take Photo',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.white),
                title: const Text(
                  'Choose from Gallery',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    String title = 'Create New Report';
    if (widget.reportType == 'CAPA') title = 'CAPA Form';
    if (widget.reportType == 'Accident') title = 'Accident Report Form';

    return GradientScaffold(
      title: title,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GlassTextField(
                hint: 'Employee Name',
                initialValue: widget.fullName,
                readOnly: true,
                icon: Icons.person,
              ),

              if (widget.reportType == 'General' ||
                  widget.reportType == 'Normal') ...[
                _buildDropdown(
                  'Report Type',
                  _selectedOption!,
                  _employeeOptions,
                  (val) => setState(() => _selectedOption = val!),
                ),
                GlassTextField(
                  hint: 'Detailed Report Description...',
                  controller: _descriptionController,
                  maxLines: 5,
                  icon: Icons.description,
                ),
              ],

              if (widget.reportType == 'CAPA') ...[
                _buildDropdown(
                  'Report Type',
                  _capaType,
                  _capaTypes,
                  (val) => setState(() => _capaType = val!),
                ),
                GlassTextField(
                  hint: 'Location',
                  controller: _locationController,
                  icon: Icons.location_on,
                ),
                GlassTextField(
                  hint: 'Equipment No.',
                  controller: _equipmentController,
                  icon: Icons.build,
                ),
                GlassTextField(
                  hint: 'Description',
                  controller: _descriptionController,
                  maxLines: 3,
                  icon: Icons.description,
                ),
                _buildDropdown(
                  'Risk Level',
                  _riskLevel,
                  _riskLevels,
                  (val) => setState(() => _riskLevel = val!),
                ),
                _buildDropdown(
                  'Case Type',
                  _unsafeCase,
                  _unsafeCases,
                  (val) => setState(() => _unsafeCase = val!),
                ),
              ],

              if (widget.reportType == 'Accident') ...[
                GlassTextField(
                  hint: 'Location',
                  controller: _locationController,
                  icon: Icons.location_on,
                ),
                GlassTextField(
                  hint: 'Accident Time',
                  controller: _accidentTimeController,
                  icon: Icons.access_time,
                ),
                GlassTextField(
                  hint: 'Injured Person (Optional)',
                  controller: _injuredPersonController,
                  icon: Icons.person_off,
                ),
                _buildDropdown(
                  'Injury Type',
                  _injuryType,
                  _injuryTypes,
                  (val) => setState(() => _injuryType = val!),
                ),
                GlassTextField(
                  hint: 'Accident Description',
                  controller: _descriptionController,
                  maxLines: 3,
                  icon: Icons.description,
                ),
                GlassTextField(
                  hint: 'Immediate Action',
                  controller: _actionTakenController,
                  maxLines: 3,
                  icon: Icons.grading,
                ),
              ],

              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => _showImageSourceActionSheet(context),
                child: _pickedFile == null
                    ? Container(
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.5),
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.add_a_photo,
                                color: Colors.white,
                                size: 40,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Attach Image (Optional)",
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            kIsWeb
                                ? Image.network(
                                    _pickedFile!.path,
                                    height: 200,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  )
                                : Image.file(
                                    File(_pickedFile!.path),
                                    height: 200,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                            Container(
                              color: Colors.black54,
                              padding: const EdgeInsets.all(8),
                              child: const Icon(
                                Icons.edit,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),

              const SizedBox(height: 32),
              _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF4A00E0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: _submitReport,
                      child: const Text(
                        'Submit',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 12.0, bottom: 4),
          child: Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              dropdownColor: const Color(0xFF2A2D3E),
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: Colors.white70,
              ),
              style: const TextStyle(color: Colors.white, fontSize: 16),
              isExpanded: true,
              items: items
                  .map(
                    (type) => DropdownMenuItem(value: type, child: Text(type)),
                  )
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _submitReport() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      String? base64Image;
      if (_pickedFile != null) {
        List<int> imageBytes = await _pickedFile!.readAsBytes();
        base64Image = base64Encode(imageBytes);
      }

      // Explicitly typed Map<String, dynamic> to prevent inference issues
      final Map<String, dynamic> reportData = {
        'employeeName': widget.fullName,
        'email': widget.email,
        'reportType': widget.reportType,
        'status': 'Submitted',
        'createdAt': DateTime.now().toIso8601String(),
        'photoUrl': base64Image,
      };

      reportData['description'] = _descriptionController.text;

      if (widget.reportType == 'General' || widget.reportType == 'Normal') {
        reportData['incidentType'] = _selectedOption!;
      } else if (widget.reportType == 'CAPA') {
        reportData['incidentType'] = 'CAPA Report';
        reportData['location'] = _locationController.text;
        reportData['equipmentNumber'] = _equipmentController.text;
        reportData['riskLevel'] = _riskLevel;
        reportData['unsafeType'] = _unsafeCase;
      } else if (widget.reportType == 'Accident') {
        reportData['incidentType'] = 'Accident Report';
        reportData['location'] = _locationController.text;
        // Mapping Accident fields to existing backend columns (repurposing Training/Unused fields)
        reportData['trainingDuration'] = _accidentTimeController.text; // Time
        reportData['department'] =
            _injuredPersonController.text; // Injured Person
        reportData['trainingType'] = _injuryType; // Injury Type
        reportData['recommendations'] =
            _actionTakenController.text; // Immediate Action
      }

      final success = await ApiService.createReport(reportData);
      setState(() => _isLoading = false);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Submitted Successfully ✅'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Submission Failed ❌'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
