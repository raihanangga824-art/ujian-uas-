import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:ujian_uts_azis/screens/collection_page.dart';
import 'package:ujian_uts_azis/screens/profil_about_page.dart';
import 'explore_page.dart';

/// Halaman utama dengan Glass BottomNavigationBar transparan + animasi transisi smooth
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _index = 0;

  final _pages = const [
    ExplorePage(),
    CollectionPage(),
    ProfileAboutPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0C10),
      extendBody: true,
      body: Stack(
        children: [
          // Ambient glow lembut yang ikut bergeser halus sesuai tab aktif
          AnimatedPositioned(
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            bottom: -65,
            left: _index == 0
                ? -30
                : _index == 1
                    ? 60
                    : 150,
            right: _index == 2
                ? -30
                : _index == 1
                    ? 60
                    : 150,
            child: IgnorePointer(
              child: Container(
                height: 190,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFE5B8C8).withOpacity(0.22),
                      const Color(0xFF0E0C10).withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Transisi halaman halus (fade + sedikit slide)
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              final slideTween = Tween<Offset>(
                begin: const Offset(0.02, 0.015),
                end: Offset.zero,
              ).animate(animation);
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: slideTween,
                  child: child,
                ),
              );
            },
            child: KeyedSubtree(
              key: ValueKey<int>(_index),
              child: _pages[_index],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(18, 0, 18, 14),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
            child: Container(
              height: 68,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withOpacity(0.14),
                    const Color(0xFF231C2B).withOpacity(0.26),
                    const Color(0xFF141118).withOpacity(0.20),
                  ],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: Colors.white.withOpacity(0.24),
                  width: 1.1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.24),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  const itemCount = 3;
                  final itemWidth = constraints.maxWidth / itemCount;

                  return Stack(
                    children: [
                      // Pill kaca transparan yang meluncur smooth mengikuti tab aktif
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeOutBack,
                        left: _index * itemWidth,
                        top: 0,
                        bottom: 0,
                        width: itemWidth,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.white.withOpacity(0.18),
                                const Color(0xFFE5B8C8).withOpacity(0.14),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: const Color(0xFFF3C9D8).withOpacity(0.45),
                              width: 1,
                            ),
                          ),
                        ),
                      ),

                      Row(
                        children: [
                          _SmoothGlassNavItem(
                            icon: Icons.explore_outlined,
                            activeIcon: Icons.explore_rounded,
                            label: 'Explore',
                            selected: _index == 0,
                            onTap: () => setState(() => _index = 0),
                          ),
                          _SmoothGlassNavItem(
                            icon: Icons.style_outlined,
                            activeIcon: Icons.style_rounded,
                            label: 'Koleksi',
                            selected: _index == 1,
                            onTap: () => setState(() => _index = 1),
                          ),
                          _SmoothGlassNavItem(
                            icon: Icons.person_outline_rounded,
                            activeIcon: Icons.person_rounded,
                            label: 'Profil',
                            selected: _index == 2,
                            onTap: () => setState(() => _index = 2),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SmoothGlassNavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SmoothGlassNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = const Color(0xFFF7D5E2);
    final inactiveColor = Colors.white.withOpacity(0.66);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: selected ? 1.12 : 1.0,
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, anim) =>
                    FadeTransition(opacity: anim, child: child),
                child: Icon(
                  selected ? activeIcon : icon,
                  key: ValueKey<bool>(selected),
                  size: 21,
                  color: selected ? activeColor : inactiveColor,
                ),
              ),
            ),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? activeColor : inactiveColor,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}