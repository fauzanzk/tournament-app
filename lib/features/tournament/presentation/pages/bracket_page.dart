import 'package:material_ui/material_ui.dart';

import '../../domain/entities/bracket_match.dart';
import '../../domain/entities/tournament.dart';
import '../../domain/usecases/calculate_standings.dart';
import '../../domain/usecases/get_matches.dart';

class BracketPage extends StatefulWidget {
  final Tournament tournament;
  final GetMatches getMatches;

  const BracketPage({
    super.key,
    required this.tournament,
    required this.getMatches,
  });

  @override
  State<BracketPage> createState() => _BracketPageState();
}

class _BracketPageState extends State<BracketPage> {
  late final bool _isSwiss;
  final CalculateStandings _calculateStandingsUsecase = CalculateStandings();

  List<BracketMatch> _matches = [];
  bool _isLoading = true;
  Object? _loadError;
  String _selectedStatusFilter = 'Semua';
  final List<String> _statusFilters = const ['Semua', 'Live', 'Selesai'];
  String _selectedRoundFilter = 'Semua Ronde';

  @override
  void initState() {
    super.initState();
    _isSwiss = widget.tournament.format.toLowerCase().contains('swiss');
    _loadMatches();
  }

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
          Text(
            'Format: ${widget.tournament.format} • Mode Penonton',
            style: Theme.of(context).textTheme.titleMedium,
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
                  trailing: Text(_statusLabel(match)),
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
            _buildBracketTab(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(tournament.scheduleInfo),
            ),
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
