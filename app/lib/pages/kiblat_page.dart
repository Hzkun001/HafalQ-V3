import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_compass/flutter_compass.dart';
import '../theme/app_theme.dart';

class KiblatPage extends StatefulWidget {
  const KiblatPage({super.key});

  @override
  State<KiblatPage> createState() => _KiblatPageState();
}

class _KiblatPageState extends State<KiblatPage> {
  bool _loading = true;
  String _error = '';
  double? _bearing;
  double? _distanceKm;
  Position? _position;
  double? _heading;
  bool _compassAvailable = true;
  StreamSubscription<CompassEvent>? _compassSub;

  @override
  void initState() {
    super.initState();
    _startCompass();
    _loadDirection();
  }

  @override
  void dispose() {
    _compassSub?.cancel();
    super.dispose();
  }

  void _startCompass() {
    _compassSub?.cancel();
    _compassSub = FlutterCompass.events?.listen((event) {
      final heading = event.heading;
      if (!mounted) return;
      if (heading == null || heading.isNaN || heading < 0) {
        setState(() {
          _compassAvailable = false;
          _heading = null;
        });
      } else {
        setState(() {
          _compassAvailable = true;
          _heading = heading;
        });
      }
    });
  }

  Future<void> _loadDirection() async {
    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Izin lokasi ditolak. Aktifkan untuk menghitung arah kiblat.');
        }
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception('Izin lokasi permanen ditolak. Buka pengaturan dan aktifkan akses lokasi.');
      }

      final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      final bearing = _calculateQiblaBearing(position.latitude, position.longitude);
      final distanceMeters = Geolocator.distanceBetween(position.latitude, position.longitude, 21.4225, 39.8262);

      if (!mounted) return;
      setState(() {
        _position = position;
        _bearing = bearing;
        _distanceKm = distanceMeters / 1000;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  double _calculateQiblaBearing(double lat, double lon) {
    const kaabaLat = 21.4225;
    const kaabaLon = 39.8262;
    final lat1 = lat * math.pi / 180;
    final lat2 = kaabaLat * math.pi / 180;
    final deltaLon = (kaabaLon - lon) * math.pi / 180;
    final y = math.sin(deltaLon) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) - math.sin(lat1) * math.cos(lat2) * math.cos(deltaLon);
    final brng = math.atan2(y, x);
    final brngDeg = (brng * 180 / math.pi + 360) % 360;
    return brngDeg;
  }

  String _directionLabel(double bearing) {
    const labels = ['Utara', 'Timur Laut', 'Timur', 'Tenggara', 'Selatan', 'Barat Daya', 'Barat', 'Barat Laut'];
    final idx = ((bearing + 22.5) % 360 / 45).floor();
    return labels[idx];
  }

  double? _turnOffset() {
    if (_bearing == null || _heading == null) return null;
    // Positive => rotate clockwise (kanan), negative => counter-clockwise (kiri)
    return (_bearing! - _heading! + 540) % 360 - 180;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final turnOffset = _turnOffset();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text('Arah Kiblat', style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Perbarui lokasi',
            onPressed: _loading ? null : _loadDirection,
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
                  GlassContainer(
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
                              child: Icon(Icons.explore_outlined, color: scheme.onPrimaryContainer),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Pastikan kompas ponsel aktif dan jauhkan dari benda logam saat mengarahkan ke kiblat.',
                                style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        FilledButton.tonalIcon(
                          icon: const Icon(Icons.my_location),
                          label: const Text('Gunakan lokasi saya'),
                          onPressed: _loading ? null : _loadDirection,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_loading)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Column(
                          children: const [
                            CircularProgressIndicator(),
                            SizedBox(height: 12),
                            Text('Mengambil lokasi...'),
                          ],
                        ),
                      ),
                    )
                  else if (_error.isNotEmpty)
                    GlassContainer(
                      padding: const EdgeInsets.all(16),
                      radius: 18,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.error_outline, color: scheme.error),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _error,
                                  style: textTheme.bodyMedium?.copyWith(color: scheme.error),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          FilledButton.tonalIcon(
                            icon: const Icon(Icons.refresh),
                            label: const Text('Coba lagi'),
                            onPressed: _loadDirection,
                          ),
                        ],
                      ),
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _CompassCard(
                          bearing: _bearing ?? 0,
                          heading: _heading,
                          headingAvailable: _compassAvailable,
                          turnOffset: turnOffset,
                          directionLabel: _directionLabel(_bearing ?? 0),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _InfoTile(
                                icon: Icons.explore,
                                title: 'Derajat',
                                value: '${_bearing?.toStringAsFixed(1) ?? '-'}°',
                                color: scheme.primaryContainer,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _InfoTile(
                                icon: Icons.route_outlined,
                                title: 'Jarak ke Ka\'bah',
                                value: _distanceKm != null ? '${_distanceKm!.toStringAsFixed(1)} km' : '-',
                                color: scheme.secondaryContainer,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _InfoTile(
                          icon: Icons.navigation_outlined,
                          title: 'Heading kompas',
                          value: _compassAvailable
                              ? '${_heading?.toStringAsFixed(1) ?? '-'}° (${_directionLabel((_heading ?? 0))})'
                              : 'Sensor kompas tidak tersedia',
                          color: scheme.primaryContainer,
                        ),
                        const SizedBox(height: 12),
                        _InfoTile(
                          icon: Icons.location_on_outlined,
                          title: 'Lokasi saya',
                          value: _position != null
                              ? '${_position!.latitude.toStringAsFixed(4)}, ${_position!.longitude.toStringAsFixed(4)}'
                              : '-',
                          color: scheme.tertiaryContainer,
                        ),
                        const SizedBox(height: 16),
                        GlassContainer(
                          padding: const EdgeInsets.all(14),
                          radius: 18,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Tips akurasi', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                              const SizedBox(height: 8),
                              ...[
                                'Aktifkan kompas/kalibrasi dengan gerakan angka 8.',
                                'Jauhkan ponsel dari benda logam atau medan magnet.',
                                'Gunakan di area terbuka untuk sinyal GPS yang stabil.',
                                'Kalibrasi cepat: goyangkan pola angka 8, lalu putar ponsel 360° di bidang datar.',
                              ].map(
                                (tip) => Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(
                                    children: [
                                      Icon(Icons.check_circle_outline, color: scheme.primary, size: 18),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          tip,
                                          style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompassCard extends StatelessWidget {
  final double bearing;
  final double? heading;
  final bool headingAvailable;
  final double? turnOffset;
  final String directionLabel;

  const _CompassCard({
    required this.bearing,
    required this.heading,
    required this.headingAvailable,
    required this.turnOffset,
    required this.directionLabel,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return GlassContainer(
      padding: const EdgeInsets.all(18),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (!headingAvailable)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: scheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.location_disabled, size: 18, color: scheme.onErrorContainer),
                  const SizedBox(width: 8),
                  Text(
                    'Sensor kompas tidak terdeteksi',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onErrorContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          Text(
            'Arah kiblat relatif terhadap utara',
            style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 220,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: 200,
                  width: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.surfaceContainerHighest.withValues(alpha: 0.7),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Stack(
                    children: [
                      Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text('N', style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text('S', style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Text('W', style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Text('E', style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
                        ),
                      ),
                    ],
                  ),
                ),
                Transform.rotate(
                  angle: ((bearing - (heading ?? 0)) * math.pi / 180),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.navigation_rounded, size: 64, color: scheme.primary),
                      const SizedBox(height: 6),
                      Text(
                        'Kiblat',
                        style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800, color: scheme.primary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            directionLabel,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: scheme.primary),
          ),
          const SizedBox(height: 6),
          _TurnHint(turnOffset: turnOffset),
          Text(
            'Putar ponsel hingga arah panah sejajar dengan utara kompas untuk menghadap kiblat.',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return GlassContainer(
      padding: const EdgeInsets.all(12),
      radius: 16,
      color: color.withValues(alpha: 0.72),
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: scheme.surface.withValues(alpha: 0.6),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: scheme.onSurface),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w800, color: scheme.onSurface)),
                const SizedBox(height: 4),
                Text(value, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: scheme.onSurface)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TurnHint extends StatelessWidget {
  final double? turnOffset;

  const _TurnHint({required this.turnOffset});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    String text;
    Color bg = scheme.primaryContainer.withValues(alpha: 0.5);
    if (turnOffset == null) {
      text = 'Aktifkan kompas untuk panduan putar';
      bg = scheme.surfaceContainerHighest;
    } else if (turnOffset!.abs() < 3) {
      text = 'Sudah sejajar, kamu menghadap kiblat';
      bg = scheme.secondaryContainer.withValues(alpha: 0.6);
    } else if (turnOffset! > 0) {
      text = 'Putar kanan ${turnOffset!.abs().toStringAsFixed(1)}°';
    } else {
      text = 'Putar kiri ${turnOffset!.abs().toStringAsFixed(1)}°';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800, color: scheme.onSurface),
      ),
    );
  }
}
