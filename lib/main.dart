import 'package:material_ui/material_ui.dart';

import 'features/tournament/data/datasources/match_remote_datasource.dart';
import 'features/tournament/data/datasources/tournament_remote_datasource.dart';
import 'features/tournament/data/repositories/match_repository_impl.dart';
import 'features/tournament/data/repositories/tournament_repository_impl.dart';
import 'features/tournament/domain/usecases/add_match.dart';
import 'features/tournament/domain/usecases/create_tournament.dart';
import 'features/tournament/domain/usecases/delete_match.dart';
import 'features/tournament/domain/usecases/delete_tournament.dart';
import 'features/tournament/domain/usecases/get_matches.dart';
import 'features/tournament/domain/usecases/get_tournaments.dart';
import 'features/tournament/domain/usecases/update_match.dart';
import 'features/tournament/domain/usecases/update_tournament.dart';
import 'features/tournament/presentation/pages/home_page.dart';
import 'features/tournament/presentation/pages/explore_page.dart';
import 'features/tournament/presentation/pages/live_page.dart';
import 'features/account/presentation/pages/account_page.dart';

void main() {
  runApp(const TourneyMakerApp());
}

class TourneyMakerApp extends StatelessWidget {
  const TourneyMakerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tourney Maker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const MainNavigationPage(),
    );
  }
}

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _selectedIndex = 0;
  late final GetTournaments _getTournaments;
  late final CreateTournament _createTournament;
  late final UpdateTournament _updateTournament;
  late final DeleteTournament _deleteTournament;

  late final GetMatches _getMatches;
  late final AddMatch _addMatch;
  late final UpdateMatch _updateMatch;
  late final DeleteMatch _deleteMatch;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    final repository = TournamentRepositoryImpl(
      TournamentRemoteDataSourceImpl(),
    );
    _getTournaments = GetTournaments(repository);
    _createTournament = CreateTournament(repository);
    _updateTournament = UpdateTournament(repository);
    _deleteTournament = DeleteTournament(repository);

    final matchRepository = MatchRepositoryImpl(MatchRemoteDataSourceImpl());
    _getMatches = GetMatches(matchRepository);
    _addMatch = AddMatch(matchRepository);
    _updateMatch = UpdateMatch(matchRepository);
    _deleteMatch = DeleteMatch(matchRepository);

    _pages = [
      HomePage(
        getTournaments: _getTournaments,
        getMatches: _getMatches,
        addMatch: _addMatch,
        updateMatch: _updateMatch,
        deleteMatch: _deleteMatch,
      ),
      ExplorePage(
        getTournaments: _getTournaments,
        getMatches: _getMatches,
        addMatch: _addMatch,
        updateMatch: _updateMatch,
        deleteMatch: _deleteMatch,
      ),
      LivePage(
        getTournaments: _getTournaments,
        getMatches: _getMatches,
        addMatch: _addMatch,
        updateMatch: _updateMatch,
        deleteMatch: _deleteMatch,
      ),
      AccountPage(
        getTournaments: _getTournaments,
        createTournament: _createTournament,
        updateTournament: _updateTournament,
        deleteTournament: _deleteTournament,
        onDataChanged: () {
          setState(() {});
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.live_tv_outlined),
            selectedIcon: Icon(Icons.live_tv),
            label: 'Live',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
