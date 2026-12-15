import 'package:material_ui/material_ui.dart';

import '../../domain/entities/tournament.dart';
import '../../domain/usecases/add_tournament.dart';

class CreateTournamentPage extends StatefulWidget {
  final AddTournament addTournament;

  const CreateTournamentPage({super.key, required this.addTournament});

  @override
  State<CreateTournamentPage> createState() => _CreateTournamentPageState();
}

class _CreateTournamentPageState extends State<CreateTournamentPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _liveUrlController = TextEditingController();
  final _scheduleController = TextEditingController();
  final _detailController = TextEditingController();

  String _selectedCategory = 'Esports';
  String _selectedFormat = 'Swiss';
  bool _isLive = false;
  bool _isSaving = false;

  final List<String> _categories = const ['Catur', 'Olahraga', 'Esports'];
  final List<String> _formats = const ['Swiss', 'Single Elimination'];

  @override
  void dispose() {
    _nameController.dispose();
    _liveUrlController.dispose();
    _scheduleController.dispose();
    _detailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() => _isSaving = true);

    final liveUrlText = _liveUrlController.text.trim();
    final newTournament = Tournament(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      category: _selectedCategory,
      format: _selectedFormat,
      isLive: _isLive,
      liveStreamUrl: liveUrlText.isEmpty ? null : liveUrlText,
      scheduleInfo: _scheduleController.text.trim().isEmpty
          ? 'Jadwal akan segera diumumkan.'
          : _scheduleController.text.trim(),
      detailInfo: _detailController.text.trim().isEmpty
          ? 'Turnamen dibuat melalui Tourney Maker.'
          : _detailController.text.trim(),
    );

    try {
      await widget.addTournament(newTournament);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan turnamen: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Turnamen Baru')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Turnamen',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama turnamen wajib diisi.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedCategory = val);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedFormat,
              decoration: const InputDecoration(
                labelText: 'Format Turnamen',
                border: OutlineInputBorder(),
              ),
              items: _formats
                  .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedFormat = val);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _scheduleController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Jadwal (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _detailController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Detail & Aturan (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _liveUrlController,
              decoration: const InputDecoration(
                labelText: 'Link Live Stream (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text('Tandai Sedang Live'),
              value: _isLive,
              onChanged: (val) => setState(() => _isLive = val),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _isSaving ? null : _submit,
              child: Text(_isSaving ? 'Menyimpan...' : 'Simpan Turnamen'),
            ),
          ],
        ),
      ),
    );
  }
}
