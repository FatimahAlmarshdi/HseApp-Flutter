import 'dart:ui';
import 'package:flutter/material.dart';
import '../widgets/modern_ui.dart';
import '../theme/app_theme.dart';
import 'profile_screen.dart';
import 'create_report_screen.dart';
import 'inspection_form_screen.dart';
import 'supervisor_incoming_reports_screen.dart';
import 'supervisor_inspector_menu_screen.dart';
import 'supervisor_recipient_replies_screen.dart';

class DashboardScreen extends StatefulWidget {
  final String fullName;
  final String email;
  final String role;

  const DashboardScreen({
    super.key,
    this.fullName = 'Demo User',
    this.email = 'test@example.com',
    this.role = 'Employee',
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      // Custom Header integrated into body for better control
      title: null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProfileScreen(
                  fullName: widget.fullName,
                  email: widget.email,
                  role: widget.role,
                ),
              ),
            );
          }
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Theme.of(context).cardColor,
        selectedItemColor: HSETheme.primaryGreen,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_rounded),
            label: 'Services',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics_outlined),
            label: 'Reports',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildSafetyAwareness(),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                'Quick Services',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _buildRoleMenu(context),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: HSETheme.primaryGreen, width: 2),
            ),
            child: CircleAvatar(
              radius: 24,
              backgroundColor: Colors.grey[200],
              child: Text(
                widget.fullName.isNotEmpty
                    ? widget.fullName[0].toUpperCase()
                    : 'U',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: HSETheme.primaryBlue,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              Text(
                widget.fullName,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_outlined),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyAwareness() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Text(
            'Safety Bulletin',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: HSETheme.primaryGreen,
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 180,
          child: PageView(
            controller: PageController(viewportFraction: 0.9),
            padEnds: false,
            children: [
              _buildAwarenessCard(
                'Safety is Everyone\'s Responsibility',
                'Working together for a safe and hazard-free environment',
              ),
              _buildAwarenessCard(
                'Emergency Procedures',
                'Know the emergency exits and assembly points at your location',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAwarenessCard(String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(right: 12, left: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: HSETheme.primaryBlue, // User requested specific blue background
      ),
      child: Stack(
        children: [
          // Optional: Overlay gradient for better text readability if we add image later
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  HSETheme.primaryBlue,
                  HSETheme.primaryGreen.withOpacity(0.5),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleMenu(BuildContext context) {
    if (widget.role == 'Employee') return _buildEmployeeMenu(context);
    if (widget.role == 'Inspector') return _buildInspectorMenu(context);
    if (widget.role == 'Supervisor') return _buildSupervisorMenu(context);
    return const Center(child: Text('Unknown Role'));
  }

  Widget _buildEmployeeMenu(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.0,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildStatCard(
          context,
          'New Report',
          'Create Report',
          Icons.add_circle_outline,
          HSETheme.primaryGreen,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CreateReportScreen(
                fullName: widget.fullName,
                email: widget.email,
                reportType: 'General',
              ),
            ),
          ),
        ),
        _buildStatCard(
          context,
          'My Reports',
          'My History',
          Icons.history,
          HSETheme.primaryBlue,
          () => Navigator.pushNamed(context, '/my_reports'),
        ),
        _buildStatCard(
          context,
          'Incoming Tasks',
          'Assigned Tasks',
          Icons.task_alt,
          HSETheme.primaryBlue,
          () => Navigator.pushNamed(
            context,
            '/recipient_incoming',
            arguments: widget.email,
          ),
        ),
        _buildStatCard(
          context,
          'Notifications',
          'Notifications',
          Icons.notifications_active_outlined,
          Colors.orangeAccent,
          () => Navigator.pushNamed(context, '/notifications'),
        ),
      ],
    );
  }

  Widget _buildInspectorMenu(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 0.9,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildStatCard(
          context,
          'Review Reports',
          'Review Reports',
          Icons.assignment_turned_in_outlined,
          HSETheme.primaryBlue,
          () => Navigator.pushNamed(context, '/incoming_reports'),
        ),
        _buildStatCard(
          context,
          'Inspection Form',
          'New Inspection',
          Icons.fact_check_outlined,
          HSETheme.primaryGreen,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => InspectionFormScreen(
                fullName: widget.fullName,
                email: widget.email,
              ),
            ),
          ),
        ),
        _buildStatCard(
          context,
          'Alerts',
          'Alerts',
          Icons.warning_amber_rounded,
          Colors.orange,
          () => Navigator.pushNamed(context, '/notifications'),
        ),
        _buildStatCard(
          context,
          'CAPA Action',
          'CAPA Request',
          Icons.construction,
          Colors.blueGrey,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CreateReportScreen(
                fullName: widget.fullName,
                email: widget.email,
                reportType: 'CAPA',
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSupervisorMenu(BuildContext context) {
    return Column(
      children: [
        GridView.count(
          shrinkWrap: true,
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.0,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _buildStatCard(
              context,
              'Employee Reports',
              'Employee Reports',
              Icons.group,
              HSETheme.primaryBlue,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SupervisorIncomingReportsScreen(
                    filterReportType: 'General',
                  ),
                ),
              ),
            ),
            _buildStatCard(
              context,
              'Inspector Reports',
              'Inspector Reports',
              Icons.manage_accounts,
              HSETheme.primaryGreen,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const SupervisorInspectorReportsMenuScreen(),
                ),
              ),
            ),
            _buildStatCard(
              context,
              'Incoming Replies',
              'Inbox Replies',
              Icons.mark_email_unread_outlined,
              Colors.teal,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const SupervisorRecipientRepliesScreen(),
                ),
              ),
            ),
            _buildStatCard(
              context,
              'Send Awareness',
              'Send Awareness',
              Icons.campaign_outlined,
              Colors.deepOrange,
              () => Navigator.pushNamed(context, '/send_awareness'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color iconColor,
    VoidCallback onTap,
  ) {
    // Determine card color: Dark Blue-ish for dark mode contexts or specific request
    // The user asked to replace "backgrounds black" with #0E4D89
    // In dark mode, GlassCard usually takes a dark surface color.
    // Let's force a style or ensure GlassCard uses the theme nicely.

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? HSETheme.primaryBlue.withOpacity(
                0.5,
              ) // Blue-ish background in dark mode
            : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white
                              : HSETheme.primaryBlue,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: iconColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: iconColor, size: 24),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        subtitle,
                        style: TextStyle(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white70
                              : Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 14,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white38
                          : Colors.grey[400],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
