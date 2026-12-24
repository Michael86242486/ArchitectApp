import 'package:flutter/material.dart';
import '../models/plan_model.dart';
import '../services/local_storage.dart';
import 'result_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _acresController = TextEditingController();
  final _sqMetersController = TextEditingController();
  final _roomsController = TextEditingController(text: '3');
  final _floorsController = TextEditingController(text: '2');

  String _buildingType = 'Duplex';
  bool _isAcresEditing = false;
  bool _isSqMetersEditing = false;

  static const List<String> _buildingTypes = [
    'Duplex',
    'Bungalow',
    'Flat',
    'Office',
  ];

  @override
  void dispose() {
    _acresController.dispose();
    _sqMetersController.dispose();
    _roomsController.dispose();
    _floorsController.dispose();
    super.dispose();
  }

  void _onAcresChanged(String value) {
    if (_isSqMetersEditing) return;
    setState(() => _isAcresEditing = true);
    final acres = double.tryParse(value) ?? 0;
    _sqMetersController.text = (acres * 4046.86).toStringAsFixed(2);
    setState(() => _isAcresEditing = false);
  }

  void _onSqMetersChanged(String value) {
    if (_isAcresEditing) return;
    setState(() => _isSqMetersEditing = true);
    final sqMeters = double.tryParse(value) ?? 0;
    _acresController.text = (sqMeters / 4046.86).toStringAsFixed(4);
    setState(() => _isSqMetersEditing = false);
  }

  void _generatePlan(BuildContext context) {
    final acres = double.tryParse(_acresController.text) ?? 0;
    final sqMeters = double.tryParse(_sqMetersController.text) ?? 0;
    final rooms = int.tryParse(_roomsController.text) ?? 1;
    final floors = int.tryParse(_floorsController.text) ?? 1;

    if (acres <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid land size in acres')),
      );
      return;
    }

    // Recommended building footprint = 35% of land area
    final buildingFootprint = sqMeters * 0.35;
    final remainingSpace = sqMeters - buildingFootprint;

    final plan = Plan(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      acres: acres,
      squareMeters: sqMeters,
      rooms: rooms,
      floors: floors,
      buildingType: _buildingType,
      buildingFootprint: buildingFootprint,
      remainingSpace: remainingSpace,
      createdAt: DateTime.now(),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(plan: plan),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Architect Planner'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            const Icon(Icons.design_services, size: 80, color: Color(0xFF3B82F6)),
            const SizedBox(height: 16),
            const Text(
              'Architect Planner',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0A1128),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Plan your building blueprint',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 40),
            _buildInputCard(
              label: 'Land Size (Acres)',
              hint: 'Enter acres',
              controller: _acresController,
              icon: Icons.terrain,
              onChanged: _onAcresChanged,
            ),
            const SizedBox(height: 16),
            _buildInputCard(
              label: 'Land Size (sq meters)',
              hint: 'Auto-converted',
              controller: _sqMetersController,
              icon: Icons.square_foot,
              onChanged: _onSqMetersChanged,
            ),
            const SizedBox(height: 16),
            _buildInputCard(
              label: 'Number of Rooms',
              hint: 'e.g. 3',
              controller: _roomsController,
              icon: Icons.meeting_room,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            _buildInputCard(
              label: 'Number of Floors',
              hint: 'e.g. 2',
              controller: _floorsController,
              icon: Icons.layers,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            _buildDropdownCard(),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _generatePlan(context),
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Generate Blueprint Plan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0A1128),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/history'),
              icon: const Icon(Icons.history),
              label: const Text('View Saved Plans'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF0A1128),
                side: const BorderSide(color: Color(0xFF0A1128)),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    ValueChanged<String>? onChanged,
    TextInputType keyboardType = TextInputType.number,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF0A1128).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: const Color(0xFF3B82F6), size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: controller,
                    keyboardType: keyboardType,
                    onChanged: onChanged,
                    style: const TextStyle(fontSize: 16, color: Color(0xFF0A1128)),
                    decoration: InputDecoration(
                      hintText: hint,
                      hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF3B82F6)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF0A1128).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.apartment, color: Color(0xFF3B82F6), size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Building Type',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _buildingType,
                    items: _buildingTypes
                        .map((type) => DropdownMenuItem(
                              value: type,
                              child: Text(type),
                            ))
                        .toList(),
                    onChanged: (value) => setState(() => _buildingType = value!),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF3B82F6)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
