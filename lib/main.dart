import 'package:material_ui/material_ui.dart';

import 'features/account/data/datasources/auth_remote_datasource.dart';
import 'features/account/data/repositories/auth_repository_impl.dart';
import 'features/account/domain/usecases/login_user.dart';
import 'features/account/domain/usecases/register_user.dart';
import 'features/account/presentation/pages/account_page.dart';
import 'features/account/presentation/pages/auth_controller.dart';
import 'features/tournament/data/datasources/match_remote_datasource.dart';
import 'features/tournament/data/datasources/tournament_remote_datasource.dart';
import 'features/tournament/data/repositories/match_repository_impl.dart';
import 'features/tournament/data/repositories/tournament_repository_impl.dart';
import 'features/tournament/domain/usecases/add_match.dart';
import 'features/tournament/domain/usecases/add_tournament.dart';
import 'features/tournament/domain/usecases/delete_match.dart';
import 'features/tournament/domain/usecases/delete_tournament.dart';
import 'features/tournament/domain/usecases/get_matches.dart';
import 'features/tournament/domain/usecases/get_tournaments.dart';
import 'features/tournament/domain/usecases/update_match.dart';
import 'features/tournament/domain/usecases/update_tournament.dart';
import 'features/tournament/presentation/pages/explore_page.dart';
import 'features/tournament/presentation/pages/home_page.dart';
import 'features/tournament/presentation/pages/live_page.dart';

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
  late final AddTournament _addTournament;
  late final UpdateTournament _updateTournament;
  late final DeleteTournament _deleteTournament;

  late final GetMatches _getMatches;
  late final AddMatch _addMatch;
  late final UpdateMatch _updateMatch;
  late final DeleteMatch _deleteMatch;

  late final List<Widget> _pages;
  late final AuthController _authController;

  void selectTab(int index) {
    if (index < 0 || index >= _pages.length) return;
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void initState() {
    super.initState();
    final authRepository = AuthRepositoryImpl(AuthRemoteDataSourceImpl());
    _authController = AuthController(
      loginUser: LoginUser(authRepository),
      registerUser: RegisterUser(authRepository),
    );

    final repository = TournamentRepositoryImpl(
      TournamentRemoteDataSourceImpl(),
    );
    _getTournaments = GetTournaments(repository);
    _addTournament = AddTournament(repository);
    _updateTournament = UpdateTournament(repository);
    _deleteTournament = DeleteTournament(repository);

    final matchRepository = MatchRepositoryImpl(MatchRemoteDataSourceImpl());
    _getMatches = GetMatches(matchRepository);
    _addMatch = AddMatch(matchRepository);
    _updateMatch = UpdateMatch(matchRepository);
    _deleteMatch = DeleteMatch(matchRepository);

    _pages = [
      HomePage(
        authController: _authController,
        getTournaments: _getTournaments,
        addTournament: _addTournament,
        updateTournament: _updateTournament,
        deleteTournament: _deleteTournament,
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
        authController: _authController,
        getTournaments: _getTournaments,
        createTournament: _addTournament,
        updateTournament: _updateTournament,
        deleteTournament: _deleteTournament,
        onDataChanged: () {
          setState(() {});
        },
      ),
    ];
  }

  @override
  void dispose() {
    _authController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: selectTab,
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
