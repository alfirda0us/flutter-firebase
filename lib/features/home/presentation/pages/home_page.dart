import 'package:auth/core/theme/app_theme.dart';
import 'package:auth/features/auth/services/auth_service.dart';
import 'package:auth/features/home/presentation/widgets/home_dashboard.dart';
import 'package:auth/features/notes/presentation/pages/note_page.dart';
import 'package:auth/features/notes/services/note_service.dart';
import 'package:auth/features/profile/presentation/pages/profile_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Kerangka utama aplikasi setelah pengguna login dan terverifikasi.
///
/// Menyediakan navigasi adaptif ([NavigationBar] pada layar sempit dan
/// [NavigationRail] pada layar lebar) untuk berpindah antara tab Beranda,
/// Catatan, dan Profil sambil menjaga state setiap tab dengan [IndexedStack].
class HomePage extends StatefulWidget {
  /// Membuat [HomePage] untuk pengguna [user].
  const HomePage({
    super.key,
    required this.user,
    this.authService,
    this.noteService,
  });

  /// Data pengguna Firebase yang sedang aktif.
  final User user;

  /// Service autentikasi opsional (untuk diteruskan ke [ProfilePage]).
  final AuthService? authService;

  /// Service catatan Firestore opsional.
  final NoteService? noteService;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  late final NoteService _noteService;

  @override
  void initState() {
    super.initState();
    _noteService = widget.noteService ?? NoteService();
  }

  /// Mengubah tab aktif berdasarkan indeks destinasi yang dipilih.
  void _onTabSelected(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    final pages = [
      HomeDashboard(
        user: widget.user,
        noteService: _noteService,
        onNavigateToTab: _onTabSelected,
      ),
      NotePage(
        userId: widget.user.uid,
        noteService: _noteService,
      ),
      ProfilePage(
        user: widget.user,
        authService: widget.authService,
      ),
    ];

    final content = IndexedStack(
      index: _selectedIndex,
      children: pages,
    );

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: semantic.surfaceElevated,
                border: Border(
                  right: BorderSide(color: semantic.borderSubtle),
                ),
              ),
              child: NavigationRail(
                backgroundColor: Colors.transparent,
                selectedIndex: _selectedIndex,
                onDestinationSelected: _onTabSelected,
                labelType: NavigationRailLabelType.all,
                leading: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Theme.of(context).colorScheme.primaryContainer,
                    ),
                    child: Icon(
                      Icons.bolt_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                destinations: const [
                  NavigationRailDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: Text('Beranda'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.note_alt_outlined),
                    selectedIcon: Icon(Icons.note_alt_rounded),
                    label: Text('Catatan'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.person_outline_rounded),
                    selectedIcon: Icon(Icons.person_rounded),
                    label: Text('Profil'),
                  ),
                ],
              ),
            ),
            Expanded(child: content),
          ],
        ),
      );
    }

    return Scaffold(
      // IndexedStack menjaga state tiap halaman (mis. posisi scroll & pencarian) saat pindah tab.
      body: content,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: semantic.borderSubtle)),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _onTabSelected,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.note_alt_outlined),
              selectedIcon: Icon(Icons.note_alt_rounded),
              label: 'Catatan',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
