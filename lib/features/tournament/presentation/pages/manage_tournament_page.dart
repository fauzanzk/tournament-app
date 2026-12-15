import 'package:material_ui/material_ui.dart';

import '../../domain/entities/bracket_match.dart';
import '../../domain/entities/participant.dart';
import '../../domain/entities/tournament.dart';
import '../../domain/usecases/add_match.dart';
import '../../domain/usecases/add_participants.dart';
import '../../domain/usecases/delete_match.dart';
import '../../domain/usecases/delete_participant.dart';
import '../../domain/usecases/generate_tournament_schedule.dart';
import '../../domain/usecases/get_matches.dart';
import '../../domain/usecases/get_participants.dart';
import '../../domain/usecases/update_match.dart';

class ManageTournamentPage extends StatefulWidget {
  final Tournament tournament;
  final GetMatches getMatches;
  final AddMatch addMatch;
  final UpdateMatch updateMatch;
  final DeleteMatch deleteMatch;
  final GetParticipants getParticipants;
  final AddParticipants addParticipants;
  final DeleteParticipant deleteParticipant;
  final GenerateTournamentSchedule? generateSchedule;

  const ManageTournamentPage({
    super.key,
    required this.tournament,
    required this.getMatches,
    required this.addMatch,
    required this.updateMatch,
    required this.deleteMatch,
    required this.getParticipants,
    required this.addParticipants,
    required this.deleteParticipant,
    this.generateSchedule,
  });

  @override
  State<ManageTournamentPage> createState() => _ManageTournamentPageState();
}

class _ManageTournamentPageState extends State<ManageTournamentPage> {
  late final bool _isSwiss;
  late final GenerateTournamentSchedule _generateScheduleUsecase;

  final TextEditingController _participantController = TextEditingController();
  List<Participant> _participants = [];

  DateTime _startTime = DateTime.now();
  int _matchDurationMinutes = 30;
  int _breakMinutes = 10;
  int _courts = 1;

  List<BracketMatch> _matches = [];
  bool _isLoading = true;
  bool _isMutating = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _isSwiss = widget.tournament.format.toLowerCase().contains('swiss');
    _generateScheduleUsecase =
        widget.generateSchedule ?? GenerateTournamentSchedule();
    _loadInitialData();
  }

  @override
  void dispose() {
    _participantController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : null,
      ),
    );
  }

  Future<void> _loadInitialData({bool showSpinner = true}) async {
    if (showSpinner) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    } else {
      _error = null;
    }

    try {
      final results = await Future.wait([
        widget.getMatches(widget.tournament.id),
        widget.getParticipants(widget.tournament.id),
      ]);
      if (!mounted) return;
      setState(() {
        _matches = results[0] as List<BracketMatch>;
        _participants = results[1] as List<Participant>;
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

  Future<void> _loadMatches({bool showSpinner = true}) async {
    if (showSpinner) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    } else {
      _error = null;
    }

    try {
      final items = await widget.getMatches(widget.tournament.id);
      if (!mounted) return;
      setState(() {
        _matches = items;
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

  Future<void> _addParticipants() async {
    if (_isMutating) return;

    final existingNames = _participants
        .map((p) => p.name.trim().toLowerCase())
        .toSet();

    final seenBatch = <String>{};
    final names = <String>[];

    for (final raw in _participantController.text.split(RegExp(r'[\n,]'))) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) continue;
      final key = trimmed.toLowerCase();
      if (!existingNames.contains(key) && seenBatch.add(key)) {
        names.add(trimmed);
      }
    }

    if (names.isEmpty) {
      _showMessage(
        'Masukkan minimal 1 nama peserta baru (pisah koma atau baris baru).',
        isError: true,
      );
      return;
    }

    setState(() => _isMutating = true);
    try {
      final updatedList = await widget.addParticipants(
        tournamentId: widget.tournament.id,
        names: names,
      );
      if (!mounted) return;
      setState(() {
        _participants = updatedList;
        _participantController.clear();
      });
      _showMessage('${names.length} peserta disimpan ke database.');
    } catch (e) {
      _showMessage('Gagal menyimpan peserta: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  Future<void> _removeParticipant(Participant participant) async {
    if (_isMutating) return;

    setState(() => _isMutating = true);
    try {
      await widget.deleteParticipant(
        tournamentId: widget.tournament.id,
        participantId: participant.id,
      );
      if (!mounted) return;
      setState(() {
        _participants.removeWhere((item) => item.id == participant.id);
      });
      _showMessage('Peserta "${participant.name}" dihapus.');
    } catch (e) {
      _showMessage('Gagal menghapus peserta: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  Future<void> _pickStartTime() async {
    if (_isMutating) return;
    final date = await showDatePicker(
      context: context,
      initialDate: _startTime,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startTime),
    );
    if (time == null || !mounted) return;

    setState(() {
      _startTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  String _formatSlot(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.day}/${dt.month} $hh:$mm';
  }

  Future<void> _generateMatchesAndSchedule() async {
    if (_isMutating) return;
    if (_participants.length < 2) {
      _showMessage(
        'Tambahkan minimal 2 peserta untuk mengacak pertandingan dan jadwal.',
        isError: true,
      );
      return;
    }

    final participantNames = _participants.map((p) => p.name).toList();

    final drafts = _generateScheduleUsecase(
      participants: participantNames,
      format: widget.tournament.format,
      startTime: _startTime,
      matchDurationMinutes: _matchDurationMinutes,
      breakMinutes: _breakMinutes,
      courts: _courts,
    );

    if (drafts.isEmpty) return;

    final baseId =
        '${widget.tournament.id}_${DateTime.now().millisecondsSinceEpoch}';

    setState(() => _isMutating = true);
    try {
      for (final draft in drafts) {
        final roundText = _isSwiss
            ? 'Round ${draft.roundNumber} #${draft.matchOrder} • Court ${draft.court} (${_formatSlot(draft.scheduledAt)})'
            : 'Babak 1 #${draft.matchOrder} • Court ${draft.court} (${_formatSlot(draft.scheduledAt)})';

        final match = BracketMatch(
          id: '${baseId}_m${draft.matchOrder}',
          tournamentId: widget.tournament.id,
          roundLabel: roundText,
          playerA: draft.playerA,
          playerB: draft.playerB,
          scoreA: 0,
          scoreB: 0,
          isFinished: draft.playerB == 'BYE',
        );

        await widget.addMatch(match);
      }

      await _loadMatches(showSpinner: false);
      _showMessage(
        '${drafts.length} pertandingan & jadwal otomatis berhasil dibuat.',
      );
    } catch (e) {
      _showMessage('Gagal membuat jadwal otomatis: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  Future<void> _editMatch(BracketMatch match) async {
    if (_isMutating) return;
    final scoreAController = TextEditingController(
      text: match.scoreA.toString(),
    );
    final scoreBController = TextEditingController(
      text: match.scoreB.toString(),
    );
    bool finished = match.isFinished;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('${match.playerA} vs ${match.playerB}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: scoreAController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'Skor ${match.playerA}'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: scoreBController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'Skor ${match.playerB}'),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Pertandingan Selesai'),
                value: finished,
                onChanged: (val) => setDialogState(() => finished = val),
              ),
            ],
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
        ),
      ),
    );

    if (saved == true && mounted) {
      final a = int.tryParse(scoreAController.text.trim()) ?? match.scoreA;
      final b = int.tryParse(scoreBController.text.trim()) ?? match.scoreB;

      setState(() => _isMutating = true);
      try {
        await widget.updateMatch(
          match.copyWith(
            scoreA: a < 0 ? 0 : a,
            scoreB: b < 0 ? 0 : b,
            isFinished: finished,
          ),
        );
        await _loadMatches(showSpinner: false);
        _showMessage('Skor pertandingan diperbarui.');
      } catch (e) {
        _showMessage('Gagal memperbarui skor: $e', isError: true);
      } finally {
        if (mounted) setState(() => _isMutating = false);
      }
    }

    scoreAController.dispose();
    scoreBController.dispose();
  }

  Future<void> _deleteMatch(BracketMatch match) async {
    if (_isMutating) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Pertandingan?'),
        content: Text('Hapus "${match.playerA} vs ${match.playerB}"?'),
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

    if (ok == true && mounted) {
      setState(() => _isMutating = true);
      try {
        await widget.deleteMatch(match.id);
        await _loadMatches(showSpinner: false);
        _showMessage('Pertandingan dihapus.');
      } catch (e) {
        _showMessage('Gagal menghapus pertandingan: $e', isError: true);
      } finally {
        if (mounted) setState(() => _isMutating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Kelola: ${widget.tournament.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : () => _loadInitialData(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _loadInitialData(showSpinner: false),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Peserta (${_participants.length}) • Format: ${widget.tournament.format}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _participantController,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText:
                                  'Tambah peserta (pisah koma atau baris)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: _isMutating ? null : _addParticipants,
                          child: const Text('Tambah'),
                        ),
                      ],
                    ),
                    if (_participants.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: _participants
                            .map(
                              (p) => Chip(
                                label: Text(p.name),
                                onDeleted: _isMutating
                                    ? null
                                    : () => _removeParticipant(p),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _isMutating ? null : _pickStartTime,
                          icon: const Icon(Icons.schedule, size: 18),
                          label: Text('Mulai: ${_formatSlot(_startTime)}'),
                        ),
                        SizedBox(
                          width: 110,
                          child: DropdownButtonFormField<int>(
                            initialValue: _matchDurationMinutes,
                            decoration: const InputDecoration(
                              labelText: 'Durasi',
                              isDense: true,
                            ),
                            items: const [15, 20, 30, 45, 60]
                                .map(
                                  (m) => DropdownMenuItem(
                                    value: m,
                                    child: Text('$m mnt'),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _matchDurationMinutes = v);
                              }
                            },
                          ),
                        ),
                        SizedBox(
                          width: 105,
                          child: DropdownButtonFormField<int>(
                            initialValue: _breakMinutes,
                            decoration: const InputDecoration(
                              labelText: 'Jeda',
                              isDense: true,
                            ),
                            items: const [0, 5, 10, 15, 30]
                                .map(
                                  (m) => DropdownMenuItem(
                                    value: m,
                                    child: Text('$m mnt'),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _breakMinutes = v);
                              }
                            },
                          ),
                        ),
                        SizedBox(
                          width: 105,
                          child: DropdownButtonFormField<int>(
                            initialValue: _courts,
                            decoration: const InputDecoration(
                              labelText: 'Court',
                              isDense: true,
                            ),
                            items: const [1, 2, 3, 4, 6]
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c,
                                    child: Text('$c court'),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _courts = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _isMutating
                          ? null
                          : _generateMatchesAndSchedule,
                      icon: const Icon(Icons.shuffle),
                      label: const Text('Acak Lawan & Generate Jadwal'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Daftar Pertandingan (${_matches.length})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null && _matches.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Gagal memuat data: $_error'),
              )
            else if (_matches.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Belum ada pertandingan. Tambah peserta lalu klik "Acak Lawan & Generate Jadwal".',
                ),
              )
            else
              ..._matches.map(
                (match) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text('${match.playerA} vs ${match.playerB}'),
                    subtitle: Text(
                      '${match.roundLabel} • Skor: ${match.scoreA} - ${match.scoreB}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(match.isFinished ? 'Selesai' : 'Live'),
                        const SizedBox(width: 4),
                        const Icon(Icons.edit, size: 18),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20),
                          onPressed: _isMutating
                              ? null
                              : () => _deleteMatch(match),
                        ),
                      ],
                    ),
                    onTap: _isMutating ? null : () => _editMatch(match),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
