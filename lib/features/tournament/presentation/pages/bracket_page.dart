import 'package:material_ui/material_ui.dart';

import '../../domain/entities/bracket_match.dart';
import '../../domain/entities/tournament.dart';
import '../../domain/usecases/add_match.dart';
import '../../domain/usecases/calculate_standings.dart';
import '../../domain/usecases/delete_match.dart';
import '../../domain/usecases/get_matches.dart';
import '../../domain/usecases/update_match.dart';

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
  bool _isMutating = false;
  bool _isOrganizerMode = true;
  Object? _loadError;
  String _selectedStatusFilter = 'Semua';
  final List<String> _statusFilters = const ['Semua', 'Live', 'Selesai'];
  String _selectedRoundFilter = 'Semua Ronde';

  List<String> get _availableRounds {
    final rounds = <String>{'Semua Ronde'};
    for (final match in _matches) {
      final label = match.roundLabel.trim();
      if (label.isNotEmpty) {
        rounds.add(label);
      }
    }
    return rounds.toList();
  }

  List<BracketMatch> get _filteredMatches {
    final activeRound = _availableRounds.contains(_selectedRoundFilter)
        ? _selectedRoundFilter
        : 'Semua Ronde';

    return _matches.where((match) {
      final matchesStatus = switch (_selectedStatusFilter) {
        'Live' => !match.isFinished,
        'Selesai' => match.isFinished,
        _ => true,
      };
      final matchesRound =
          activeRound == 'Semua Ronde' ||
          match.roundLabel.trim() == activeRound;
      return matchesStatus && matchesRound;
    }).toList();
  }

  String? _winnerName(BracketMatch match) {
    if (!match.isFinished) return null;
    if (match.scoreA > match.scoreB) return match.playerA;
    if (match.scoreB > match.scoreA) return match.playerB;
    return null;
  }

  List<String> _winnersForRoundKeyword(String keyword) {
    if (_isSwiss) return const [];
    final winners = <String>[];
    for (final match in _matches) {
      final matchesRound = match.roundLabel.toLowerCase().contains(keyword);
      if (!matchesRound) continue;
      final winner = _winnerName(match);
      if (winner != null && !winners.contains(winner)) {
        winners.add(winner);
      }
    }
    return winners;
  }

  List<String> get _quarterfinalWinners =>
      _winnersForRoundKeyword('perempatfinal');

  List<String> get _semifinalWinners => _winnersForRoundKeyword('semifinal');

  bool get _hasSemifinalMatches =>
      _matches.any((m) => m.roundLabel.toLowerCase().contains('semifinal'));

  bool get _hasFinalMatch =>
      _matches.any((m) => m.roundLabel.trim().toLowerCase() == 'final');

  bool get _canGenerateSemifinals {
    if (_isSwiss || !_isOrganizerMode) return false;
    return !_hasSemifinalMatches && _quarterfinalWinners.length >= 4;
  }

  bool get _canGenerateFinal {
    if (_isSwiss || !_isOrganizerMode) return false;
    return !_hasFinalMatch && _semifinalWinners.length >= 2;
  }

  String? get _nextRoundButtonLabel {
    if (_canGenerateSemifinals) {
      return 'Buat Semifinal (${_quarterfinalWinners.length} Lolos)';
    }
    if (_canGenerateFinal) {
      return 'Buat Final: ${_semifinalWinners[0]} vs ${_semifinalWinners[1]}';
    }
    return null;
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

  void _showViewerModeNotice() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Aktifkan Mode Panitia untuk mengubah pertandingan.'),
      ),
    );
  }

  Future<void> _generateNextKnockoutRound() async {
    if (!_isOrganizerMode) {
      _showViewerModeNotice();
      return;
    }
    if (_isMutating) return;
    final baseId =
        '${widget.tournament.id}_${DateTime.now().millisecondsSinceEpoch}';

    setState(() => _isMutating = true);
    try {
      if (_canGenerateSemifinals) {
        final qWinners = _quarterfinalWinners;
        final sf1 = BracketMatch(
          id: '${baseId}_sf1',
          tournamentId: widget.tournament.id,
          roundLabel: 'Semifinal 1',
          playerA: qWinners[0],
          playerB: qWinners[1],
          scoreA: 0,
          scoreB: 0,
          isFinished: false,
        );
        final sf2 = BracketMatch(
          id: '${baseId}_sf2',
          tournamentId: widget.tournament.id,
          roundLabel: 'Semifinal 2',
          playerA: qWinners[2],
          playerB: qWinners[3],
          scoreA: 0,
          scoreB: 0,
          isFinished: false,
        );

        await widget.addMatch(sf1);
        await widget.addMatch(sf2);
        await _loadMatches(showSpinner: false);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pertandingan Semifinal 1 & 2 berhasil dibuat.'),
            ),
          );
        }
        return;
      }

      if (_canGenerateFinal) {
        final sWinners = _semifinalWinners;
        final finalMatch = BracketMatch(
          id: '${baseId}_final',
          tournamentId: widget.tournament.id,
          roundLabel: 'Final',
          playerA: sWinners[0],
          playerB: sWinners[1],
          scoreA: 0,
          scoreB: 0,
          isFinished: false,
        );

        await widget.addMatch(finalMatch);
        await _loadMatches(showSpinner: false);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Pertandingan Final dibuat: ${sWinners[0]} vs ${sWinners[1]}',
              ),
            ),
          );
        }
      }
    } catch (e) {
      _showErrorSnackBar('Gagal membuat babak berikutnya', e);
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _isSwiss = widget.tournament.format.toLowerCase().contains('swiss');
    _loadMatches();
  }

  Future<void> _loadMatches({bool showSpinner = true}) async {
    if (showSpinner) {
      setState(() {
        _isLoading = true;
        _loadError = null;
      });
    } else {
      _loadError = null;
    }

    try {
      final loaded = await widget.getMatches(widget.tournament.id);
      if (!mounted) return;
      setState(() {
        _matches = loaded;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e;
        _isLoading = false;
      });
    }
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
    if (!_isOrganizerMode) {
      _showViewerModeNotice();
      return;
    }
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

      setState(() => _isMutating = true);
      try {
        await widget.updateMatch(updated);
        await _loadMatches(showSpinner: false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Skor pertandingan diperbarui.')),
          );
        }
      } catch (e) {
        _showErrorSnackBar('Gagal menyimpan skor', e);
      } finally {
        if (mounted) {
          setState(() => _isMutating = false);
        }
      }
    }

    scoreAController.dispose();
    scoreBController.dispose();
  }

  Future<void> _addMatchDialog() async {
    if (!_isOrganizerMode) {
      _showViewerModeNotice();
      return;
    }
    if (_isMutating) return;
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

        setState(() => _isMutating = true);
        try {
          await widget.addMatch(newMatch);
          await _loadMatches(showSpinner: false);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Pertandingan ditambahkan.')),
            );
          }
        } catch (e) {
          _showErrorSnackBar('Gagal menambah pertandingan', e);
        } finally {
          if (mounted) {
            setState(() => _isMutating = false);
          }
        }
      }
    }

    roundController.dispose();
    playerAController.dispose();
    playerBController.dispose();
  }

  Future<void> _deleteMatch(BracketMatch match) async {
    if (!_isOrganizerMode) {
      _showViewerModeNotice();
      return;
    }
    if (_isMutating) return;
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
      setState(() => _isMutating = true);
      try {
        await widget.deleteMatch(match.id);
        await _loadMatches(showSpinner: false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pertandingan dihapus.')),
          );
        }
      } catch (e) {
        _showErrorSnackBar('Gagal menghapus pertandingan', e);
      } finally {
        if (mounted) {
          setState(() => _isMutating = false);
        }
      }
    }
  }

  Widget _buildBracketTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_loadError != null && _matches.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 40, color: Colors.grey),
              const SizedBox(height: 12),
              Text(
                'Gagal memuat pertandingan: $_loadError',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadMatches,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final standings = _calculateStandingsUsecase(_matches);

    return RefreshIndicator(
      onRefresh: () => _loadMatches(showSpinner: false),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Format: ${widget.tournament.format}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (_isOrganizerMode)
                TextButton.icon(
                  onPressed: _isMutating ? null : _addMatchDialog,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Match'),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _isOrganizerMode
                ? 'Mode Panitia aktif: tap pertandingan untuk mengubah skor atau status.'
                : 'Mode Penonton: tampilan hanya baca (aktifkan Mode Panitia untuk mengedit).',
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _statusFilters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = _statusFilters[index];
                final selected = _selectedStatusFilter == filter;
                return ChoiceChip(
                  label: Text(filter),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      _selectedStatusFilter = filter;
                    });
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _availableRounds.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final round = _availableRounds[index];
                final activeRound =
                    _availableRounds.contains(_selectedRoundFilter)
                    ? _selectedRoundFilter
                    : 'Semua Ronde';
                final selected = activeRound == round;
                return ChoiceChip(
                  label: Text(round),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      _selectedRoundFilter = round;
                    });
                  },
                );
              },
            ),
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
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        ...standings.map((entry) {
                          final diffPrefix = entry.scoreDiff > 0 ? '+' : '';
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: [
                                Expanded(child: Text(entry.player)),
                                Text(
                                  '${entry.wins}W • $diffPrefix${entry.scoreDiff}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  '${entry.points} pts',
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
                          style: Theme.of(context).textTheme.titleSmall,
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
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
          if (_nextRoundButtonLabel != null) ...[
            FilledButton.icon(
              onPressed: _isMutating ? null : _generateNextKnockoutRound,
              icon: const Icon(Icons.emoji_events),
              label: Text(_nextRoundButtonLabel!),
            ),
            const SizedBox(height: 12),
          ],
          if (_filteredMatches.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text('Tidak ada pertandingan yang cocok dengan filter.'),
              ),
            )
          else
            ..._filteredMatches.map((match) {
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
                      if (_isOrganizerMode) ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.edit, size: 18),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20),
                          tooltip: 'Hapus pertandingan',
                          onPressed: _isMutating
                              ? null
                              : () => _deleteMatch(match),
                        ),
                      ],
                    ],
                  ),
                  onTap: _isMutating ? null : () => _editMatchScore(match),
                ),
              );
            }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tournament = widget.tournament;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tournament.name),
          actions: [
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _isOrganizerMode = !_isOrganizerMode;
                });
              },
              icon: Icon(
                _isOrganizerMode
                    ? Icons.admin_panel_settings
                    : Icons.visibility,
                size: 18,
              ),
              label: Text(_isOrganizerMode ? 'Panitia' : 'Penonton'),
            ),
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
            _buildBracketTab(),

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
