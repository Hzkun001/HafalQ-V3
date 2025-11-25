import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/quran_api_service.dart';
import '../models/surah.dart';
import 'surah_detail_page.dart';
import '../theme/app_theme.dart';

class QuranPage extends StatefulWidget {
  const QuranPage({super.key});

  @override
  State<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<QuranPage> {
  String _searchQuery = '';
  late Future<List<Surah>> _surahListFuture;
  Timer? _debounce;

  // Tambah controller
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _surahListFuture = QuranApiService().fetchSurahList();
    _searchController.addListener(() {
      // Supaya X muncul/hilang ketika user ketik/hapus manual
      setState(() {});
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      setState(() {
        _searchQuery = value;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text("Qur'an", style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
      ),
      body: Column(
        children: [
          // Search bar on top, persistent
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: GlassContainer(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              radius: 18,
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Cari nama surah atau arti...',
                  prefixIcon: Icon(Icons.search, color: scheme.onSurfaceVariant),
                  isDense: true,
                  border: InputBorder.none,
                  suffixIcon: (_searchController.text.isNotEmpty)
                      ? IconButton(
                          icon: Icon(Icons.close, color: scheme.onSurfaceVariant),
                          onPressed: () {
                            _searchController.clear();
                            _onSearchChanged('');
                          },
                          tooltip: 'Hapus pencarian',
                        )
                      : null,
                ),
                onChanged: _onSearchChanged,
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Surah>>(
              future: _surahListFuture,
              builder: (context, snapshot) {
                Widget child;
                if (snapshot.connectionState == ConnectionState.waiting) {
                  child = const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  child = const Center(child: Text('Gagal memuat surah', style: TextStyle(color: Colors.red)));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  child = const Center(child: Text('Tidak ada data surah'));
                } else {
                  final surahList = snapshot.data!;
                  final filteredList = _searchQuery.isEmpty
                      ? surahList
                      : surahList
                          .where((s) =>
                              s.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                              s.translation.toLowerCase().contains(_searchQuery.toLowerCase()))
                          .toList();
                  if (filteredList.isEmpty) {
                    child = const Center(
                      child: Text('Surah tidak ditemukan', style: TextStyle(color: Color(0xFF1ABC9C), fontSize: 18)),
                    );
                  } else {
                    child = ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: filteredList.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, thickness: 0.3, indent: 32, endIndent: 32),
                      itemBuilder: (context, index) {
                        final surah = filteredList[index];
                        return ListTile(
                          onTap: () async {
                            HapticFeedback.selectionClick();
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => const Center(child: CircularProgressIndicator()),
                            );
                            try {
                              final ayatList = await QuranApiService().fetchAyatList(surah.number);
                              if (!context.mounted) return;
                              Navigator.pop(context);
                              if (!context.mounted) return;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SurahDetailPage(
                                    surahNumber: surah.number,
                                    surahName: surah.name,
                                    translation: surah.translation,
                                    ayahCount: surah.ayahCount,
                                    ayatList: ayatList,
                                  ),
                                ),
                              );
                            } catch (e) {
                              if (context.mounted && Navigator.canPop(context)) {
                                Navigator.pop(context);
                              }
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Gagal memuat ayat: $e')),
                                );
                              }
                            }
                          },
                          leading: CircleAvatar(
                            backgroundColor: scheme.primaryContainer,
                            child: Text(
                              surah.number.toString(),
                              style: textTheme.labelLarge?.copyWith(color: scheme.onPrimaryContainer, fontWeight: FontWeight.w800),
                            ),
                          ),
                          title: Text(
                            surah.name,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Cinzel',
                              color: scheme.primary,
                            ),
                          ),
                          subtitle: Text(
                            surah.translation,
                            style: textTheme.bodyMedium?.copyWith(
                              fontFamily: 'Merriweather',
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer.withValues(alpha: 0.24),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${surah.ayahCount} ayat',
                              style: textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }
                }
                // Pakai AnimatedSwitcher untuk transisi smooth antar state
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: child,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
