import 'package:material_ui/material_ui.dart';

import '../../domain/entities/tournament.dart';
import '../../domain/usecases/add_match.dart';
import '../../domain/usecases/delete_match.dart';
import '../../domain/usecases/get_matches.dart';
import '../../domain/usecases/get_tournaments.dart';
import '../../domain/usecases/update_match.dart';
import 'bracket_page.dart';

class HomePage extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tourney Maker')),
      body: FutureBuilder<List<Tournament>>(
        future: getTournaments(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final tournaments = snapshot.data ?? [];
          if (tournaments.isEmpty) {
            return const Center(child: Text('Belum ada turnamen.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tournaments.length,
            itemBuilder: (context, index) {
              final item = tournaments[index];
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
                  onTap: () {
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
                ),
              );
            },
          );
        },
      ),
    );
  }
}
