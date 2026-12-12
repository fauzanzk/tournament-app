import 'package:material_ui/material_ui.dart';

import '../../domain/entities/tournament.dart';
import '../../domain/usecases/add_match.dart';
import '../../domain/usecases/delete_match.dart';
import '../../domain/usecases/get_matches.dart';
import '../../domain/usecases/get_tournaments.dart';
import '../../domain/usecases/update_match.dart';
import 'bracket_page.dart';

class LivePage extends StatelessWidget {
  final GetTournaments getTournaments;
  final GetMatches getMatches;
  final AddMatch addMatch;
  final UpdateMatch updateMatch;
  final DeleteMatch deleteMatch;

  const LivePage({
    super.key,
    required this.getTournaments,
    required this.getMatches,
    required this.addMatch,
    required this.updateMatch,
    required this.deleteMatch,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sedang Live')),
      body: FutureBuilder<List<Tournament>>(
        future: getTournaments(onlyLive: true),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final liveTournaments = snapshot.data ?? [];
          if (liveTournaments.isEmpty) {
            return const Center(
              child: Text('Tidak ada turnamen yang live saat ini.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: liveTournaments.length,
            itemBuilder: (context, index) {
              final item = liveTournaments[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          const Chip(
                            label: Text('LIVE'),
                            backgroundColor: Colors.redAccent,
                            labelStyle: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('${item.category} • ${item.format}'),
                      if (item.liveStreamUrl != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          item.liveStreamUrl!,
                          style: const TextStyle(color: Colors.indigo),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BracketPage(
                                  tournament: item,
                                  getMatches: getMatches,
                                  addMatch: addMatch,
                                  updateMatch: updateMatch,
                                  deleteMatch: deleteMatch,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.account_tree_outlined),
                          label: const Text('Lihat Bagan & Live'),
                        ),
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
