import 'package:blobatar_flutter/blobatar_flutter.dart';
import 'package:material_ui/material_ui.dart';
import '../core/theme.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import 'attendance_tab.dart';
import 'login_screen.dart';
import 'settings_dialog.dart';
import 'workspace_tab.dart';

class HomeShell extends StatefulWidget {
  final AuthUser? initialUser;

  const HomeShell({super.key, this.initialUser});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;
  final _auth = AuthService();
  AuthUser? _user;

  final List<Widget> _tabs = const [
    AttendanceTab(),
    WorkspaceTab(),
  ];

  @override
  void initState() {
    super.initState();
    _user = widget.initialUser;
    if (_user == null) {
      _loadUser();
    }
  }

  Future<void> _loadUser() async {
    final sessionUser = await _auth.getSession();
    if (mounted && sessionUser != null) {
      setState(() => _user = sessionUser);
    }
  }

  String get _avatarSeed =>
      (_user != null && _user!.id.trim().isNotEmpty)
          ? _user!.id.trim()
          : 'worktracker';

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Estás seguro de que deseas salir?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentDanger,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Salir'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await _auth.logout();
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    }
  }

  void _showAccountSheet() {
    final isAdmin = _user?.isAdmin ?? false;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Blobatar(
                  name: _avatarSeed,
                  size: 84,
                  backdrop: BlobatarBackdrop.squircle,
                  animate: BlobatarAnimate.always,
                  semanticLabel: 'Tu avatar Blobatar',
                ),
                const SizedBox(height: 12),
                Text(
                  isAdmin ? 'Administrador' : 'Mi cuenta',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark,
                  ),
                ),
                if (_user != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'ID: ${_user!.id.substring(0, _user!.id.length > 8 ? 8 : _user!.id.length)}…',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  leading: const Icon(Icons.dns_outlined,
                      color: AppTheme.primaryGreen),
                  title: const Text('Servidor de conexión'),
                  subtitle: const Text('Configurar URL de API y Origin'),
                  onTap: () {
                    Navigator.pop(ctx);
                    SettingsDialog.show(context);
                  },
                ),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  leading: const Icon(Icons.logout,
                      color: AppTheme.accentDanger),
                  title: const Text(
                    'Cerrar sesión',
                    style: TextStyle(color: AppTheme.accentDanger),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _logout();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFEDF5F0),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('🌱', style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(width: 8),
            const Text(
              'WORK TRACKER',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: AppTheme.primaryGreen,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: AppTheme.textMuted),
            tooltip: 'Configuración',
            onPressed: () => SettingsDialog.show(context),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12, left: 4),
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: _showAccountSheet,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFD5E2DA)),
                ),
                child: Blobatar(
                  name: _avatarSeed,
                  size: 32,
                  backdrop: BlobatarBackdrop.circle,
                  animate: BlobatarAnimate.hover,
                  semanticLabel: 'Avatar de usuario',
                ),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _tabs,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        indicatorColor: const Color(0xFFDFF3E7),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer, color: AppTheme.primaryGreen),
            label: 'Mi Jornada',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_box_outlined),
            selectedIcon: Icon(Icons.check_box, color: AppTheme.primaryGreen),
            label: 'Espacio',
          ),
        ],
      ),
    );
  }
}
