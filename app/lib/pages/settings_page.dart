import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '/services/theme_service.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../pages/login_page.dart';


class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {

  double _volume = 1.0;
  double _fontSize = 16.0;
  String _username = 'Nama Pengguna';

  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  Future<void> _loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('username') ?? 'Nama Pengguna';
    });
  }

  Future<void> _editUsername() async {
    final controller = TextEditingController(text: _username);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Nama Pengguna'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Masukkan nama'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('username', result);
      setState(() {
        _username = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('Pengaturan', style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          GlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            radius: 16,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                child: Icon(Icons.person, color: scheme.onPrimaryContainer),
              ),
              title: Text('Profil Pengguna', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              subtitle: Text(_username, style: textTheme.bodyMedium),
              trailing: IconButton(
                icon: Icon(Icons.edit, color: scheme.primary),
                onPressed: _editUsername,
                tooltip: 'Edit Nama',
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Fitur-fitur
          GlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            radius: 16,
            child: ExpansionTile(
              leading: Icon(Icons.star, color: scheme.primary),
              title: Text('Fitur-fitur', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              children: [
                ListTile(
                  leading: Icon(Icons.bookmark, color: scheme.primaryContainer),
                  title: Text('Bookmark', style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                  subtitle: Text('Simpan ayat favorit', style: textTheme.bodyMedium),
                ),
                ListTile(
                  leading: Icon(Icons.audiotrack, color: scheme.primary),
                  title: Text('Audio Quran', style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                  subtitle: Text('Putar dan ulangi ayat/surah', style: textTheme.bodyMedium),
                ),
                ListTile(
                  leading: Icon(Icons.translate, color: scheme.primary),
                  title: Text('Latin & Terjemahan', style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                  subtitle: Text('Tampilkan transliterasi dan arti', style: textTheme.bodyMedium),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Pengaturan Volume
          GlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            radius: 16,
            child: ListTile(
              leading: Icon(Icons.volume_up, color: scheme.primary),
              title: Text('Volume Audio', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              subtitle: Slider(
                value: _volume,
                min: 0.0,
                max: 1.0,
                divisions: 10,
                label: (_volume * 100).toInt().toString(),
                onChanged: (value) {
                  setState(() {
                    _volume = value;
                  });
                },
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Pengaturan Ukuran Font
          GlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            radius: 16,
            child: ListTile(
              leading: Icon(Icons.format_size, color: scheme.primary),
              title: Text('Ukuran Font', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              subtitle: Slider(
                value: _fontSize,
                min: 12.0,
                max: 28.0,
                divisions: 8,
                label: '${_fontSize.toInt()} px',
                onChanged: (value) {
                  setState(() {
                    _fontSize = value;
                  });
                },
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Dark Mode
          GlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            radius: 16,
            child: SwitchListTile(
              secondary: Icon(Icons.dark_mode, color: scheme.primary),
              title: Text('Dark Mode', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              value: Provider.of<ThemeService>(context).isDarkMode,
              onChanged: (value) {
                Provider.of<ThemeService>(context, listen: false).setDarkMode(value);
              },
            ),
          ),
          const SizedBox(height: 18),

          // About Us
          GlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            radius: 16,
            child: ListTile(
              leading: Icon(Icons.info, color: scheme.primary),
              title: Text('Tentang Kami', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              subtitle: const Text('Aplikasi HafalQ Quran V3\nDibuat oleh Akhmad Hafidz Ardianto, 2025'),
            ),
          ),
          const SizedBox(height: 18),
          GlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            radius: 16,
            child: ListTile(
              leading: Icon(Icons.logout, color: scheme.error),
              title: Text('Logout', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: scheme.error)),
              subtitle: Text('Keluar dari aplikasi', style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              onTap: () async {
                final auth = context.read<AuthService>();
                final navigator = Navigator.of(context);
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Konfirmasi Logout'),
                    content: const Text('Apakah Anda yakin ingin keluar?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
                      FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Logout')),
                    ],
                  ),
                );
                if (confirm != true) return;
                await auth.logout();
                navigator.pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
