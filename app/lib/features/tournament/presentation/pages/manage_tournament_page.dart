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

  int _extractRoundNumber(String roundLabel) {
    final regex = RegExp(r'(?:round|babak)\s*(\d+)', caseSensitive: false);
    final match = regex.firstMatch(roundLabel);
    return int.tryParse(match?.group(1) ?? '') ?? 1;
  }

  int get _nextRoundNumber {
    int maxRound = 0;
    for (final m in _matches) {
      final n = _extractRoundNumber(m.roundLabel);
      if (n > maxRound) maxRound = n;
    }
    return maxRound + 1;
  }

  DateTime? get _latestScheduledTime {
    if (_matches.isEmpty) return null;
    final timeRegex = RegExp(r'\((\d{1,2})/(\d{1,2})\s+(\d{2}):(\d{2})\)');
    DateTime? latest;

    for (final m in _matches) {
      final match = timeRegex.firstMatch(m.roundLabel);
      if (match != null) {
        final day = int.tryParse(match.group(1) ?? '');
        final month = int.tryParse(match.group(2) ?? '');
        final hour = int.tryParse(match.group(3) ?? '');
        final minute = int.tryParse(match.group(4) ?? '');
        if (day != null && month != null && hour != null && minute != null) {
          var year = _startTime.year;
          if (month < _startTime.month) {
            year += 1;
          }
          final candidate = DateTime(year, month, day, hour, minute);
          if (latest == null || candidate.isAfter(latest)) {
            latest = candidate;
          }
        }
      }
    }

    if (latest == null) return null;
    return latest.add(Duration(minutes: _matchDurationMinutes + _breakMinutes));
  }

  List<String> _computeTopThree() {
    final finishedMatches = _matches.where((m) => m.isFinished).toList();
    if (finishedMatches.isEmpty) return [];

    if (_isSwiss) {
      final points = <String, int>{};
      final diff = <String, int>{};
      final scored = <String, int>{};

      void ensurePlayer(String name) {
        final key = name.trim();
        if (key.isEmpty || key.toUpperCase() == 'BYE') return;
        points.putIfAbsent(key, () => 0);
        diff.putIfAbsent(key, () => 0);
        scored.putIfAbsent(key, () => 0);
      }

      for (final p in _participants) {
        ensurePlayer(p.name);
      }

      for (final m in finishedMatches) {
        final a = m.playerA.trim();
        final b = m.playerB.trim();
        final isBye = b.toUpperCase() == 'BYE';
        ensurePlayer(a);
        if (!isBye) ensurePlayer(b);

        if (isBye) {
          if (points.containsKey(a)) points[a] = points[a]! + 1;
          continue;
        }

        if (scored.containsKey(a)) scored[a] = scored[a]! + m.scoreA;
        if (scored.containsKey(b)) scored[b] = scored[b]! + m.scoreB;
        if (diff.containsKey(a)) diff[a] = diff[a]! + (m.scoreA - m.scoreB);
        if (diff.containsKey(b)) diff[b] = diff[b]! + (m.scoreB - m.scoreA);

        if (m.scoreA > m.scoreB) {
          if (points.containsKey(a)) points[a] = points[a]! + 3;
        } else if (m.scoreB > m.scoreA) {
          if (points.containsKey(b)) points[b] = points[b]! + 3;
        } else {
          if (points.containsKey(a)) points[a] = points[a]! + 1;
          if (points.containsKey(b)) points[b] = points[b]! + 1;
        }
      }

      final ranked = points.keys.toList()
        ..sort((x, y) {
          final byPts = (points[y] ?? 0).compareTo(points[x] ?? 0);
          if (byPts != 0) return byPts;
          final byDiff = (diff[y] ?? 0).compareTo(diff[x] ?? 0);
          if (byDiff != 0) return byDiff;
          return (scored[y] ?? 0).compareTo(scored[x] ?? 0);
        });

      return ranked.take(3).toList();
    }

    int maxFinishedRound = 0;
    for (final m in finishedMatches) {
      final r = _extractRoundNumber(m.roundLabel);
      if (r > maxFinishedRound) maxFinishedRound = r;
    }
    if (maxFinishedRound == 0) return [];

    final finalRoundMatches = finishedMatches
        .where((m) => _extractRoundNumber(m.roundLabel) == maxFinishedRound)
        .toList();

    final podium = <String>[];
    if (finalRoundMatches.isNotEmpty) {
      final topMatch = finalRoundMatches.last;
      final a = topMatch.playerA.trim();
      final b = topMatch.playerB.trim();
      final isBye = b.toUpperCase() == 'BYE';

      if (isBye) {
        if (a.isNotEmpty) podium.add(a);
      } else if (topMatch.scoreA >= topMatch.scoreB) {
        if (a.isNotEmpty) podium.add(a);
        if (b.isNotEmpty && b.toUpperCase() != 'BYE') podium.add(b);
      } else {
        if (b.isNotEmpty && b.toUpperCase() != 'BYE') podium.add(b);
        if (a.isNotEmpty) podium.add(a);
      }
    }

    if (podium.length < 3 && maxFinishedRound > 1) {
      final prevMatches = finishedMatches
          .where(
            (m) => _extractRoundNumber(m.roundLabel) == maxFinishedRound - 1,
          )
          .toList();
      for (final pm in prevMatches) {
        final a = pm.playerA.trim();
        final b = pm.playerB.trim();
        if (b.toUpperCase() == 'BYE') continue;
        final loser = pm.scoreA >= pm.scoreB ? b : a;
        if (loser.isNotEmpty && !podium.contains(loser)) {
          podium.add(loser);
          if (podium.length == 3) break;
        }
      }
    }

    return podium;
  }

  Widget _buildPodiumCard(BuildContext context) {
    final topThree = _computeTopThree();
    if (topThree.isEmpty) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;
    const medals = ['🥇 Juara 1', '🥈 Juara 2', '🥉 Juara 3'];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.emoji_events, size: 18, color: colorScheme.primary),
                const SizedBox(width: 6),
                Text(
                  'Peringkat Teratas (1 - 3)',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 16),
            ...List.generate(topThree.length, (index) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      medals[index],
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    Text(
                      topThree[index],
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: index == 0
                            ? colorScheme.primary
                            : colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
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

  Future<bool?> _askReplaceOrAppendExistingMatches(int upcomingRound) async {
    final finishedCount = _matches.where((m) => m.isFinished).length;
    final firstChoice = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pertandingan Sudah Ada'),
        content: Text(
          'Saat ini sudah ada ${_matches.length} pertandingan ($finishedCount selesai). '
          'Tambahkan jadwal Ronde $upcomingRound, atau ganti semua jadwal dan mulai ulang dari Ronde 1?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('Batal'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Ganti Jadwal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Tambah Ronde $upcomingRound'),
          ),
        ],
      ),
    );

    if (firstChoice != false || !mounted) return firstChoice;

    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Ganti Jadwal'),
        content: Text(
          'Semua ${_matches.length} pertandingan sebelumnya akan dihapus dan jadwal akan diulang dari Ronde 1. Lanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Ya, Hapus & Mulai Ronde 1'),
          ),
        ],
      ),
    );
  }

  Future<void> _generateMatchesAndSchedule({int? targetRound}) async {
    if (_isMutating) return;

    var roundNum = targetRound ?? 1;
    final history = _matches
        .map(
          (m) => MatchHistoryRecord(
            roundNumber: _extractRoundNumber(m.roundLabel),
            playerA: m.playerA,
            playerB: m.playerB,
            scoreA: m.scoreA,
            scoreB: m.scoreB,
            isFinished: m.isFinished,
          ),
        )
        .toList();

    if (!_isSwiss && roundNum > 1) {
      final unfinished = _matches.where((m) => !m.isFinished).length;
      if (unfinished > 0) {
        _showMessage(
          'Selesaikan dulu $unfinished pertandingan pada babak sebelumnya sebelum membuat babak lanjutan.',
          isError: true,
        );
        return;
      }
    }

    bool appendExisting = true;
    if (_matches.isNotEmpty) {
      final decision = await _askReplaceOrAppendExistingMatches(roundNum);
      if (decision == null || !mounted) return;
      appendExisting = decision;
      if (!appendExisting) {
        roundNum = 1;
      }
    }

    final participantNames = _participants.map((p) => p.name).toList();
    final isKnockoutNextRound = !_isSwiss && roundNum > 1;
    if (!isKnockoutNextRound && participantNames.length < 2) {
      _showMessage(
        'Tambahkan minimal 2 peserta untuk mengacak pertandingan dan jadwal.',
        isError: true,
      );
      return;
    }

    final effectiveStartTime = (appendExisting && roundNum > 1)
        ? (_latestScheduledTime ?? _startTime)
        : _startTime;

    if (appendExisting && roundNum > 1 && _latestScheduledTime != null) {
      setState(() => _startTime = effectiveStartTime);
    }

    final drafts = _generateScheduleUsecase(
      participants: participantNames,
      format: widget.tournament.format,
      startTime: effectiveStartTime,
      roundNumber: roundNum,
      matchDurationMinutes: _matchDurationMinutes,
      breakMinutes: _breakMinutes,
      courts: _courts,
      previousMatches: appendExisting ? history : const [],
    );

    if (drafts.isEmpty) {
      _showMessage(
        'Tidak cukup peserta atau pemenang ronde sebelumnya untuk membuat jadwal baru.',
        isError: true,
      );
      return;
    }

    final baseId =
        '${widget.tournament.id}_${DateTime.now().millisecondsSinceEpoch}';

    setState(() => _isMutating = true);
    try {
      if (!appendExisting) {
        for (final existing in List<BracketMatch>.from(_matches)) {
          await widget.deleteMatch(existing.id);
        }
      }

      for (final draft in drafts) {
        final isBye = draft.playerB.trim().toUpperCase() == 'BYE';
        // <-- TARUH DI SINI: deteksi apakah ini laga Perebutan Juara 3 -->
        final isThirdPlaceMatch =
            !_isSwiss && !isBye && roundNum > 2 && draft.matchOrder > 1;
        final basePrefix = _isSwiss
            ? 'Round ${draft.roundNumber} #${draft.matchOrder}'
            : 'Babak ${draft.roundNumber} #${draft.matchOrder}';
        final titleSuffix = isThirdPlaceMatch ? ' (Perebutan Juara 3)' : '';
        final roundText = isBye
            ? '$basePrefix • BYE (Lolos Otomatis)'
            : '$basePrefix$titleSuffix • Court ${draft.court} (${_formatSlot(draft.scheduledAt)})';

        final match = BracketMatch(
          id: '${baseId}_r${draft.roundNumber}_m${draft.matchOrder}',
          tournamentId: widget.tournament.id,
          roundLabel: roundText,
          playerA: draft.playerA,
          playerB: draft.playerB,
          scoreA: 0,
          scoreB: 0,
          isFinished: isBye,
        );

        await widget.addMatch(match);
      }

      await _loadMatches(showSpinner: false);
      _showMessage(
        '${drafts.length} pertandingan (Ronde $roundNum) berhasil dibuat.',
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
    final nextRound = _nextRoundNumber;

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
                          : () => _generateMatchesAndSchedule(targetRound: 1),
                      icon: const Icon(Icons.shuffle),
                      label: const Text('Acak Lawan & Generate Jadwal'),
                    ),
                    if (_matches.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _isMutating
                            ? null
                            : () => _generateMatchesAndSchedule(
                                targetRound: nextRound,
                              ),
                        icon: const Icon(Icons.skip_next),
                        label: Text(
                          _isSwiss
                              ? 'Buat Round $nextRound (Swiss)'
                              : 'Buat Babak $nextRound (Pemenang)',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            _buildPodiumCard(context),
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
