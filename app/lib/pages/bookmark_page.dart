import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/bookmark_service.dart';
import '../services/quran_api_service.dart';
import '../pages/surah_detail_page.dart';
import '../theme/app_theme.dart';

class BookmarkPage extends StatelessWidget {
  const BookmarkPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/bg_hafalq.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              color: scheme.surface.withValues(alpha: 0.82),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                AppBar(
                  title: Text(
                    'Bookmark',
                    style: textTheme.titleLarge?.copyWith(fontFamily: 'Merriweather', fontWeight: FontWeight.w800),
                  ),
                ),
                Expanded(
                  child: Consumer<BookmarkService>(
                    builder: (context, bookmarkService, child) {
                      final bookmarks = bookmarkService.bookmarks;
                      if (bookmarks.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.bookmark_border, size: 54, color: scheme.primary),
                              const SizedBox(height: 18),
                              Text(
                                'Belum ada bookmark ayat.',
                                style: textTheme.titleMedium?.copyWith(color: scheme.primary),
                              ),
                            ],
                          ),
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                        itemCount: bookmarks.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 4),
                        itemBuilder: (context, index) {
                          final bookmark = bookmarks[index];
                          final parts = bookmark.split(':');
                          final surah = parts.isNotEmpty ? parts[0] : '-';
                          final ayat = parts.length > 1 ? parts[1] : '-';
                          return Dismissible(
                            key: Key(bookmark),
                            background: Container(
                              decoration: BoxDecoration(
                                color: scheme.errorContainer,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.only(left: 24),
                              child: Icon(Icons.delete, color: scheme.onErrorContainer, size: 30),
                            ),
                            direction: DismissDirection.startToEnd,
                            onDismissed: (direction) {
                              bookmarkService.removeBookmark(bookmark);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Bookmark dihapus'),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            },
                            child: GlassContainer(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              radius: 18,
                              margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: scheme.primaryContainer,
                                  child: Icon(Icons.bookmark, color: scheme.onPrimaryContainer),
                                ),
                                title: Text(
                                  'Surah $surah : Ayat $ayat',
                                  style: textTheme.titleMedium?.copyWith(
                                    fontFamily: 'Cinzel',
                                    fontWeight: FontWeight.w800,
                                    color: scheme.primary,
                                  ),
                                ),
                                subtitle: Text(
                                  'Klik untuk detail atau geser ke kanan untuk hapus',
                                  style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                                ),
                                trailing: IconButton(
                                  icon: Icon(Icons.delete, color: scheme.error),
                                  tooltip: 'Hapus Bookmark',
                                  onPressed: () {
                                    bookmarkService.removeBookmark(bookmark);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Bookmark dihapus')),
                                    );
                                  },
                                ),
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) {
                                      return AlertDialog(
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                        title: Text(
                                          'Detail Bookmark',
                                          style: textTheme.titleLarge?.copyWith(
                                            fontFamily: 'Merriweather',
                                            color: scheme.primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        content: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text('Surah: $surah', style: const TextStyle(fontFamily: 'Merriweather', fontWeight: FontWeight.bold)),
                                            Text('Ayat: $ayat', style: const TextStyle(fontFamily: 'Merriweather', fontWeight: FontWeight.bold)),
                                            const SizedBox(height: 12),
                                            Text('Bookmark: $bookmark', style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                                          ],
                                        ),
                                        actions: [
                                          TextButton(
                                            child: Text('Tutup', style: textTheme.bodyMedium?.copyWith(color: scheme.primary)),
                                            onPressed: () => Navigator.pop(context),
                                          ),
                                          FilledButton.icon(
                                            icon: const Icon(Icons.menu_book, size: 20),
                                            label: const Text('Pergi ke Surah'),
                                            onPressed: () async {
                                              Navigator.pop(context); // Tutup dialog
                                              if (!context.mounted) return;
                                              showDialog(
                                                context: context,
                                                barrierDismissible: false,
                                                builder: (ctx) => const Center(child: CircularProgressIndicator()),
                                              );
                                              try {
                                                final surahNumber = int.tryParse(surah) ?? 1;
                                                final ayatNumber = int.tryParse(ayat) ?? 1;
                                                final surahList = await QuranApiService().fetchSurahList();
                                                final surahObj = surahList.firstWhere((s) => s.number == surahNumber);
                                                final ayatList = await QuranApiService().fetchAyatList(surahNumber);
                                                if (!context.mounted) return;
                                                Navigator.pop(context); // tutup loading
                                                if (!context.mounted) return;
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) => SurahDetailPage(
                                                      surahNumber: surahObj.number,
                                                      surahName: surahObj.name,
                                                      translation: surahObj.translation,
                                                      ayahCount: surahObj.ayahCount,
                                                      ayatList: ayatList,
                                                      scrollToAyat: ayatNumber, // tambahkan param ini
                                                    ),
                                                  ),
                                                );
                                              } catch (e) {
                                                if (context.mounted && Navigator.canPop(context)) {
                                                  Navigator.pop(context);
                                                }
                                                if (context.mounted) {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(content: Text('Gagal membuka surah: $e')),
                                                  );
                                                }
                                              }
                                            },
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      );
                    },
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
