import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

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

class _BracketPageState extends State<BracketPage> with RouteAware {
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

  @override
  void didPopNext() {
    _loadMatches(showSpinner: false);
  }

  Future<void> _openLiveStream(String rawUrl) async {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return;

    final normalized =
        trimmed.startsWith('http://') || trimmed.startsWith('https://')
        ? trimmed
        : 'https://$trimmed';

    final uri = Uri.tryParse(normalized);
    if (uri == null || uri.host.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Link live stream tidak valid.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat membuka link live stream.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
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
      return '${match.scoreA} - ${match.scoreB} • Selesai';
    }
    if (match.scoreA > 0 || match.scoreB > 0) {
      return '${match.scoreA} - ${match.scoreB} • Live';
    }
    return 'Live';
  }

  String? _winnerLabel(BracketMatch match) {
    if (!match.isFinished) return null;
    if (match.scoreA > match.scoreB) return 'Pemenang: ${match.playerA}';
    if (match.scoreB > match.scoreA) return 'Pemenang: ${match.playerB}';
    return 'Hasil: Seri';
  }

  Card _styledCard({required Widget child, EdgeInsetsGeometry? margin}) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: margin,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: child,
    );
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
    final colorScheme = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: () => _loadMatches(showSpinner: false),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Icon(Icons.sports_esports, size: 20, color: colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${widget.tournament.format} • Mode Penonton',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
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
                  showCheckmark: false,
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
                  showCheckmark: false,
                  onSelected: (_) {
                    setState(() {
                      _selectedRoundFilter = round;
                    });
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          _styledCard(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: _isSwiss
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.leaderboard_outlined,
                              size: 18,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Klasemen Poin Swiss',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const Divider(height: 18),
                        ...standings.asMap().entries.map((entryItem) {
                          final rank = entryItem.key + 1;
                          final entry = entryItem.value;
                          final diffPrefix = entry.scoreDiff > 0 ? '+' : '';
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 24,
                                  child: Text(
                                    '#$rank',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: rank <= 3
                                          ? colorScheme.primary
                                          : colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    entry.player,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${entry.wins}W • $diffPrefix${entry.scoreDiff}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colorScheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${entry.points} pts',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: colorScheme.onPrimaryContainer,
                                    ),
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
                        Row(
                          children: [
                            Icon(
                              Icons.account_tree_outlined,
                              size: 18,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Alur Gugur (Single Elimination)',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const Divider(height: 18),
                        ..._matches.map((match) {
                          final winnerText = !match.isFinished
                              ? 'Menunggu hasil'
                              : match.scoreA > match.scoreB
                              ? '${match.playerA} lolos'
                              : match.scoreB > match.scoreA
                              ? '${match.playerB} lolos'
                              : 'Seri';
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${match.roundLabel}: ${match.playerA} vs ${match.playerB}',
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: match.isFinished
                                        ? colorScheme.primaryContainer
                                        : colorScheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    winnerText,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: match.isFinished
                                          ? colorScheme.onPrimaryContainer
                                          : colorScheme.onSurfaceVariant,
                                    ),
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
          const SizedBox(height: 14),
          if (_filteredMatches.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text('Tidak ada pertandingan yang cocok dengan filter.'),
              ),
            )
          else
            ..._filteredMatches.map((match) {
              final winner = _winnerLabel(match);
              return _styledCard(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: match.isFinished
                        ? Colors.teal.withValues(alpha: 0.14)
                        : colorScheme.primaryContainer,
                    child: Icon(
                      match.isFinished
                          ? Icons.check_circle_outline
                          : (_isSwiss
                                ? Icons.grid_view_outlined
                                : Icons.emoji_events_outlined),
                      color: match.isFinished
                          ? Colors.teal
                          : colorScheme.onPrimaryContainer,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    '${match.playerA} vs ${match.playerB}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    [
                      '${match.roundLabel} • Skor: ${match.scoreA} - ${match.scoreB}',
                      ?winner,
                    ].join('\n'),
                  ),
                  trailing: Text(
                    _statusLabel(match),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: match.isFinished
                          ? Colors.teal
                          : colorScheme.primary,
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildScheduleTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final colorScheme = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: () => _loadMatches(showSpinner: false),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          _styledCard(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Informasi Jadwal Turnamen',
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(widget.tournament.scheduleInfo),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Jadwal Pertandingan (${_matches.length})',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (_matches.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('Jadwal pertandingan belum tersedia.'),
            )
          else
            ..._matches.map(
              (match) => _styledCard(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(
                    Icons.schedule,
                    color: match.isFinished ? Colors.teal : colorScheme.primary,
                  ),
                  title: Text(
                    '${match.playerA} vs ${match.playerB}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(match.roundLabel),
                  trailing: Text(
                    match.isFinished ? 'Selesai' : 'Terjadwal',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: match.isFinished
                          ? Colors.teal
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tournament = widget.tournament;
    final streamUrl = tournament.liveStreamUrl?.trim();
    final colorScheme = Theme.of(context).colorScheme;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tournament.name),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Muat Ulang',
              onPressed: _isLoading
                  ? null
                  : () => _loadMatches(showSpinner: false),
            ),
            if (tournament.isLive)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Chip(
                  avatar: const Icon(
                    Icons.fiber_manual_record,
                    size: 12,
                    color: Colors.white,
                  ),
                  label: const Text('LIVE'),
                  backgroundColor: Colors.redAccent,
                  labelStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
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
            _buildScheduleTab(),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _styledCard(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(tournament.detailInfo),
                  ),
                ),
                if (streamUrl != null && streamUrl.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _styledCard(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _openLiveStream(streamUrl),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.live_tv,
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Buka Link Live Stream',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    streamUrl,
                                    style: TextStyle(
                                      color: colorScheme.primary,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.open_in_new,
                              size: 18,
                              color: colorScheme.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
