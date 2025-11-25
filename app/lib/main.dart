import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/bookmark_service.dart';
import 'services/theme_service.dart';
import 'services/sholat_schedule_service.dart';
import 'services/user_provider.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'pages/quran_page.dart';
import 'pages/bookmark_page.dart';
import 'pages/settings_page.dart';
import 'pages/login_page.dart';
import 'pages/qari_page.dart';
import 'pages/hafalan_page.dart';
import 'pages/kiblat_page.dart';
// Import widget lain jika perlu
import 'widgets/hijri_calendar_card.dart';
import 'widgets/islamic_quote_card.dart';
import 'widgets/greeting_header.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BookmarkService()),
        ChangeNotifierProvider(create: (_) => ThemeService()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => AuthService()),
      ],
      child: const HafalQApp(),
    ),
  );
}

class HafalQApp extends StatelessWidget {
  const HafalQApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeService>(
      builder: (context, themeService, _) {
        final theme = themeService.isDarkMode ? AppTheme.darkTheme : AppTheme.lightTheme;
        return AnimatedTheme(
          data: theme,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeService.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: const SplashScreen(),
          ),
        );
      },
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double _opacity = 1.0;
  bool _imageCached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_imageCached) {
      precacheImage(const AssetImage('assets/bg_hafalq.png'), context);
      _imageCached = true;
    }
  }

  @override
  void initState() {
    super.initState();
    _startSplash();
  }

  Future<void> _startSplash() async {
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {
      _opacity = 0.0;
    });
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    final auth = context.read<AuthService>();
    await auth.ensureInitialized();
    if (!mounted) return;
    final next = auth.isLoggedIn ? const MainNavigation() : const LoginPage();
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => next));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: AnimatedOpacity(
        opacity: _opacity,
        duration: const Duration(milliseconds: 700),
        child: const SizedBox.expand(
          child: Image(
            image: AssetImage('assets/splash.png'),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = [
    HomePage(),
    QuranPage(),
    BookmarkPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          // Background dengan glass overlay
          Positioned.fill(
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                Theme.of(context).colorScheme.surface.withValues(alpha: 0.08),
                BlendMode.srcATop,
              ),
              child: const Image(
                image: AssetImage('assets/bg_hafalq.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Theme.of(context).colorScheme.surface.withValues(alpha: 0.85),
                    Theme.of(context).colorScheme.surface.withValues(alpha: 0.90),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: IndexedStack(
              index: _selectedIndex,
              children: _pages,
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) => setState(() => _selectedIndex = index),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda'),
                NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: "Qur'an"),
                NavigationDestination(icon: Icon(Icons.bookmark_border), selectedIcon: Icon(Icons.bookmark), label: 'Bookmark'),
                NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Pengaturan'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _loadingSholat = true;
  dynamic _sholatSchedule; // Kalau ada model SholatSchedule, bisa pakai tipe itu
  String _sholatError = '';
  String _cityName = '';

  @override
  void initState() {
    super.initState();
    _fetchSholatScheduleWithLocation();
  }

  Future<void> _fetchSholatScheduleWithLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (!mounted) return;
          setState(() {
            _loadingSholat = false;
            _sholatError = 'Izin lokasi ditolak oleh pengguna';
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        setState(() {
          _loadingSholat = false;
          _sholatError = 'Izin lokasi permanen ditolak. Aktifkan secara manual di pengaturan.';
        });
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      String city = placemarks.isNotEmpty ? placemarks[0].locality ?? '' : '';

      final result = await SholatScheduleService.fetchFromLocation(
        latitude: position.latitude,
        longitude: position.longitude,
      );

      if (!mounted) return;
      setState(() {
        _sholatSchedule = result;
        _loadingSholat = false;
        _sholatError = result == null ? 'Gagal memuat jadwal sholat' : '';
        _cityName = city;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingSholat = false;
        _sholatError = 'Gagal mendapatkan lokasi: $e';
      });
    }
}

  @override
  Widget build(BuildContext context) {
    final isSmall = MediaQuery.of(context).size.width < 400;
    final gridAspect = isSmall ? 1.2 : 1.5;
    final username = Provider.of<UserProvider>(context).username;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/bg_hafalq.png',
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(isSmall ? 14 : 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 6),
                        GreetingHeader(
                          username: username,
                          city: _cityName,
                          isSmall: isSmall,
                        ),
                        const SizedBox(height: 10),
                        GlassContainer(
                          padding: EdgeInsets.all(isSmall ? 12 : 18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.access_time_rounded, color: Theme.of(context).colorScheme.primary, size: isSmall ? 18 : 22),
                                  SizedBox(width: isSmall ? 6 : 10),
                                  Text(
                                    "Jadwal Sholat Hari Ini",
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                              SizedBox(height: isSmall ? 8 : 12),
                              if (_loadingSholat)
                                const Center(child: Padding(padding: EdgeInsets.symmetric(vertical: 12), child: CircularProgressIndicator()))
                              else if (_sholatSchedule != null)
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      _SholatTime(label: "Subuh", time: _sholatSchedule!.subuh),
                                      const SizedBox(width: 10),
                                      _SholatTime(label: "Dzuhur", time: _sholatSchedule!.dzuhur),
                                      const SizedBox(width: 10),
                                      _SholatTime(label: "Ashar", time: _sholatSchedule!.ashar),
                                      const SizedBox(width: 10),
                                      _SholatTime(label: "Maghrib", time: _sholatSchedule!.maghrib),
                                      const SizedBox(width: 10),
                                      _SholatTime(label: "Isya", time: _sholatSchedule!.isya),
                                    ],
                                  ),
                                )
                              else
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  child: Center(
                                    child: Text(
                                      _sholatError,
                                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        SizedBox(height: isSmall ? 14 : 20),
                        SizedBox(
                          height: isSmall ? 52 : 64,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              _InfoBanner(
                                icon: Icons.info_outline,
                                text: "Jumat: Perbanyak shalawat dan baca Al Kahfi!",
                                color: Theme.of(context).colorScheme.primaryContainer,
                                textColor: Theme.of(context).colorScheme.onPrimaryContainer,
                              ),
                              SizedBox(width: isSmall ? 10 : 14),
                              _InfoBanner(
                                icon: Icons.star,
                                text: "Baca Qur'an setiap hari, raih pahala selamanya!",
                                color: Theme.of(context).colorScheme.secondaryContainer,
                                textColor: Theme.of(context).colorScheme.onSecondaryContainer,
                              ),
                              SizedBox(width: isSmall ? 10 : 14),
                              _InfoBanner(
                                icon: Icons.message_sharp,
                                text: "Hafalan itu bukan perlombaan, tapi perjalanan.",
                                color: Theme.of(context).colorScheme.tertiaryContainer,
                                textColor: Theme.of(context).colorScheme.onTertiaryContainer,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: isSmall ? 18 : 26),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: isSmall ? 12 : 16,
                          crossAxisSpacing: isSmall ? 12 : 16,
                          childAspectRatio: gridAspect,
                          children: const [
                            _MenuIcon(icon: Icons.menu_book, label: "Al-Qur'an"),
                            _MenuIcon(icon: Icons.headphones, label: "Qari"),
                            _MenuIcon(icon: Icons.memory, label: "Hafalan"),
                            _MenuIcon(icon: Icons.explore, label: "Kiblat"),
                          ],
                        ),
                        SizedBox(height: isSmall ? 26 : 30),
                        const HijriCalendarCard(),
                        const IslamicQuoteCard(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuIcon extends StatefulWidget {
  final IconData icon;
  final String label;

  const _MenuIcon({
    required this.icon,
    required this.label,
  });

  @override
  State<_MenuIcon> createState() => _MenuIconState();
}

class _MenuIconState extends State<_MenuIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap(BuildContext context) {
    switch (widget.label) {
      case "Al-Qur'an":
        Navigator.push(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 500),
            pageBuilder: (context, animation, secondaryAnimation) {
              return FadeTransition(
                opacity: animation,
                child: const QuranPage(),
              );
            },
          ),
        );
        break;
      case "Qari":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const QariPage()),
        );
        break;
      case "Hafalan":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HafalanPage()),
        );
        break;
      case "Kiblat":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const KiblatPage()),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSmall = MediaQuery.of(context).size.width < 400;
    
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isPressed = true);
        _controller.forward();
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        _controller.reverse();
        _handleTap(context);
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
        _controller.reverse();
      },
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).colorScheme.shadow.withValues(alpha: _isPressed ? 0.12 : 0.08),
                blurRadius: _isPressed ? 6 : 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Hero(
                tag: 'icon_${widget.label}',
                child: Icon(
                  widget.icon,
                  color: Theme.of(context).colorScheme.primary,
                  size: isSmall ? 28 : 36,
                ),
              ),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 150),
                style: TextStyle(
                  fontFamily: 'Cinzel',
                  fontSize: isSmall ? 12 : 14,
                  fontWeight: FontWeight.w700,
                  color: _isPressed 
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                child: Text(widget.label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoBanner extends StatefulWidget {
  final IconData icon;
  final String text;
  final Color color;
  final Color textColor;

  const _InfoBanner({
    required this.icon,
    required this.text,
    required this.color,
    required this.textColor,
  });

  @override
  State<_InfoBanner> createState() => _InfoBannerState();
}

class _InfoBannerState extends State<_InfoBanner> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSmall = MediaQuery.of(context).size.width < 400;
    
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isPressed = true);
        _controller.forward();
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        _controller.reverse();
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
        _controller.reverse();
      },
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: GlassContainer(
              width: isSmall ? 230 : 280,
              padding: EdgeInsets.symmetric(
                horizontal: isSmall ? 14 : 18,
                vertical: isSmall ? 10 : 12,
              ),
              color: widget.color.withValues(alpha: 0.75),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  AnimatedScale(
                    duration: const Duration(milliseconds: 150),
                    scale: _isPressed ? 0.9 : 1.0,
                    child: Icon(
                      widget.icon,
                      color: widget.textColor,
                      size: isSmall ? 16 : 20,
                    ),
                  ),
                  SizedBox(width: isSmall ? 8 : 10),
                  Flexible(
                    child: Text(
                      widget.text,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: widget.textColor,
                          ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }
}

class _SholatTime extends StatefulWidget {
  final String label;
  final String time;

  const _SholatTime({
    required this.label,
    required this.time,
  });

  @override
  State<_SholatTime> createState() => _SholatTimeState();
}

class _SholatTimeState extends State<_SholatTime> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSmall = MediaQuery.of(context).size.width < 400;
    
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isPressed = true);
        _controller.forward();
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        _controller.reverse();
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
        _controller.reverse();
      },
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: GlassContainer(
          padding: EdgeInsets.symmetric(
            horizontal: isSmall ? 12 : 16,
            vertical: isSmall ? 10 : 14,
          ),
          color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.85),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                widget.label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              SizedBox(height: isSmall ? 4 : 6),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 150),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: _isPressed
                          ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.8)
                          : Theme.of(context).colorScheme.primary,
                    ) ??
                    const TextStyle(),
                child: Text(widget.time),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
