import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> allSurah = [];
  List<dynamic> filteredSurah = [];

  @override
  void initState() {
    super.initState();
    loadSurahData();
  }

  // Load data surah dari assets JSON
  Future<void> loadSurahData() async {
    final String response = await rootBundle.loadString('assets/surah.json');
    final List<dynamic> data = json.decode(response);

    setState(() {
      allSurah = data;
      filteredSurah = data;
    });
  }

  // Pencarian surah
  void _searchSurah(String query) {
    setState(() {
      filteredSurah = allSurah.where((surah) {
        final name = surah['name'].toString().toLowerCase();
        final arabic = surah['arabic'].toString().toLowerCase();
        return name.contains(query.toLowerCase()) ||
            arabic.contains(query.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isSmall = MediaQuery.of(context).size.width < 400;

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          Positioned.fill(
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                scheme.surface.withValues(alpha: 0.1),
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
                  colors: [
                    scheme.surface.withValues(alpha: 0.9),
                    scheme.surfaceContainerHighest.withValues(alpha: 0.85),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 12),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: isSmall ? 14 : 18),
                  child: Row(
                    children: [
                      Expanded(
                        child: GlassContainer(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          radius: 16,
                          child: TextField(
                            onChanged: _searchSurah,
                            decoration: const InputDecoration(
                              hintText: 'Cari surah...',
                              prefixIcon: Icon(Icons.search),
                              isDense: true,
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/logo_hafalq.png',
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: isSmall ? 14 : 18),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Surah',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: scheme.onSurface,
                            ),
                      ),
                      FilledButton.icon(
                        icon: const Icon(Icons.filter_alt_outlined),
                        onPressed: () {},
                        label: const Text('Filter'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: filteredSurah.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.builder(
                          padding: EdgeInsets.symmetric(horizontal: isSmall ? 14 : 18, vertical: 8),
                          itemCount: filteredSurah.length,
                          itemBuilder: (context, index) {
                            final surah = filteredSurah[index];
                            return SurahCard(
                              number: surah['number'],
                              name: surah['name'],
                              arabic: surah['arabic'],
                              place: surah['place'],
                              ayahs: surah['ayahs'],
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: NavigationBar(
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
                NavigationDestination(icon: Icon(Icons.book_outlined), selectedIcon: Icon(Icons.book), label: 'Hafalan'),
                NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'Favorit'),
                NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Pengaturan'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Card untuk menampilkan 1 surah
class SurahCard extends StatelessWidget {
  final int number;
  final String name;
  final String arabic;
  final String place;
  final int ayahs;

  const SurahCard({
    super.key,
    required this.number,
    required this.name,
    required this.arabic,
    required this.place,
    required this.ayahs,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      radius: 16,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          foregroundColor: scheme.onPrimaryContainer,
          child: Text(
            number.toString(),
            style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                name,
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              arabic,
              style: textTheme.titleLarge?.copyWith(
                fontFamily: 'QuranFont',
                fontSize: 22,
                color: scheme.primary,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.right,
            ),
          ],
        ),
        subtitle: Text(
          '$place | $ayahs Ayat',
          style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        onTap: () {},
      ),
    );
  }
}
