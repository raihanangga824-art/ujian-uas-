import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ujian_uts_azis/screens/services/auth_service.dart';

import '../constants/api_constants.dart';
import '../models/user_model.dart';
import '../routes/app_routing.dart';

// ====== GANTI DENGAN IDENTITAS KAMU ======
const String namaSiswa = 'Raihan Muhammad Azis Al Ghifari';
const String kelasSiswa = 'XII RPL 2';
const String noAbsen = '22';
// =========================================

class ProfileAboutPage extends StatefulWidget {
  const ProfileAboutPage({super.key});

  @override
  State<ProfileAboutPage> createState() => _ProfileAboutPageState();
}

class _ProfileAboutPageState extends State<ProfileAboutPage> {
  final _auth = AuthService();
  late Future<UserModel> _future;

  @override
  void initState() {
    super.initState();
    _future = _auth.getUser();
  }

  void _reload() => setState(() => _future = _auth.getUser());

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1B1721),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: Colors.white.withOpacity(0.12)),
        ),
        title: const Text(
          'Logout',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Yakin ingin keluar?',
          style: TextStyle(color: Colors.white.withOpacity(0.75)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Batal',
              style: TextStyle(color: Colors.white.withOpacity(0.70)),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFF7A90),
              foregroundColor: const Color(0xFF141017),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Logout',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _auth.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRouting.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0C10),
      body: Stack(
        children: [
          // Ambient gradient glow atas seperti referensi
          Positioned(
            top: -95,
            left: -40,
            right: -40,
            child: IgnorePointer(
              child: Container(
                height: 290,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFFC996A8).withOpacity(0.48),
                      const Color(0xFF6B4858).withOpacity(0.20),
                      const Color(0xFF0E0C10).withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 16, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Profil & Tentang',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 25,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.5,
                              ),
                            ),
                            Text(
                              'Akun aktif dan informasi pembuat aplikasi',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.62),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: _reload,
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withOpacity(0.14),
                            ),
                          ),
                          child: const Icon(
                            Icons.refresh_rounded,
                            color: Color(0xFFE5B8C8),
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: RefreshIndicator(
                    color: const Color(0xFFE2B4C4),
                    backgroundColor: const Color(0xFF1B1721),
                    onRefresh: () async => _reload(),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 110),
                      children: [
                        // ---------- DATA USER DARI /api/user ----------
                        FutureBuilder<UserModel>(
                          future: _future,
                          builder: (context, snap) {
                            if (snap.connectionState == ConnectionState.waiting) {
                              return Container(
                                padding: const EdgeInsets.all(36),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF17141B).withOpacity(0.92),
                                  borderRadius: BorderRadius.circular(26),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.10),
                                  ),
                                ),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    color: Color(0xFFE2B4C4),
                                  ),
                                ),
                              );
                            }
                            if (snap.hasError) {
                              return Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF17141B).withOpacity(0.92),
                                  borderRadius: BorderRadius.circular(26),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.10),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      'Gagal memuat profil:\n${snap.error.toString().replaceFirst('Exception: ', '')}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Color(0xFFFF8FA3),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    TextButton(
                                      onPressed: _reload,
                                      style: TextButton.styleFrom(
                                        foregroundColor: const Color(0xFFE5B8C8),
                                      ),
                                      child: const Text('Coba Lagi'),
                                    ),
                                  ],
                                ),
                              );
                            }
                            final u = snap.data!;
                            return Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    const Color(0xFF281F2D).withOpacity(0.95),
                                    const Color(0xFF17141B).withOpacity(0.95),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(26),
                                border: Border.all(
                                  color: const Color(0xFFE5B8C8).withOpacity(0.24),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.42),
                                    blurRadius: 24,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    width: 78,
                                    height: 78,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: const Color(0xFFE5B8C8).withOpacity(0.20),
                                      border: Border.all(
                                        color: const Color(0xFFE5B8C8).withOpacity(0.45),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      u.name.isNotEmpty
                                          ? u.name[0].toUpperCase()
                                          : '?',
                                      style: const TextStyle(
                                        fontSize: 30,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFFF3C9D8),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    u.name,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    u.email,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.68),
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  if (u.createdAt != null) ...[
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.06),
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.10),
                                        ),
                                      ),
                                      child: Text(
                                        'Bergabung sejak ${DateFormat('d MMMM yyyy', 'id_ID').format(u.createdAt!)}',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: Colors.white.withOpacity(0.65),
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _Stat(
                                          label: 'Faksi',
                                          value: '${u.factionsCount}',
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _Stat(
                                          label: 'Kartu',
                                          value: '${u.cardsCount}',
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),

                        // ---------- IDENTITAS SISWA ----------
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF17141B).withOpacity(0.92),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.10),
                            ),
                          ),
                          child: Column(
                            children: [
                              _InfoTile(
                                icon: Icons.info_outline_rounded,
                                title: 'Tentang Aplikasi',
                                subtitle: 'Dragon Ball Deck v1.0',
                              ),
                              Divider(
                                height: 1,
                                color: Colors.white.withOpacity(0.08),
                              ),
                              const _InfoTile(
                                icon: Icons.badge_outlined,
                                title: 'Nama',
                                subtitle: namaSiswa,
                              ),
                              Divider(
                                height: 1,
                                color: Colors.white.withOpacity(0.08),
                              ),
                              const _InfoTile(
                                icon: Icons.class_outlined,
                                title: 'Kelas',
                                subtitle: kelasSiswa,
                              ),
                              Divider(
                                height: 1,
                                color: Colors.white.withOpacity(0.08),
                              ),
                              const _InfoTile(
                                icon: Icons.numbers_rounded,
                                title: 'No. Absen',
                                subtitle: noAbsen,
                              ),
                              Divider(
                                height: 1,
                                color: Colors.white.withOpacity(0.08),
                              ),
                              _InfoTile(
                                icon: Icons.link_rounded,
                                title: 'URL Public API',
                                subtitle: ApiConstant.charactersUrl,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        SizedBox(
                          height: 52,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFFFF7A90).withOpacity(0.16),
                              foregroundColor: const Color(0xFFFF8FA3),
                              elevation: 0,
                              side: BorderSide(
                                color: const Color(0xFFFF7A90).withOpacity(0.45),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            onPressed: _logout,
                            icon: const Icon(Icons.logout_rounded),
                            label: const Text(
                              'LOGOUT',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                              ),
                            ),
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
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: const Color(0xFFE5B8C8), size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: Colors.white.withOpacity(0.58),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.10)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFFE5B8C8),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.68),
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}