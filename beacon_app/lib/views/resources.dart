import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/bottom_nav_bar.dart';

enum ResourceCategory { medical, shelter, food }

class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  ResourceCategory? selected = ResourceCategory.medical; // default open

  // Demo data (replace with your real models)
  final _medical = const [
    ['First Aid Kit', 'Available', '2 km'],
    ['Insulin (10U)', 'Low', '4 km'],
    ['Bandages', 'Available', '1.3 km'],
  ];
  final _shelter = const [
    ['Gym Hall A', '20 beds', 'Open'],
    ['Community Center', '12 beds', 'Full'],
    ['School Yard', '35 tents', 'Open'],
  ];
  final _food = const [
    ['Bottled Water', '40 packs', '1.5 km'],
    ['Canned Food', '24 boxes', '3.0 km'],
    ['Baby Formula', '8 cans', 'Low'],
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FB),
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: const Color(0xFFF0FAF6),
        title: const Text(
          'Resource Sharing Coordination',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),

      body: SafeArea(
        child: Center(
          // Constrain width on web so it looks like the mobile mock
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Category buttons
                  Row(
                    children: [
                      Expanded(
                        child: _CategoryButton(
                          icon: Icons.monitor_heart,
                          label: 'Medical',
                          selected: selected == ResourceCategory.medical,
                          onTap: () =>
                              setState(() => selected = ResourceCategory.medical),
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: _CategoryButton(
                          icon: Icons.house_rounded,
                          label: 'Shelter',
                          selected: selected == ResourceCategory.shelter,
                          onTap: () =>
                              setState(() => selected = ResourceCategory.shelter),
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: _CategoryButton(
                          icon: Icons.restaurant,
                          label: 'Food',
                          selected: selected == ResourceCategory.food,
                          onTap: () =>
                              setState(() => selected = ResourceCategory.food),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // First Aid quick action card
                  _FirstAidCard(
                    onRequest: () {
                      // TODO: open request flow
                    },
                    onOffer: () {
                      // TODO: open offer flow
                    },
                  ),
                  const SizedBox(height: 18),

                  // Table for selected category
                  if (selected != null) _buildTable(theme),
                  const SizedBox(height: 18),

                  // Voice hint
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.info_outline, size: 16, color: Colors.black38),
                        SizedBox(width: 6),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 1),
    );
  }

  // Build table for selected category
  Widget _buildTable(ThemeData theme) {
    late final List<List<String>> rows;
    late final List<String> headers;

    switch (selected) {
      case ResourceCategory.medical:
        rows = _medical;
        headers = const ['Item', 'Status', 'Distance'];
        break;
      case ResourceCategory.shelter:
        rows = _shelter;
        headers = const ['Location', 'Capacity', 'State'];
        break;
      case ResourceCategory.food:
        rows = _food;
        headers = const ['Item', 'Qty', 'Distance'];
        break;
      default:
        rows = const [];
        headers = const [];
    }

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: DataTable(
          headingTextStyle: const TextStyle(fontWeight: FontWeight.w700),
          columns: [for (final h in headers) DataColumn(label: Text(h))],
          rows: [
            for (final r in rows) DataRow(cells: [for (final c in r) DataCell(Text(c))]),
          ],
          columnSpacing: 24,
          dividerThickness: .6,
        ),
      ),
    );
  }
}

/* --------------------------- UI pieces --------------------------- */

class _CategoryButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected ? const Color(0xFFEBF7F1) : Colors.white;
    final border = selected ? const Color(0xFF3CCB7F) : const Color(0x11000000);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        height: 70,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border, width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 10,
              offset: Offset(0, 3),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.black87),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _FirstAidCard extends StatelessWidget {
  final VoidCallback onRequest;
  final VoidCallback onOffer;

  const _FirstAidCard({
    required this.onRequest,
    required this.onOffer,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF1F4FF),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(10),
              child: const Icon(Icons.medical_services_rounded, size: 28),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'First aid kit',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            // Request
            SizedBox(
              height: 36,
              child: ElevatedButton(
                onPressed: onRequest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF34C759),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                child: const Text('Request'),
              ),
            ),
            const SizedBox(width: 10),
            // Offer
            SizedBox(
              height: 36,
              child: ElevatedButton(
                onPressed: onOffer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF884A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                child: const Text('Offer'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? const Color(0xFFFF6E40) : Colors.black54;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 12, color: color)),
          ],
        ),
      ),
    );
  }
}
