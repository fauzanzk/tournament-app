import 'package:material_ui/material_ui.dart';

import '../../../tournament/domain/entities/tournament.dart';
import '../../../tournament/domain/usecases/add_match.dart';
import '../../../tournament/domain/usecases/add_participants.dart';
import '../../../tournament/domain/usecases/add_tournament.dart';
import '../../../tournament/domain/usecases/delete_match.dart';
import '../../../tournament/domain/usecases/delete_participant.dart';
import '../../../tournament/domain/usecases/delete_tournament.dart';
import '../../../tournament/domain/usecases/get_matches.dart';
import '../../../tournament/domain/usecases/get_participants.dart';
import '../../../tournament/domain/usecases/get_tournaments.dart';
import '../../../tournament/domain/usecases/update_match.dart';
import '../../../tournament/domain/usecases/update_tournament.dart';
import '../../../tournament/presentation/pages/create_tournament_page.dart';
import '../../../tournament/presentation/pages/manage_tournament_page.dart';
import '../../../tournament/presentation/pages/my_tournaments_page.dart';
import 'auth_controller.dart';

class AccountPage extends StatefulWidget {
  final AuthController authController;
  final GetTournaments getTournaments;
  final AddTournament createTournament;
  final UpdateTournament updateTournament;
  final DeleteTournament deleteTournament;
  final GetMatches getMatches;
  final AddMatch addMatch;
  final UpdateMatch updateMatch;
  final DeleteMatch deleteMatch;
  final GetParticipants getParticipants;
  final AddParticipants addParticipants;
  final DeleteParticipant deleteParticipant;
  final VoidCallback? onDataChanged;

  const AccountPage({
    super.key,
    required this.authController,
    required this.getTournaments,
    required this.createTournament,
    required this.updateTournament,
    required this.deleteTournament,
    required this.getMatches,
    required this.addMatch,
    required this.updateMatch,
    required this.deleteMatch,
    required this.getParticipants,
    required this.addParticipants,
    required this.deleteParticipant,
    this.onDataChanged,
  });

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isRegisterMode = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _openParticipantAndSchedulePicker() async {
    try {
      final tournaments = await widget.getTournaments();
      if (!mounted) return;

      if (tournaments.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Buat turnamen terlebih dahulu sebelum kelola peserta.',
            ),
          ),
        );
        return;
      }

      final selected = await showModalBottomSheet<Tournament>(
        context: context,
        builder: (context) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              const ListTile(
                title: Text(
                  'Pilih Turnamen untuk Kelola Peserta & Jadwal',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              ...tournaments.map(
                (t) => ListTile(
                  leading: const Icon(Icons.emoji_events_outlined),
                  title: Text(t.name),
                  subtitle: Text('${t.category} • ${t.format}'),
                  onTap: () => Navigator.pop(context, t),
                ),
              ),
            ],
          ),
        ),
      );

      if (selected == null || !mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ManageTournamentPage(
            tournament: selected,
            getMatches: widget.getMatches,
            addMatch: widget.addMatch,
            updateMatch: widget.updateMatch,
            deleteMatch: widget.deleteMatch,
            getParticipants: widget.getParticipants,
            addParticipants: widget.addParticipants,
            deleteParticipant: widget.deleteParticipant,
          ),
        ),
      );

      if (mounted) {
        widget.onDataChanged?.call();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat daftar turnamen: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _handleSubmit() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty ||
        password.isEmpty ||
        (_isRegisterMode && name.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isRegisterMode
                ? 'Nama, email, dan password wajib diisi.'
                : 'Email dan password wajib diisi.',
          ),
        ),
      );
      return;
    }

    final success = _isRegisterMode
        ? await widget.authController.signUp(
            name: name,
            email: email,
            password: password,
          )
        : await widget.authController.signIn(email: email, password: password);

    if (!mounted) return;
    if (success) {
      _passwordController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isRegisterMode
                ? 'Akun berhasil dibuat dan masuk.'
                : 'Berhasil masuk ke akun turnamen.',
          ),
        ),
      );
    } else if (widget.authController.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.authController.errorMessage!),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _handleLogout() {
    widget.authController.logout();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Kamu keluar dari akun.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: AnimatedBuilder(
        animation: widget.authController,
        builder: (context, _) {
          final user = widget.authController.currentUser;
          final isLoggedIn = widget.authController.isLoggedIn;
          final isLoading = widget.authController.isLoading;
          final errorMessage = widget.authController.errorMessage;

          if (!isLoggedIn) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.visibility_outlined),
                    title: Text('Mode Melihat Saja (Tanpa Akun)'),
                    subtitle: Text(
                      'Kamu bisa melihat daftar turnamen dan bagan. Masuk atau buat akun untuk mengelola turnamen, peserta, dan jadwal.',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _isRegisterMode ? 'Buat Akun Baru' : 'Masuk Akun',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            TextButton(
                              onPressed: isLoading
                                  ? null
                                  : () {
                                      setState(() {
                                        _isRegisterMode = !_isRegisterMode;
                                      });
                                    },
                              child: Text(
                                _isRegisterMode
                                    ? 'Sudah punya akun?'
                                    : 'Daftar',
                              ),
                            ),
                          ],
                        ),
                        if (_isRegisterMode) ...[
                          const SizedBox(height: 12),
                          TextField(
                            controller: _nameController,
                            enabled: !isLoading,
                            decoration: const InputDecoration(
                              labelText: 'Nama Organizer',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        TextField(
                          controller: _emailController,
                          enabled: !isLoading,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _passwordController,
                          enabled: !isLoading,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Password',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        if (errorMessage != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            errorMessage,
                            style: const TextStyle(color: Colors.redAccent),
                          ),
                        ],
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: isLoading ? null : _handleSubmit,
                          icon: isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Icon(
                                  _isRegisterMode
                                      ? Icons.person_add
                                      : Icons.login,
                                ),
                          label: Text(
                            isLoading
                                ? 'Memproses...'
                                : (_isRegisterMode ? 'Daftar Akun' : 'Masuk'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(
                    user?.name.isNotEmpty == true
                        ? user!.name
                        : 'Organizer Tourney',
                  ),
                  subtitle: Text(
                    user?.email.isNotEmpty == true
                        ? user!.email
                        : 'organizer@tourneymaker.app',
                  ),
                  trailing: TextButton(
                    onPressed: _handleLogout,
                    child: const Text('Keluar'),
                  ),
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
                      subtitle: const Text(
                        'Atur format Swiss atau Sistem Gugur',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        final created = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CreateTournamentPage(
                              addTournament: widget.createTournament,
                            ),
                          ),
                        );
                        if (created == true && context.mounted) {
                          widget.onDataChanged?.call();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Turnamen baru berhasil ditambahkan.',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.groups_2_outlined),
                      title: const Text('Kelola Peserta & Jadwal Otomatis'),
                      subtitle: const Text(
                        'Tambah/hapus peserta, acak lawan, dan atur jadwal',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _openParticipantAndSchedulePicker,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.emoji_events_outlined),
                      title: const Text('Turnamen Saya'),
                      subtitle: const Text(
                        'Kelola peserta/jadwal, edit info, atau hapus turnamen',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        final changed = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MyTournamentsPage(
                              getTournaments: widget.getTournaments,
                              updateTournament: widget.updateTournament,
                              deleteTournament: widget.deleteTournament,
                              getMatches: widget.getMatches,
                              addMatch: widget.addMatch,
                              updateMatch: widget.updateMatch,
                              deleteMatch: widget.deleteMatch,
                              getParticipants: widget.getParticipants,
                              addParticipants: widget.addParticipants,
                              deleteParticipant: widget.deleteParticipant,
                            ),
                          ),
                        );
                        if (changed == true && context.mounted) {
                          widget.onDataChanged?.call();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
