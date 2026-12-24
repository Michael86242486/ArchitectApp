import 'package:flutter/material.dart';
import '../models/plan_model.dart';
import '../models/room_size.dart';
import '../widgets/blueprint_painter.dart';
import '../services/local_storage.dart';
import '../services/gemini_service.dart';

class ResultScreen extends StatefulWidget {
  final Plan plan;

  const ResultScreen({super.key, required this.plan});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _saved = false;
  bool _aiLoading = false;
  bool _aiGenerated = false;
  List<RoomSize> _rooms = [];

  @override
  void initState() {
    super.initState();
    _rooms = _estimateRooms();
    _checkSaved();
  }

  Future<void> _checkSaved() async {
    final plans = await LocalStorage.getPlans();
    setState(() {
      _saved = plans.any((p) => p.id == widget.plan.id);
    });
  }

  Future<void> _toggleSave() async {
    if (_saved) {
      await LocalStorage.deletePlan(widget.plan.id);
    } else {
      await LocalStorage.savePlan(widget.plan);
    }
    setState(() => _saved = !_saved);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_saved ? 'Plan saved!' : 'Plan removed!'),
        backgroundColor: const Color(0xFF0A1128),
      ),
    );
  }

  List<RoomSize> _estimateRooms() {
    final rooms = <RoomSize>[];
    final totalRooms = widget.plan.rooms;
    final footprint = widget.plan.buildingFootprint;

    // Living room
    rooms.add(RoomSize(name: 'Living Room', width: 4.5, height: 4.0));
    // Kitchen
    rooms.add(RoomSize(name: 'Kitchen', width: 3.5, height: 3.0));
    // Bedrooms
    final bedrooms = (totalRooms ~/ 2).clamp(1, totalRooms);
    for (int i = 0; i < bedrooms; i++) {
      rooms.add(RoomSize(name: 'Bedroom ${i + 1}', width: 3.5, height: 3.5));
    }
    // Bathrooms
    final bathrooms = (totalRooms ~/ 3).clamp(1, totalRooms);
    for (int i = 0; i < bathrooms; i++) {
      rooms.add(RoomSize(name: 'Bathroom ${i + 1}', width: 2.5, height: 2.0));
    }
    // Toilet
    rooms.add(RoomSize(name: 'Toilet', width: 1.5, height: 1.5));

    return rooms;
  }

  Future<void> _generateWithAI() async {
    final key = await GeminiService.getApiKey();
    if (key == null || key.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No Gemini API key set. Go to Settings first.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
      return;
    }

    setState(() => _aiLoading = true);
    try {
      final generated = await GeminiService.generateBlueprint(
        landArea: widget.plan.squareMeters,
        rooms: widget.plan.rooms,
        floors: widget.plan.floors,
        buildingType: widget.plan.buildingType,
      );
      setState(() {
        _rooms = generated;
        _aiGenerated = true;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('AI blueprint generated!'),
            backgroundColor: Color(0xFF0A1128),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('AI error: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _aiLoading = false);
    }
  }

  String _formatArea(double sqMeters) {
    if (sqMeters >= 10000) {
      return '${(sqMeters / 10000).toStringAsFixed(2)} hectares';
    }
    return '${sqMeters.toStringAsFixed(2)} m²';
  }

  @override
  Widget build(BuildContext context) {
    final totalArea = widget.plan.squareMeters;
    final footprint = widget.plan.buildingFootprint;
    final remaining = widget.plan.remainingSpace;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Blueprint Plan'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_saved ? Icons.favorite : Icons.favorite_border),
            color: _saved ? Colors.redAccent : null,
            onPressed: _toggleSave,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.terrain, color: Color(0xFF3B82F6)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Land Size',
                                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                              ),
                              Text(
                                '${widget.plan.acres.toStringAsFixed(2)} acres (${_formatArea(totalArea)})',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0A1128),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 32),
                    _statRow('Building Footprint', _formatArea(footprint), Icons.home),
                    const SizedBox(height: 12),
                    _statRow('Remaining (Parking/Garden)', _formatArea(remaining), Icons.grass),
                    const SizedBox(height: 12),
                    _statRow('Building Type', widget.plan.buildingType, Icons.apartment),
                    const SizedBox(height: 12),
                    _statRow('Rooms', '${widget.plan.rooms}', Icons.meeting_room),
                    const SizedBox(height: 12),
                    _statRow('Floors', '${widget.plan.floors}', Icons.layers),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              '2D Blueprint',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0A1128),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: SizedBox(
                height: 320,
                child: BlueprintCanvas(rooms: _rooms, isAiGenerated: _aiGenerated),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Estimated Room Sizes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0A1128),
              ),
            ),
            const SizedBox(height: 12),
            ..._rooms.map((room) => _roomCard(room)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _aiLoading ? null : _generateWithAI,
              icon: _aiLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.auto_awesome),
              label: Text(_aiLoading ? 'Generating...' : 'Generate with Gemini AI'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _toggleSave,
                    icon: Icon(_saved ? Icons.favorite : Icons.favorite_border),
                    label: Text(_saved ? 'Unsave Plan' : 'Save Plan'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF0A1128),
                      side: const BorderSide(color: Color(0xFF0A1128)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.edit),
                    label: const Text('New Plan'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3B82F6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _statRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF3B82F6)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 15, color: Color(0xFF64748B)),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0A1128),
          ),
        ),
      ],
    );
  }

  Widget _roomCard(RoomSize room) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFF3B82F6).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.meeting_room, color: Color(0xFF3B82F6)),
        ),
        title: Text(
          room.name,
          style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF0A1128)),
        ),
        subtitle: Text(
          '${room.width.toStringAsFixed(1)}m x ${room.height.toStringAsFixed(1)}m',
          style: const TextStyle(color: Color(0xFF64748B)),
        ),
        trailing: Text(
          '${room.area.toStringAsFixed(1)} m²',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF3B82F6)),
        ),
      ),
    );
  }
}
