import 'package:material_ui/material_ui.dart';

import '../../domain/entities/tournament.dart';
import '../../domain/usecases/delete_tournament.dart';
import '../../domain/usecases/get_tournaments.dart';
import '../../domain/usecases/update_tournament.dart';

class MyTournamentsPage extends StatefulWidget {
  final GetTournaments getTournaments;
  final UpdateTournament updateTournament;
  final DeleteTournament deleteTournament;

  const MyTournamentsPage({
    super.key,
    required this.getTournaments,
    required this.updateTournament,
    required this.deleteTournament,
  });

  @override
  State<MyTournamentsPage> createState() => _MyTournamentsPageState();
}

class _MyTournamentsPageState extends State<MyTournamentsPage> {
  Future<void> _openEditDialog(Tournament item) async {
    final nameController = TextEditingController(text: item.name);
    final scheduleController = TextEditingController(text: item.scheduleInfo);
    final detailController = TextEditingController(text: item.detailInfo);
    final liveUrlController = TextEditingController(
      text: item.liveStreamUrl ?? '',
    );
    bool isLive = item.isLive;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Kelola Turnamen'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Turnamen',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: scheduleController,
                      maxLines: 2,
                      decoration: const InputDecoration(labelText: 'Jadwal'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: detailController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Detail & Aturan',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: liveUrlController,
                      decoration: const InputDecoration(
                        labelText: 'Link Live Stream (opsional)',
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Sedang Live'),
                      value: isLive,
                      onChanged: (val) => setDialogState(() => isLive = val),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved == true && mounted) {
      final updatedName = nameController.text.trim();
      final liveText = liveUrlController.text.trim();

      final updated = Tournament(
        id: item.id,
        name: updatedName.isEmpty ? item.name : updatedName,
        category: item.category,
        format: item.format,
        isLive: isLive,
        liveStreamUrl: liveText.isEmpty ? null : liveText,
        scheduleInfo: scheduleController.text.trim().isEmpty
            ? item.scheduleInfo
            : scheduleController.text.trim(),
        detailInfo: detailController.text.trim().isEmpty
            ? item.detailInfo
            : detailController.text.trim(),
      );

      await widget.updateTournament(updated);
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perubahan turnamen disimpan.')),
        );
      }
    }

    nameController.dispose();
    scheduleController.dispose();
    detailController.dispose();
    liveUrlController.dispose();
  }

  Future<void> _confirmDelete(Tournament item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Turnamen?'),
        content: Text('Yakin ingin menghapus "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await widget.deleteTournament(item.id);
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('"${item.name}" dihapus.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Turnamen Saya')),
      body: FutureBuilder<List<Tournament>>(
        future: widget.getTournaments(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const Center(
              child: Text('Belum ada turnamen untuk dikelola.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(item.name),
                  subtitle: Text(
                    '${item.category} • ${item.format} • ${item.isLive ? 'LIVE' : 'Offline'}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        tooltip: 'Edit',
                        onPressed: () => _openEditDialog(item),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Hapus',
                        onPressed: () => _confirmDelete(item),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
