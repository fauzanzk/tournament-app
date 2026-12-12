import 'package:material_ui/material_ui.dart';

import '../../../tournament/domain/usecases/create_tournament.dart';
import '../../../tournament/domain/usecases/delete_tournament.dart';
import '../../../tournament/domain/usecases/get_tournaments.dart';
import '../../../tournament/domain/usecases/update_tournament.dart';
import '../../../tournament/presentation/pages/create_tournament_page.dart';
import '../../../tournament/presentation/pages/my_tournaments_page.dart';

class AccountPage extends StatelessWidget {
  final GetTournaments getTournaments;
  final CreateTournament createTournament;
  final UpdateTournament updateTournament;
  final DeleteTournament deleteTournament;
  final VoidCallback? onDataChanged;

  const AccountPage({
    super.key,
    required this.getTournaments,
    required this.createTournament,
    required this.updateTournament,
    required this.deleteTournament,
    this.onDataChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: ListTile(
              leading: CircleAvatar(child: Icon(Icons.person)),
              title: Text('Organizer Tourney'),
              subtitle: Text('organizer@tourneymaker.app'),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Kelola Turnamen',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.add_circle_outline),
                  title: const Text('Buat Turnamen Baru'),
                  subtitle: const Text('Atur format Swiss atau Sistem Gugur'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final created = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CreateTournamentPage(
                          createTournament: createTournament,
                        ),
                      ),
                    );
                    if (created == true && context.mounted) {
                      onDataChanged?.call();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Turnamen baru berhasil ditambahkan.'),
                        ),
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.emoji_events_outlined),
                  title: const Text('Turnamen Saya'),
                  subtitle: const Text(
                    'Update status live, jadwal, dan link live',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MyTournamentsPage(
                          getTournaments: getTournaments,
                          updateTournament: updateTournament,
                          deleteTournament: deleteTournament,
                        ),
                      ),
                    );
                    if (context.mounted) {
                      onDataChanged?.call();
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
