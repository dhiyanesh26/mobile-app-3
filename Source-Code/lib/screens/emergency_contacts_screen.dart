import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class EmergencyContact {
  const EmergencyContact({
    required this.name,
    required this.role,
    required this.number,
    required this.availability,
    required this.icon,
    required this.accentColor,
    this.isPrimary = false,
  });

  final String name;
  final String role;
  final String number;
  final String availability;
  final IconData icon;
  final Color accentColor;
  final bool isPrimary;
}

class EmergencyContactsScreen extends StatefulWidget {
  const EmergencyContactsScreen({super.key});

  @override
  State<EmergencyContactsScreen> createState() =>
      _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState extends State<EmergencyContactsScreen> {
  String _searchQuery = '';
  final _searchController = TextEditingController();

  final List<EmergencyContact> _customContacts = [];

  static const List<EmergencyContact> _publicContacts = [
    EmergencyContact(
      name: 'Universal Emergency',
      role: 'Fire, Police & Ambulance',
      number: '112',
      availability: '24/7 • Toll-free',
      icon: Icons.emergency_rounded,
      accentColor: AppTheme.criticalRed,
      isPrimary: true,
    ),
    EmergencyContact(
      name: 'Fire & Rescue',
      role: 'Fire Brigade Dispatch',
      number: '101 / 911',
      availability: '24/7 • Immediate response',
      icon: Icons.local_fire_department_rounded,
      accentColor: Color(0xFFDC2626),
    ),
    EmergencyContact(
      name: 'Medical / Ambulance',
      role: 'Emergency Medical Services',
      number: '108 / 911',
      availability: '24/7 • Paramedic dispatch',
      icon: Icons.medical_services_rounded,
      accentColor: AppTheme.secondaryAccent,
    ),
  ];

  static const List<EmergencyContact> _workplaceContacts = [
    EmergencyContact(
      name: 'Site Safety Officer',
      role: 'Workplace EHS & Hazard Control',
      number: '+1 (555) 014-2200',
      availability: 'Ext. 2200 • On-site',
      icon: Icons.health_and_safety_rounded,
      accentColor: Color(0xFF0F766E),
    ),
    EmergencyContact(
      name: 'First Aid Coordinator',
      role: 'Trained Medical Responder',
      number: '+1 (555) 014-2215',
      availability: 'Ext. 2215 • Ground Floor',
      icon: Icons.healing_rounded,
      accentColor: AppTheme.safeGreen,
    ),
    EmergencyContact(
      name: 'Security & Reception Desk',
      role: 'Gate Access & Evacuation Lead',
      number: '+1 (555) 014-2001',
      availability: 'Ext. 2001 • 24/7 Desk',
      icon: Icons.security_rounded,
      accentColor: Color(0xFF4F46E5),
    ),
    EmergencyContact(
      name: 'Facilities & Electrical',
      role: 'Power Shutoff & Maintenance',
      number: '+1 (555) 014-2305',
      availability: 'Ext. 2305 • On-call',
      icon: Icons.bolt_rounded,
      accentColor: AppTheme.warningAmber,
    ),
    EmergencyContact(
      name: 'Incident & HR Desk',
      role: 'Workplace Incident Reporting',
      number: '+1 (555) 014-2400',
      availability: 'Ext. 2400 • Mon–Fri',
      icon: Icons.support_agent_rounded,
      accentColor: Color(0xFF7C3AED),
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<EmergencyContact> _filter(List<EmergencyContact> list) {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return list;
    return list
        .where((c) =>
            c.name.toLowerCase().contains(q) ||
            c.role.toLowerCase().contains(q) ||
            c.number.toLowerCase().contains(q))
        .toList();
  }

  Future<void> _copyNumber(EmergencyContact contact) async {
    await Clipboard.setData(ClipboardData(text: contact.number));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Copied ${contact.name}: ${contact.number}'),
        ),
      );
  }

  Future<void> _showAddContactDialog() async {
    final nameController = TextEditingController();
    final roleController = TextEditingController();
    final numberController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final added = await showDialog<EmergencyContact>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Workplace Contact'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Contact Name',
                  hintText: 'e.g. Floor 2 Fire Warden',
                ),
                validator: (v) =>
                    (v?.trim().isEmpty ?? true) ? 'Enter a name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: roleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Role / Department',
                  hintText: 'e.g. Warehouse Safety',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: numberController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone / Extension',
                  hintText: 'e.g. +1 555 019 3300',
                ),
                validator: (v) =>
                    (v?.trim().isEmpty ?? true) ? 'Enter a number' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(context).pop(
                  EmergencyContact(
                    name: nameController.text.trim(),
                    role: roleController.text.trim().isEmpty
                        ? 'Custom Site Contact'
                        : roleController.text.trim(),
                    number: numberController.text.trim(),
                    availability: 'Saved on device',
                    icon: Icons.contact_phone_rounded,
                    accentColor: const Color(0xFF0F766E),
                  ),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    nameController.dispose();
    roleController.dispose();
    numberController.dispose();

    if (added != null && mounted) {
      setState(() => _customContacts.insert(0, added));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final publicList = _filter(_publicContacts);
    final workplaceList = _filter([..._customContacts, ..._workplaceContacts]);

    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Contacts')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddContactDialog,
        icon: const Icon(Icons.add_call),
        label: const Text('Add contact'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search contacts, roles, or numbers...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          Expanded(
            child: (publicList.isEmpty && workplaceList.isEmpty)
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.person_search_rounded,
                            size: 48,
                            color: colors.onSurfaceVariant.withValues(alpha: 0.6),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No matching contacts',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                    children: [
                      if (publicList.isNotEmpty) ...[
                        Text(
                          'Public Emergency Services',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        for (final contact in publicList) ...[
                          _ContactCard(
                            contact: contact,
                            onCopy: () => _copyNumber(contact),
                          ),
                          const SizedBox(height: 10),
                        ],
                        const SizedBox(height: 12),
                      ],
                      if (workplaceList.isNotEmpty) ...[
                        Text(
                          'Workplace Safety Contacts',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        for (final contact in workplaceList) ...[
                          _ContactCard(
                            contact: contact,
                            onCopy: () => _copyNumber(contact),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.contact,
    required this.onCopy,
  });

  final EmergencyContact contact;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onCopy,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: contact.accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  contact.icon,
                  color: contact.accentColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contact.name,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      contact.role,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: contact.accentColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            contact.number,
                            style: TextStyle(
                              color: contact.accentColor,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          contact.availability,
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Copy number',
                onPressed: onCopy,
                icon: Icon(
                  Icons.copy_rounded,
                  size: 20,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
