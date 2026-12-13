import 'package:material_ui/material_ui.dart';

import '../../../account/presentation/pages/auth_controller.dart';
import '../../domain/entities/tournament.dart';
import '../../domain/usecases/add_match.dart';
import '../../domain/usecases/add_tournament.dart';
import '../../domain/usecases/delete_match.dart';
import '../../domain/usecases/delete_tournament.dart';
import '../../domain/usecases/get_matches.dart';
import '../../domain/usecases/get_tournaments.dart';
import '../../domain/usecases/update_match.dart';
import '../../domain/usecases/update_tournament.dart';
import 'bracket_page.dart';

class HomePage extends StatefulWidget {
  final AuthController authController;
  final GetTournaments getTournaments;
  final AddTournament addTournament;
  final UpdateTournament updateTournament;
  final DeleteTournament deleteTournament;
  final GetMatches getMatches;
  final AddMatch addMatch;
  final UpdateMatch updateMatch;
  final DeleteMatch deleteMatch;

  const HomePage({
    super.key,
    required this.authController,
    required this.getTournaments,
    required this.addTournament,
    required this.updateTournament,
    required this.deleteTournament,
    required this.getMatches,
    required this.addMatch,
    required this.updateMatch,
    required this.deleteMatch,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Tournament> _tournaments = [];
  bool _isLoading = true;
  bool _isMutating = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _loadTournaments();
  }

  void _showErrorSnackBar(String message, Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$message: $error'),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  Future<bool> _canManageTournament() async {
    if (widget.authController.isLoggedIn) return true;

    final openAccountTab = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Akun Diperlukan'),
        content: const Text(
          'Tanpa akun, kamu hanya bisa melihat daftar turnamen dan bagan. '
          'Masuk atau buat akun terlebih dahulu untuk membuat, mengedit, atau menghapus turnamen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Tetap Melihat'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ke Halaman Account'),
          ),
        ],
      ),
    );

    if (openAccountTab == true && mounted) {
      final navState = context.findAncestorStateOfType<State<StatefulWidget>>();
      if (navState != null &&
          navState.widget.runtimeType.toString() == 'MainNavigationPage') {
        try {
          (navState as dynamic).selectTab(3);
        } catch (_) {}
      }
    }
    return false;
  }

  Future<void> _loadTournaments({bool showSpinner = true}) async {
    if (showSpinner) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    } else {
      _error = null;
    }

    try {
      final items = await widget.getTournaments();
      if (!mounted) return;
      setState(() {
        _tournaments = items;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _isLoading = false;
      });
    }
  }

  Future<void> _openTournamentForm({Tournament? existing}) async {
    if (_isMutating) return;

    final allowed = await _canManageTournament();
    if (!allowed || !mounted) return;

    final isEdit = existing != null;

    final nameController = TextEditingController(text: existing?.name ?? '');
    final categoryController = TextEditingController(
      text: existing?.category ?? 'Esports',
    );
    String selectedFormat = existing?.format ?? 'Single Elimination';
    if (selectedFormat != 'Single Elimination' && selectedFormat != 'Swiss') {
      selectedFormat = 'Single Elimination';
    }
    bool isLive = existing?.isLive ?? false;
    final liveUrlController = TextEditingController(
      text: existing?.liveStreamUrl ?? '',
    );
    final scheduleController = TextEditingController(
      text: existing?.scheduleInfo ?? 'Babak Penyisihan: Segera diumumkan',
    );
    final detailController = TextEditingController(
      text: existing?.detailInfo ?? 'Detail aturan dan lokasi turnamen.',
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEdit ? 'Edit Turnamen' : 'Buat Turnamen Baru'),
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
                      controller: categoryController,
                      decoration: const InputDecoration(
                        labelText: 'Kategori (Catur, Olahraga, Esports)',
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: selectedFormat,
                      decoration: const InputDecoration(labelText: 'Format'),
                      items: const [
                        DropdownMenuItem(
                          value: 'Single Elimination',
                          child: Text('Single Elimination'),
                        ),
                        DropdownMenuItem(value: 'Swiss', child: Text('Swiss')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => selectedFormat = val);
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Sedang Berlangsung (LIVE)'),
                      value: isLive,
                      onChanged: (val) => setDialogState(() => isLive = val),
                    ),
                    TextField(
                      controller: liveUrlController,
                      decoration: const InputDecoration(
                        labelText: 'Link Live Stream (Opsional)',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: scheduleController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Info Jadwal',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: detailController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Detail Turnamen',
                      ),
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
                  child: Text(isEdit ? 'Simpan' : 'Buat'),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved == true && mounted) {
      final name = nameController.text.trim();
      final category = categoryController.text.trim();
      final rawUrl = liveUrlController.text.trim();

      if (name.isEmpty || category.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nama dan kategori turnamen wajib diisi.'),
          ),
        );
      } else {
        final tournament = Tournament(
          id: existing?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
          name: name,
          category: category,
          format: selectedFormat,
          isLive: isLive,
          liveStreamUrl: rawUrl.isEmpty ? null : rawUrl,
          scheduleInfo: scheduleController.text.trim(),
          detailInfo: detailController.text.trim(),
        );

        setState(() => _isMutating = true);
        try {
          if (isEdit) {
            await widget.updateTournament(tournament);
          } else {
            await widget.addTournament(tournament);
          }
          await _loadTournaments(showSpinner: false);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  isEdit
                      ? 'Turnamen berhasil diperbarui.'
                      : 'Turnamen baru berhasil dibuat.',
                ),
              ),
            );
          }
        } catch (e) {
          _showErrorSnackBar(
            isEdit ? 'Gagal memperbarui turnamen' : 'Gagal membuat turnamen',
            e,
          );
        } finally {
          if (mounted) {
            setState(() => _isMutating = false);
          }
        }
      }
    }

    nameController.dispose();
    categoryController.dispose();
    liveUrlController.dispose();
    scheduleController.dispose();
    detailController.dispose();
  }

  Future<void> _deleteTournament(Tournament tournament) async {
    if (_isMutating) return;

    final allowed = await _canManageTournament();
    if (!allowed || !mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Turnamen?'),
        content: Text(
          'Hapus "${tournament.name}"? Semua pertandingan di dalamnya juga akan terhapus.',
        ),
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
      setState(() => _isMutating = true);
      try {
        await widget.deleteTournament(tournament.id);
        await _loadTournaments(showSpinner: false);
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Turnamen dihapus.')));
        }
      } catch (e) {
        _showErrorSnackBar('Gagal menghapus turnamen', e);
      } finally {
        if (mounted) {
          setState(() => _isMutating = false);
        }
      }
    }
  }

  Future<void> _openBracket(Tournament item) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BracketPage(
          tournament: item,
          getMatches: widget.getMatches,
          addMatch: widget.addMatch,
          updateMatch: widget.updateMatch,
          deleteMatch: widget.deleteMatch,
        ),
      ),
    );
    if (mounted) {
      await _loadTournaments(showSpinner: false);
    }
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 40, color: Colors.grey),
              const SizedBox(height: 12),
              Text(
                'Gagal memuat turnamen: $_error',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadTournaments,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_tournaments.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _loadTournaments(showSpinner: false),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 160),
            const Center(child: Text('Belum ada turnamen.')),
            const SizedBox(height: 12),
            Center(
              child: FilledButton.icon(
                onPressed: _isMutating ? null : () => _openTournamentForm(),
                icon: const Icon(Icons.add),
                label: const Text('Buat Turnamen Pertama'),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadTournaments(showSpinner: false),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
        itemCount: _tournaments.length,
        itemBuilder: (context, index) {
          final item = _tournaments[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(item.name),
              subtitle: Text('${item.category} • ${item.format}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item.isLive)
                    const Chip(
                      label: Text('LIVE'),
                      backgroundColor: Colors.redAccent,
                      labelStyle: TextStyle(color: Colors.white),
                    )
                  else
                    const Text('Upcoming'),
                  PopupMenuButton<String>(
                    enabled: !_isMutating,
                    onSelected: (action) {
                      if (action == 'edit') {
                        _openTournamentForm(existing: item);
                      } else if (action == 'delete') {
                        _deleteTournament(item);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Hapus')),
                    ],
                  ),
                ],
              ),
              onTap: () => _openBracket(item),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tourney Maker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : _loadTournaments,
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isMutating ? null : () => _openTournamentForm(),
        icon: const Icon(Icons.add),
        label: const Text('Turnamen'),
      ),
    );
  }
}
