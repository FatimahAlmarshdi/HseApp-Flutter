import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/modern_ui.dart';

class SupervisorManageInspectorsScreen extends StatefulWidget {
  const SupervisorManageInspectorsScreen({super.key});

  @override
  State<SupervisorManageInspectorsScreen> createState() =>
      _SupervisorManageInspectorsScreenState();
}

class _SupervisorManageInspectorsScreenState
    extends State<SupervisorManageInspectorsScreen> {
  List<dynamic> _users = [];
  List<dynamic> _filteredUsers = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    setState(() => _isLoading = true);
    final users = await ApiService.getUsers();
    if (mounted) {
      setState(() {
        _users = users;
        _filteredUsers = users;
        _isLoading = false;
      });
    }
  }

  void _filterUsers(String query) {
    setState(() {
      _filteredUsers = _users
          .where(
            (u) =>
                (u['fullName']?.toString().toLowerCase().contains(
                      query.toLowerCase(),
                    ) ??
                    false) ||
                (u['email']?.toString().toLowerCase().contains(
                      query.toLowerCase(),
                    ) ??
                    false),
          )
          .toList();
    });
  }

  Future<void> _toggleInspectorRole(Map<String, dynamic> user) async {
    final bool currentlyInspector = user['role'] == 'Inspector';
    final String newRole = currentlyInspector ? 'Employee' : 'Inspector';

    final success = await ApiService.updateRole(user['email'], newRole);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Role updated to $newRole successfully')),
      );
      _fetchUsers();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to update role')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Manage Inspectors',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: GlassTextField(
              controller: _searchController,
              hint: 'Search employee by name or email...',
              icon: Icons.search,
              onChanged: _filterUsers,
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                : _filteredUsers.isEmpty
                ? const Center(
                    child: Text(
                      'No users found',
                      style: TextStyle(color: Colors.white),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredUsers.length,
                    itemBuilder: (context, index) {
                      final user = _filteredUsers[index];
                      final isInspector = user['role'] == 'Inspector';
                      return GlassCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isInspector
                                ? Colors.orangeAccent
                                : Colors.grey,
                            child: const Icon(
                              Icons.person,
                              color: Colors.white,
                            ),
                          ),
                          title: Text(
                            user['fullName'] ?? 'No Name',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${user['email']}\nCurrent Role: ${user['role']}',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                          trailing: Switch(
                            value: isInspector,
                            activeColor: Colors.orangeAccent,
                            onChanged: (val) => _toggleInspectorRole(user),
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
