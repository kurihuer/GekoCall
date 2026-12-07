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

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Color(0xFF0A1F44),
    statusBarIconBrightness: Brightness.light,
  ));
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

/// Introducción que se muestra UNA SOLA VEZ (primera apertura).
class _IntroOverlay extends StatelessWidget {
  final VoidCallback onClose;
  const _IntroOverlay({required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(.55),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(30),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(24)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
                color: const Color(0xFF1FA971),
                borderRadius: BorderRadius.circular(18)),
            child:
                const Icon(Icons.phone_rounded, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 14),
          const Text('GekoCall',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          const Text(
              'Tu directorio real en “Mi teléfono”.\nLlamadas, SMS y WhatsApp con un toque.\nBúsqueda en redes e Incógnito.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 12.5, height: 1.7, color: Color(0xFF6C7C95))),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: onClose,
            child: Container(
              width: double.infinity,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: GekoColors.navy,
                  borderRadius: BorderRadius.circular(14)),
              child: const Text('Entendido',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Colors.white)),
            ),
          ),
        ]),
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
  bool _showIntro = false;

  @override
  void initState() {
    super.initState();
    DeviceServices.shouldShowIntro().then((v) {
      if (mounted && v) setState(() => _showIntro = true);
    });
  }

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
    return Stack(children: [
      Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          RecientesScreen(onGoSearch: () => _goTab(2)),
          const ContactosScreen(),
          const BuscarScreen(),
          IncognitoScreen(
            key: ValueKey('incog-$_incognitoKey'),
            openApp: _incognitoApp,
          ),
          AjustesScreen(onOpenApp: _openIncognitoApp),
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
      ),
      if (_showIntro)
        Positioned.fill(
          child: _IntroOverlay(onClose: () {
            setState(() => _showIntro = false);
            DeviceServices.markIntroSeen();
          }),
        ),
    ]);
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
