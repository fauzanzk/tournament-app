import 'package:material_ui/material_ui.dart';

import '../../domain/entities/tournament.dart';
import '../../domain/usecases/add_match.dart';
import '../../domain/usecases/delete_match.dart';
import '../../domain/usecases/get_matches.dart';
import '../../domain/usecases/get_tournaments.dart';
import '../../domain/usecases/update_match.dart';
import 'bracket_page.dart';

class HomePage extends StatefulWidget {
  final GetTournaments getTournaments;
  final GetMatches getMatches;
  final AddMatch addMatch;
  final UpdateMatch updateMatch;
  final DeleteMatch deleteMatch;

  const HomePage({
    super.key,
    required this.getTournaments,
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
  Object? _error;

  @override
  void initState() {
    super.initState();
    _loadTournaments();
  }

  Future<void> _loadTournaments() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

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
      await _loadTournaments();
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
        onRefresh: _loadTournaments,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 160),
            const Center(child: Text('Belum ada turnamen.')),
            const SizedBox(height: 12),
            Center(
              child: TextButton.icon(
                onPressed: _loadTournaments,
                icon: const Icon(Icons.refresh),
                label: const Text('Muat Ulang'),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadTournaments,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _tournaments.length,
        itemBuilder: (context, index) {
          final item = _tournaments[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(item.name),
              subtitle: Text('${item.category} • ${item.format}'),
              trailing: item.isLive
                  ? const Chip(
                      label: Text('LIVE'),
                      backgroundColor: Colors.redAccent,
                      labelStyle: TextStyle(color: Colors.white),
                    )
                  : const Text('Upcoming'),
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
    );
  }
}
