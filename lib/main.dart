import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/ajustes_screen.dart';
import 'screens/buscar_screen.dart';
import 'screens/contactos_screen.dart';
import 'screens/incognito_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/recientes_screen.dart';
import 'services/device_services.dart';
import 'state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Color(0xFF0A1F44),
    statusBarIconBrightness: Brightness.light,
  ));
  darkMode.value = await DeviceServices.getBoolSetting('dark_mode');
  runApp(const GekoCallApp());
}

class GekoCallApp extends StatelessWidget {
  const GekoCallApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: darkMode,
      builder: (context, isDark, _) => MaterialApp(
        title: 'GekoCall',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
        home: const StartupGate(),
      ),
    );
  }
}

/// Decide qué mostrar al arrancar: onboarding (primera vez) o la app.
class StartupGate extends StatefulWidget {
  const StartupGate({super.key});

  @override
  State<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<StartupGate> {
  bool? done;

  @override
  void initState() {
    super.initState();
    DeviceServices.getBoolSetting('intro_seen').then((v) {
      if (mounted) setState(() => done = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (done == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A1F44),
        body: Center(
            child: CircularProgressIndicator(color: Color(0xFF1FA971))),
      );
    }
    if (done!) return const HomeShell();
    return OnboardingScreen(onDone: () {
      DeviceServices.markIntroSeen();
      setState(() => done = true);
    });
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  String? _incognitoApp;
  int _incognitoKey = 0;

  void _goTab(int i) {
    setState(() {
      _tab = i;
      if (i == 3) {
        // Al entrar en Incógnito desde la barra se muestra la vista principal.
        _incognitoApp = null;
        _incognitoKey++;
      }
    });
  }

  void _openIncognitoApp(String app) {
    setState(() {
      _tab = 3;
      _incognitoApp = app;
      _incognitoKey++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          RecientesScreen(active: _tab == 0, onGoSearch: () => _goTab(2)),
          ContactosScreen(active: _tab == 1),
          BuscarScreen(active: _tab == 2),
          IncognitoScreen(
            key: ValueKey('incog-$_incognitoKey'),
            active: _tab == 3,
            openApp: _incognitoApp,
          ),
          AjustesScreen(active: _tab == 4, onOpenApp: _openIncognitoApp),
        ],
      ),
      bottomNavigationBar: Container(
        height: 84,
        decoration: BoxDecoration(
          color: p.tabbar,
          border: Border(top: BorderSide(color: p.line)),
        ),
        child: Row(children: [
          _navItem(0, 'Recientes', Icons.schedule_rounded, p, dark),
          _navItem(1, 'Contactos', Icons.people_alt_rounded, p, dark),
          _centerItem(p),
          _navItem(3, 'Incógnito', Icons.visibility_off_rounded, p, dark),
          _navItem(4, 'Ajustes', Icons.settings_rounded, p, dark),
        ]),
      ),
    );
  }

  Widget _navItem(int index, String label, IconData icon, Palette p, bool dark) {
    final active = _tab == index;
    final color = active ? (dark ? Colors.white : GekoColors.navy) : p.muted;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _goTab(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 21, color: color),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 9.6,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .2,
                    color: color)),
            const SizedBox(height: 3),
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active ? GekoColors.blue : Colors.transparent),
            ),
          ],
        ),
      ),
    );
  }

  Widget _centerItem(Palette p) {
    final active = _tab == 2;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _goTab(2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Transform.translate(
              offset: const Offset(0, -16),
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF0A1F44), Color(0xFF1B4FD8)]),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x590A1F44),
                        blurRadius: 22,
                        offset: Offset(0, 10)),
                  ],
                  border: active ? Border.all(color: GekoColors.blue, width: 2) : null,
                ),
                child: const Icon(Icons.search_rounded, size: 23, color: Colors.white),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -12),
              child: Text('Buscar',
                  style: TextStyle(
                      fontSize: 9.6,
                      fontWeight: FontWeight.w800,
                      color: _tab == 2
                          ? (Theme.of(context).brightness == Brightness.dark
                              ? Colors.white
                              : GekoColors.navy)
                          : p.muted)),
            ),
          ],
        ),
      ),
    );
  }
}
