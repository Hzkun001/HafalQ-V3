import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class HafalanPage extends StatefulWidget {
  const HafalanPage({super.key});

  @override
  State<HafalanPage> createState() => _HafalanPageState();
}

class _HafalanPageState extends State<HafalanPage> {
  final List<_HafalanItem> _items = [
    _HafalanItem(
      surah: 'Al-Mulk',
      range: 'Ayat 1-15',
      juz: '29',
      targetAyat: 15,
      progress: 0.68,
      stage: HafalanStage.hafalanBaru,
      nextReview: "Ba'da Isya",
      lastReview: 'Pagi ini 06:30',
      note: 'Ulangi ayat 8-10, makhraj qaf masih tertukar.',
    ),
    _HafalanItem(
      surah: 'Ar-Rahman',
      range: 'Ayat 1-45',
      juz: '27',
      targetAyat: 45,
      progress: 0.82,
      stage: HafalanStage.murojaah,
      nextReview: 'Besok 05:00',
      lastReview: 'Kemarin 20:15',
      note: 'Perjelas waqaf di ayat 13 dan 30 sebelum setoran.',
    ),
    _HafalanItem(
      surah: 'An-Naba',
      range: 'Ayat 1-20',
      juz: '30',
      targetAyat: 20,
      progress: 0.46,
      stage: HafalanStage.setoran,
      nextReview: 'Sabtu dengan ustadz',
      lastReview: '2 hari lalu',
      note: 'Latihan nafas panjang di ayat 10-15.',
    ),
    _HafalanItem(
      surah: 'Al-Kahf',
      range: 'Ayat 1-20',
      juz: '15',
      targetAyat: 20,
      progress: 1.0,
      stage: HafalanStage.murojaah,
      nextReview: 'Jumat rutin',
      lastReview: 'Jumat lalu',
      note: 'Pertahankan ritme murajaah mingguan.',
    ),
  ];

  Set<String> _selectedFilter = const {'Semua'};

  List<_HafalanItem> get _filteredItems {
    final filter = _selectedFilter.first;
    if (filter == 'Semua') return _items;
    return _items.where((item) => item.filterLabel == filter).toList();
  }

  int get _completedCount => _items.where((i) => i.progress >= 0.98).length;

  double get _averageProgress {
    if (_items.isEmpty) return 0;
    final total = _items.fold<double>(0, (sum, item) => sum + item.progress);
    return total / _items.length;
  }

  int get _totalAyat => _items.fold<int>(0, (sum, item) => sum + item.targetAyat);

  void _markSession(_HafalanItem item) {
    final now = TimeOfDay.now();
    final formatted = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    setState(() {
      item.progress = (item.progress + 0.08).clamp(0.0, 1.0);
      item.lastReview = 'Hari ini $formatted';
      if (item.progress >= 0.98 && item.stage == HafalanStage.hafalanBaru) {
        item.stage = HafalanStage.murojaah;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sesi murajaah ${item.surah} dicatat')),
    );
  }

  void _openProgressSheet(_HafalanItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        double tempProgress = item.progress;
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.of(context).viewInsets.bottom + 16),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return GlassContainer(
                padding: const EdgeInsets.all(16),
                radius: 18,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Perbarui progres',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                          tooltip: 'Tutup',
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item.surah} • ${item.range}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 12),
                    Slider(
                      value: tempProgress,
                      min: 0,
                      max: 1,
                      divisions: 20,
                      label: '${(tempProgress * 100).round()}%',
                      activeColor: Theme.of(context).colorScheme.primary,
                      onChanged: (value) => setModalState(() => tempProgress = value),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Progres: ${(tempProgress * 100).toStringAsFixed(0)}%',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          item.range,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          icon: const Icon(Icons.restart_alt_rounded),
                          label: const Text('Reset 0%'),
                          onPressed: () => setModalState(() => tempProgress = 0),
                        ),
                        const SizedBox(width: 10),
                        FilledButton.icon(
                          icon: const Icon(Icons.check),
                          label: const Text('Simpan progres'),
                          onPressed: () {
                            setState(() => item.progress = tempProgress);
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Progres ${item.surah} diperbarui')),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showSummarySheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: GlassContainer(
            padding: const EdgeInsets.all(16),
            radius: 18,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ringkasan hafalan', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: 'Selesai',
                        value: '$_completedCount',
                        subtitle: 'Target tembus',
                        color: scheme.primaryContainer,
                        icon: Icons.emoji_events_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        title: 'Rata-rata',
                        value: '${(_averageProgress * 100).toStringAsFixed(0)}%',
                        subtitle: 'Stabilkan progres',
                        color: scheme.tertiaryContainer,
                        icon: Icons.speed_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _items
                      .map(
                        (i) => Chip(
                          avatar: const Icon(Icons.menu_book_rounded, size: 18),
                          label: Text('${i.surah} • ${(i.progress * 100).toStringAsFixed(0)}%'),
                          backgroundColor: scheme.surfaceContainerHighest,
                        ),
                      )
                      .toList(),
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
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final filtered = _filteredItems;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text('Rencana Hafalan', style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            icon: const Icon(Icons.checklist_rtl_outlined),
            tooltip: 'Ringkasan hafalan',
            onPressed: _showSummarySheet,
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                scheme.surface.withValues(alpha: 0.06),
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
                    scheme.surface.withValues(alpha: 0.9),
                    scheme.surfaceContainerHighest.withValues(alpha: 0.88),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(scheme, textTheme),
                  const SizedBox(height: 14),
                  _buildFilter(scheme, textTheme),
                  const SizedBox(height: 16),
                  Text(
                    'Daftar Hafalan',
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  if (filtered.isEmpty)
                    GlassContainer(
                      padding: const EdgeInsets.all(18),
                      radius: 18,
                      child: Row(
                        children: [
                          Icon(Icons.self_improvement, color: scheme.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Belum ada hafalan pada kategori ini. Tambah target baru atau ubah filter.',
                              style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) => _HafalanCard(
                        item: filtered[index],
                        onUpdate: () => _openProgressSheet(filtered[index]),
                        onMarkSession: () => _markSession(filtered[index]),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilter(ColorScheme scheme, TextTheme textTheme) {
    return GlassContainer(
      padding: const EdgeInsets.all(14),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Filter hafalan', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              Text(
                '${_filteredItems.length} target',
                style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Semua', icon: Icon(Icons.all_inclusive), label: Text('Semua')),
              ButtonSegment(value: 'Hafalan', icon: Icon(Icons.brightness_auto_outlined), label: Text('Hafalan')),
              ButtonSegment(value: 'Murajaah', icon: Icon(Icons.repeat_rounded), label: Text('Murajaah')),
              ButtonSegment(value: 'Setoran', icon: Icon(Icons.library_music_outlined), label: Text('Setoran')),
            ],
            selected: _selectedFilter,
            onSelectionChanged: (selected) => setState(() => _selectedFilter = selected),
            showSelectedIcon: false,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(ColorScheme scheme, TextTheme textTheme) {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.self_improvement_outlined, color: scheme.onPrimaryContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Fokus pekan ini', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(
                      'Jaga ritme, perbanyak murojaah singkat sebelum setoran.',
                      style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 380;
              final cardWidth = isCompact
                  ? (constraints.maxWidth - 10) / 2
                  : (constraints.maxWidth - 20) / 3;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: _StatCard(
                      title: 'Total ayat',
                      value: _totalAyat.toString(),
                      subtitle: 'Target aktif',
                      color: scheme.primaryContainer,
                      icon: Icons.menu_book_rounded,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _StatCard(
                      title: 'Selesai',
                      value: '$_completedCount',
                      subtitle: 'Siap setor',
                      color: scheme.secondaryContainer,
                      icon: Icons.workspace_premium_outlined,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _StatCard(
                      title: 'Rata-rata',
                      value: '${(_averageProgress * 100).toStringAsFixed(0)}%',
                      subtitle: 'Konsistensi',
                      color: scheme.tertiaryContainer,
                      icon: Icons.show_chart_rounded,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HafalanCard extends StatelessWidget {
  final _HafalanItem item;
  final VoidCallback onUpdate;
  final VoidCallback onMarkSession;

  const _HafalanCard({
    required this.item,
    required this.onUpdate,
    required this.onMarkSession,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final style = _styleForStage(item.stage, scheme);

    return GlassContainer(
      padding: const EdgeInsets.all(14),
      radius: 18,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: style.color.withValues(alpha: 0.2),
                foregroundColor: style.color,
                radius: 24,
                child: Text(
                  item.surah.substring(0, 1),
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.surah, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text('${item.range} • Juz ${item.juz}', style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: style.color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: style.color.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    Icon(style.icon, size: 18, color: style.color),
                    const SizedBox(width: 6),
                    Text(
                      style.label,
                      style: textTheme.labelMedium?.copyWith(color: style.color, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            item.note,
            style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: item.progress,
              minHeight: 10,
              backgroundColor: scheme.surfaceContainerHighest,
              color: style.color,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${(item.progress * 100).toStringAsFixed(0)}% tercapai',
                style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: scheme.onSurface),
              ),
              Text(
                'Target ${item.range}',
                style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.refresh_rounded, size: 18, color: scheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Terakhir: ${item.lastReview}',
                  style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.schedule_rounded, size: 18, color: scheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Text(
                'Next: ${item.nextReview}',
                style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.edit_note_outlined),
                  label: const Text('Update progres'),
                  onPressed: onUpdate,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.tonalIcon(
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Catat sesi'),
                  onPressed: onMarkSession,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return GlassContainer(
      padding: const EdgeInsets.all(12),
      radius: 14,
      color: color.withValues(alpha: 0.65),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: scheme.onPrimaryContainer, size: 18),
              const SizedBox(width: 6),
              Text(
                title,
                style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: scheme.onPrimaryContainer),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, color: scheme.onPrimaryContainer),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: textTheme.bodySmall?.copyWith(color: scheme.onPrimaryContainer.withValues(alpha: 0.8)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

enum HafalanStage { hafalanBaru, murojaah, setoran }

class _HafalanItem {
  final String surah;
  final String range;
  final String juz;
  final int targetAyat;
  final String nextReview;
  double progress;
  HafalanStage stage;
  String lastReview;
  String note;

  _HafalanItem({
    required this.surah,
    required this.range,
    required this.juz,
    required this.targetAyat,
    required this.progress,
    required this.stage,
    required this.nextReview,
    required this.lastReview,
    required this.note,
  });

  String get filterLabel {
    switch (stage) {
      case HafalanStage.hafalanBaru:
        return 'Hafalan';
      case HafalanStage.murojaah:
        return 'Murajaah';
      case HafalanStage.setoran:
        return 'Setoran';
    }
  }
}

class _StageStyle {
  final String label;
  final Color color;
  final IconData icon;

  const _StageStyle({
    required this.label,
    required this.color,
    required this.icon,
  });
}

_StageStyle _styleForStage(HafalanStage stage, ColorScheme scheme) {
  switch (stage) {
    case HafalanStage.hafalanBaru:
      return _StageStyle(
        label: 'Hafalan',
        color: scheme.primary,
        icon: Icons.brightness_auto_outlined,
      );
    case HafalanStage.murojaah:
      return _StageStyle(
        label: 'Murajaah',
        color: scheme.secondary,
        icon: Icons.repeat_rounded,
      );
    case HafalanStage.setoran:
      return _StageStyle(
        label: 'Setoran',
        color: scheme.tertiary,
        icon: Icons.library_music_outlined,
      );
  }
}
