import 'package:flutter/material.dart';
import '../widgets/modern_ui.dart';
import 'supervisor_incoming_reports_screen.dart';
import 'supervisor_manage_inspectors_screen.dart';

class SupervisorInspectorReportsMenuScreen extends StatelessWidget {
  const SupervisorInspectorReportsMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Review Inspector Reports',
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildMenuCard(
              context,
              'CAPA Forms',
              Icons.build_circle_outlined,
              Colors.orangeAccent,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SupervisorIncomingReportsScreen(
                    filterReportType: 'CAPA',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildMenuCard(
              context,
              'Accidents',
              Icons.warning_amber_rounded,
              Colors.redAccent,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SupervisorIncomingReportsScreen(
                    filterReportType: 'Accident',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildMenuCard(
              context,
              'Regular Forms',
              Icons.assignment_outlined,
              Colors.blueAccent,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SupervisorIncomingReportsScreen(
                    filterReportType: 'Normal',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Divider(color: Colors.white24),
            const SizedBox(height: 16),
            _buildMenuCard(
              context,
              'Manage Inspectors',
              Icons.manage_accounts_outlined,
              Colors.greenAccent,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SupervisorManageInspectorsScreen(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context,
    String title,
    IconData icon,
    Color iconColor,
    VoidCallback onTap,
  ) {
    return GlassCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(color: iconColor.withOpacity(0.4)),
            ),
            child: Icon(icon, color: iconColor, size: 32),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 20),
        ],
      ),
    );
  }
}
