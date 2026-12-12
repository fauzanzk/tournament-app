import 'package:material_ui/material_ui.dart';

import '../../domain/entities/bracket_match.dart';
import '../../domain/entities/tournament.dart';
import '../../domain/usecases/add_match.dart';
import '../../domain/usecases/delete_match.dart';
import '../../domain/usecases/get_matches.dart';
import '../../domain/usecases/update_match.dart';
import '../../domain/usecases/calculate_standings.dart';

class BracketPage extends StatefulWidget {
  final Tournament tournament;
  final GetMatches getMatches;
  final AddMatch addMatch;
  final UpdateMatch updateMatch;
  final DeleteMatch deleteMatch;

  const BracketPage({
    super.key,
    required this.tournament,
    required this.getMatches,
    required this.addMatch,
    required this.updateMatch,
    required this.deleteMatch,
  });

  @override
  State<BracketPage> createState() => _BracketPageState();
}

class _BracketPageState extends State<BracketPage> {
  late final bool _isSwiss;
  final CalculateStandings _calculateStandingsUsecase = CalculateStandings();
  List<BracketMatch> _matches = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _isSwiss = widget.tournament.format.toLowerCase().contains('swiss');
    _loadMatches();
  }

  Future<void> _loadMatches() async {
    setState(() => _isLoading = true);
    final loaded = await widget.getMatches(widget.tournament.id);
    if (loaded.isEmpty) {
      final defaults = _defaultMatchesForTournament();
      for (final item in defaults) {
        await widget.addMatch(item);
      }
      _matches = await widget.getMatches(widget.tournament.id);
    } else {
      _matches = loaded;
    }
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  List<BracketMatch> _defaultMatchesForTournament() {
    final tId = widget.tournament.id;
    if (_isSwiss) {
      return [
        BracketMatch(
          id: '${tId}_m1',
          tournamentId: tId,
          roundLabel: 'Round 4',
          playerA: 'Raka Pratama',
          playerB: 'Dimas Arya',
          scoreA: 0,
          scoreB: 0,
          isFinished: false,
        ),
        BracketMatch(
          id: '${tId}_m2',
          tournamentId: tId,
          roundLabel: 'Round 4',
          playerA: 'Nadia Putri',
          playerB: 'Kevin Santoso',
          scoreA: 1,
          scoreB: 0,
          isFinished: false,
        ),
      ];
    }
    return [
      BracketMatch(
        id: '${tId}_m1',
        tournamentId: tId,
        roundLabel: 'Semifinal 1',
        playerA: 'Tim Garuda',
        playerB: 'Tim Rajawali',
        scoreA: 2,
        scoreB: 1,
        isFinished: true,
      ),
      BracketMatch(
        id: '${tId}_m2',
        tournamentId: tId,
        roundLabel: 'Semifinal 2',
        playerA: 'Tim Elang',
        playerB: 'Tim Macan',
        scoreA: 0,
        scoreB: 0,
        isFinished: false,
      ),
    ];
  }

  String _statusLabel(BracketMatch match) {
    if (match.isFinished) {
      return '${match.scoreA} - ${match.scoreB} (Selesai)';
    }
    if (match.scoreA > 0 || match.scoreB > 0) {
      return '${match.scoreA} - ${match.scoreB} (Live)';
    }
    return 'Live';
  }

  String? _winnerLabel(BracketMatch match) {
    if (!match.isFinished) return null;
    if (match.scoreA > match.scoreB) return 'Pemenang: ${match.playerA}';
    if (match.scoreB > match.scoreA) return 'Pemenang: ${match.playerB}';
    return 'Hasil: Seri';
  }

  Future<void> _editMatchScore(BracketMatch match) async {
    final scoreAController = TextEditingController(
      text: match.scoreA.toString(),
    );
    final scoreBController = TextEditingController(
      text: match.scoreB.toString(),
    );
    bool finished = match.isFinished;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                '${match.roundLabel}: ${match.playerA} vs ${match.playerB}',
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: scoreAController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Skor ${match.playerA}',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: scoreBController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Skor ${match.playerB}',
                    ),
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
            );
          },
        );
      },
    );

    if (saved == true && mounted) {
      final parsedA =
          int.tryParse(scoreAController.text.trim()) ?? match.scoreA;
      final parsedB =
          int.tryParse(scoreBController.text.trim()) ?? match.scoreB;

      final updated = match.copyWith(
        scoreA: parsedA < 0 ? 0 : parsedA,
        scoreB: parsedB < 0 ? 0 : parsedB,
        isFinished: finished,
      );

      await widget.updateMatch(updated);
      await _loadMatches();
    }

    scoreAController.dispose();
    scoreBController.dispose();
  }

  Future<void> _addMatchDialog() async {
    final roundController = TextEditingController(
      text: _isSwiss ? 'Round 5' : 'Final',
    );
    final playerAController = TextEditingController();
    final playerBController = TextEditingController();

    final created = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Tambah Pertandingan'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: roundController,
                  decoration: const InputDecoration(labelText: 'Ronde / Babak'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: playerAController,
                  decoration: const InputDecoration(
                    labelText: 'Peserta / Tim A',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: playerBController,
                  decoration: const InputDecoration(
                    labelText: 'Peserta / Tim B',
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
              child: const Text('Tambah'),
            ),
          ],
        );
      },
    );

    if (created == true && mounted) {
      final nameA = playerAController.text.trim();
      final nameB = playerBController.text.trim();
      final round = roundController.text.trim();

      if (nameA.isNotEmpty && nameB.isNotEmpty) {
        final newMatch = BracketMatch(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          tournamentId: widget.tournament.id,
          roundLabel: round.isEmpty ? 'Match Baru' : round,
          playerA: nameA,
          playerB: nameB,
        );
        await widget.addMatch(newMatch);
        await _loadMatches();
      }
    }

    roundController.dispose();
    playerAController.dispose();
    playerBController.dispose();
  }

  Future<void> _deleteMatch(BracketMatch match) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Pertandingan?'),
        content: Text(
          'Hapus "${match.playerA} vs ${match.playerB}" (${match.roundLabel})?',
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
      await widget.deleteMatch(match.id);
      await _loadMatches();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tournament = widget.tournament;
    final standings = _calculateStandingsUsecase(_matches);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tournament.name),
          actions: [
            if (tournament.isLive)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Chip(
                  label: const Text('LIVE'),
                  backgroundColor: Colors.redAccent,
                  labelStyle: const TextStyle(color: Colors.white),
                ),
              ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Bagan'),
              Tab(text: 'Jadwal'),
              Tab(text: 'Detail'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Bagan interaktif
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Format: ${tournament.format}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _addMatchDialog,
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Match'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Tap pertandingan untuk mengubah skor atau status.',
                        style: TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: _isSwiss
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Klasemen Poin Swiss',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                    const SizedBox(height: 8),
                                    ...standings.entries.map((entry) {
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 2,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(entry.key),
                                            Text(
                                              '${entry.value} pts',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Alur Gugur (Single Elimination)',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                    const SizedBox(height: 8),
                                    ..._matches.map((match) {
                                      final winnerText = !match.isFinished
                                          ? 'Menunggu hasil'
                                          : match.scoreA > match.scoreB
                                          ? '${match.playerA} lolos'
                                          : match.scoreB > match.scoreA
                                          ? '${match.playerB} lolos'
                                          : 'Seri';
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 3,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                '${match.roundLabel}: ${match.playerA} vs ${match.playerB}',
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              winnerText,
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: match.isFinished
                                                    ? Colors.indigo
                                                    : Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ..._matches.map((match) {
                        final winner = _winnerLabel(match);
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: Icon(
                              match.isFinished
                                  ? Icons.check_circle_outline
                                  : (_isSwiss
                                        ? Icons.grid_view_outlined
                                        : Icons.emoji_events_outlined),
                            ),
                            title: Text('${match.playerA} vs ${match.playerB}'),
                            subtitle: Text(
                              [
                                '${match.roundLabel} • Skor: ${match.scoreA} - ${match.scoreB}',
                                ?winner,
                              ].join('\n'),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(_statusLabel(match)),
                                const SizedBox(width: 4),
                                const Icon(Icons.edit, size: 18),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 20,
                                  ),
                                  tooltip: 'Hapus pertandingan',
                                  onPressed: () => _deleteMatch(match),
                                ),
                              ],
                            ),
                            onTap: () => _editMatchScore(match),
                          ),
                        );
                      }),
                    ],
                  ),

            // Tab 2: Jadwal
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(tournament.scheduleInfo),
            ),

            // Tab 3: Detail & Link Live
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tournament.detailInfo),
                  const SizedBox(height: 16),
                  if (tournament.liveStreamUrl != null) ...[
                    const Text(
                      'Link Live Stream:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    SelectableText(
                      tournament.liveStreamUrl!,
                      style: const TextStyle(color: Colors.indigo),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
