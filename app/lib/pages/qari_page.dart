import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class QariPage extends StatefulWidget {
  const QariPage({super.key});

  @override
  State<QariPage> createState() => _QariPageState();
}

class _QariPageState extends State<QariPage> {
  late final AudioPlayer _player;
  int? _playingIndex;
  bool _loading = false;

  final _qariList = const <_QariInfo>[
    _QariInfo(
      name: 'Mishary Al Afasy',
      origin: 'Kuwait',
      style: 'Murattal',
      sample: 'Al-Mulk',
      sampleUrl: 'https://download.quranicaudio.com/quran/mishaari_raashid_al_3afaasee/067.mp3',
      imageUrl: 'https://2.bp.blogspot.com/-RLU-DkUOWHA/ViKoDh2NjcI/AAAAAAAAFZY/hIybzxypiXQ/s1600/ALAFASY.png',
    ),
    _QariInfo(
      name: 'Abdurrahman As-Sudais',
      origin: 'Saudi Arabia',
      style: 'Murattal',
      sample: 'Ar-Rahman',
      sampleUrl: 'https://download.quranicaudio.com/quran/abdurrahmaan_as-sudays/055.mp3',
      imageUrl: 'https://hamariweb.com/profiles/images/profile/4976-314-7833.jpg',
    ),
    _QariInfo(
      name: 'Saad Al Ghamdi',
      origin: 'Saudi Arabia',
      style: 'Murattal',
      sample: 'Yasin',
      sampleUrl: 'https://download.quranicaudio.com/quran/sa3d_al-ghaamidi/complete/036.mp3',
      imageUrl: 'https://alchetron.com/cdn/saad-el-ghamidi-0fe1e2fa-d2c8-4ae5-876b-4d8b2247c81-resize-750.jpeg',
    ),
    _QariInfo(
      name: 'Maher Al Muaiqly',
      origin: 'Saudi Arabia',
      style: 'Murattal',
      sample: 'Al-Waqiah',
      sampleUrl: 'https://download.quranicaudio.com/quran/maher_almu3aiqly/year1440/056.mp3',
      imageUrl: 'https://www.naataudio.com/naatkhawanProfiles/maher_al_mueaqly_911536386452.jpg',
    ),
    _QariInfo(
      name: 'Ali Hajjaj Alsouasi',
      origin: 'Egypt',
      style: 'Murattal/Tahqiq',
      sample: 'Al-Baqarah',
      sampleUrl: 'https://download.quranicaudio.com/quran/ali_hajjaj_alsouasi/002.mp3',
      imageUrl: 'https://images.muslimandquran.com/frontend/images/Ali%20Hajjaj%20Alsouasi.png',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _player.onPlayerComplete.listen((_) {
      if (!mounted) return;
      setState(() {
        _playingIndex = null;
      });
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlay(int index) async {
    final qari = _qariList[index];
    if (_playingIndex == index) {
      await _player.stop();
      if (!mounted) return;
      setState(() => _playingIndex = null);
      return;
    }

    setState(() => _loading = true);
    try {
      await _player.stop();
      await _player.play(UrlSource(qari.sampleUrl));
      if (!mounted) return;
      setState(() {
        _playingIndex = index;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memutar sample ${qari.sample}')),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text('Qari Pilihan', style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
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
                    scheme.surfaceContainerHighest.withValues(alpha: 0.85),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: _qariList.length,
              itemBuilder: (context, index) {
                final qari = _qariList[index];
                final isPlaying = _playingIndex == index;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: GlassContainer(
                    padding: const EdgeInsets.all(14),
                    radius: 18,
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: scheme.primaryContainer,
                          backgroundImage: (qari.imageUrl != null && qari.imageUrl!.isNotEmpty)
                              ? NetworkImage(qari.imageUrl!)
                              : null,
                          child: (qari.imageUrl == null || qari.imageUrl!.isEmpty)
                              ? Text(
                                  qari.initials,
                                  style: textTheme.titleLarge?.copyWith(
                                    color: scheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w800,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(qari.name, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                              Text('${qari.origin} • ${qari.style}', style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                              Text('Sample: ${qari.sample}', style: textTheme.bodySmall?.copyWith(color: scheme.primary)),
                            ],
                          ),
                        ),
                        FilledButton.tonalIcon(
                          icon: _loading && isPlaying
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                              : Icon(isPlaying ? Icons.stop : Icons.play_arrow_rounded),
                          label: Text(isPlaying ? 'Stop' : 'Putar'),
                          onPressed: _loading ? null : () => _togglePlay(index),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _QariInfo {
  final String name;
  final String origin;
  final String style;
  final String sample;
  final String sampleUrl;
  final String? imageUrl;
  const _QariInfo({
    required this.name,
    required this.origin,
    required this.style,
    required this.sample,
    required this.sampleUrl,
    this.imageUrl,
  });

  String get initials {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }
}
