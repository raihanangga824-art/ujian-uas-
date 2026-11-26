
import 'package:flutter/material.dart';

import 'package:ujian_uts_azis/screens/services/public_api_service.dart';

import '../models/character_model.dart';
import '../routes/app_routing.dart';
import 'network_image_box.dart';

// ==========================================
// EXPLORE PAGE
// ==========================================

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage>
    with TickerProviderStateMixin {

  final _service = PublicApiService();

  late Future<List<CharacterModel>> _future;

  final TextEditingController _searchController =
      TextEditingController();

  String _searchQuery = '';

  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  late AnimationController _pageController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _future = _service.getCharacters();

    // PAGE ANIMATION
    _pageController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _pageController,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _pageController,
        curve: Curves.easeOutCubic,
      ),
    );

    _pageController.forward();

    // GLOW ANIMATION
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(
      begin: 0.18,
      end: 0.48,
    ).animate(
      CurvedAnimation(
        parent: _glowController,
        curve: Curves.easeInOut,
      ),
    );
  }

  // REFRESH API
  Future<void> _reload() async {
    setState(() {
      _future = _service.getCharacters();
    });

    try {
      await _future;
    } catch (_) {
      // Error ditampilkan oleh FutureBuilder.
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _pageController.dispose();
    _glowController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0C10),

      body: Stack(
        children: [

          // ==================================
          // ANIMATED BACKGROUND
          // ==================================

          Positioned(
            top: -95,
            left: -40,
            right: -40,
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _glowAnimation,
                builder: (context, child) {
                  return Container(
                    height: 270,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFFC996A8)
                              .withOpacity(_glowAnimation.value),

                          const Color(0xFF6B4858)
                              .withOpacity(0.18),

                          const Color(0xFF0E0C10)
                              .withOpacity(0),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          SafeArea(
            bottom: false,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch,
                  children: [

                    // ==================================
                    // HEADER
                    // ==================================

                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                          20, 14, 20, 10),

                      child: Row(
                        children: [

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [

                                const Text(
                                  'Explore Karakter',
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
                                  'Jelajahi daftar petarung dari Dragon Ball API',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white
                                        .withOpacity(0.62),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 8),

                          Container(
                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),

                            decoration: BoxDecoration(
                              color: Colors.white
                                  .withOpacity(0.08),
                              borderRadius:
                                  BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.white
                                    .withOpacity(0.14),
                              ),
                            ),

                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [

                                Icon(
                                  Icons.bolt_rounded,
                                  size: 15,
                                  color: Color(0xFFE5B8C8),
                                ),

                                SizedBox(width: 4),

                                Text(
                                  'API',
                                  style: TextStyle(
                                    color: Color(0xFFE5B8C8),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ==================================
                    // SEARCH FIELD
                    // ==================================

                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                          20, 8, 20, 14),

                      child: TextField(
                        controller: _searchController,

                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                          });
                        },

                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),

                        decoration: InputDecoration(
                          hintText:
                              'Cari karakter Dragon Ball...',

                          hintStyle: TextStyle(
                            color: Colors.white
                                .withOpacity(0.45),
                          ),

                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: Color(0xFFE5B8C8),
                          ),

                          suffixIcon:
                              _searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        color: Colors.white70,
                                      ),

                                      onPressed: () {
                                        _searchController.clear();

                                        setState(() {
                                          _searchQuery = '';
                                        });
                                      },
                                    )
                                  : null,

                          filled: true,
                          fillColor: const Color(0xFF17141B),

                          contentPadding:
                              const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 16,
                          ),

                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: Colors.white
                                  .withOpacity(0.1),
                            ),
                          ),

                          enabledBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: Colors.white
                                  .withOpacity(0.1),
                            ),
                          ),

                          focusedBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: Color(0xFFE5B8C8),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // ==================================
                    // FUTURE BUILDER
                    // ==================================

                    Expanded(
                      child: FutureBuilder<List<CharacterModel>>(
                        future: _future,

                        builder: (context, snapshot) {

                          // LOADING
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFFE2B4C4),
                              ),
                            );
                          }

                          // ERROR
                          if (snapshot.hasError) {
                            return Center(
                              child: Padding(
                                padding:
                                    const EdgeInsets.all(24),

                                child: Container(
                                  padding:
                                      const EdgeInsets.all(22),

                                  decoration: BoxDecoration(
                                    color: const Color(0xFF17141B)
                                        .withOpacity(0.92),

                                    borderRadius:
                                        BorderRadius.circular(24),

                                    border: Border.all(
                                      color: Colors.white
                                          .withOpacity(0.10),
                                    ),
                                  ),

                                  child: Column(
                                    mainAxisSize:
                                        MainAxisSize.min,

                                    children: [

                                      const Icon(
                                        Icons.wifi_off_rounded,
                                        size: 54,
                                        color: Color(0xFFE5B8C8),
                                      ),

                                      const SizedBox(height: 12),

                                      Text(
                                        'Gagal memuat data:\n${snapshot.error}',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.white
                                              .withOpacity(0.78),
                                          height: 1.4,
                                        ),
                                      ),

                                      const SizedBox(height: 16),

                                      FilledButton.icon(
                                        onPressed: _reload,

                                        style:
                                            FilledButton.styleFrom(
                                          backgroundColor:
                                              const Color(
                                                  0xFFE2B4C4),

                                          foregroundColor:
                                              const Color(
                                                  0xFF141017),

                                          shape:
                                              RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius
                                                    .circular(14),
                                          ),
                                        ),

                                        icon: const Icon(
                                          Icons.refresh_rounded,
                                        ),

                                        label: const Text(
                                          'Coba Lagi',
                                          style: TextStyle(
                                            fontWeight:
                                                FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }

                          // DATA API
                          final data = snapshot.data ?? [];

                          if (data.isEmpty) {
                            return Center(
                              child: Text(
                                'Tidak ada data',
                                style: TextStyle(
                                  color: Colors.white
                                      .withOpacity(0.65),
                                ),
                              ),
                            );
                          }

                          // FILTER SEARCH
                          final filteredData =
                              data.where((character) {
                            final query = _searchQuery
                                .trim()
                                .toLowerCase();

                            return character.name
                                    .toLowerCase()
                                    .contains(query) ||
                                character.race
                                    .toLowerCase()
                                    .contains(query);
                          }).toList();

                          // SEARCH NOT FOUND
                          if (filteredData.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [

                                  const Icon(
                                    Icons.search_off_rounded,
                                    size: 55,
                                    color: Color(0xFFE5B8C8),
                                  ),

                                  const SizedBox(height: 12),

                                  const Text(
                                    'Karakter tidak ditemukan',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight:
                                          FontWeight.w600,
                                    ),
                                  ),

                                  const SizedBox(height: 5),

                                  Text(
                                    'Coba gunakan kata kunci lain',
                                    style: TextStyle(
                                      color: Colors.white
                                          .withOpacity(0.5),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          // ==================================
                          // ANIMATED GRID
                          // ==================================

                          return RefreshIndicator(
                            color: const Color(0xFFE2B4C4),
                            backgroundColor:
                                const Color(0xFF1B1721),

                            onRefresh: _reload,

                            child: GridView.builder(
                              key: ValueKey(_searchQuery),

                              padding:
                                  const EdgeInsets.fromLTRB(
                                18, 6, 18, 105,
                              ),

                              gridDelegate:
                                  const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 220,
                                childAspectRatio: 0.68,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),

                              itemCount: filteredData.length,

                              itemBuilder: (context, i) {

                                return TweenAnimationBuilder<
                                    double>(
                                  tween: Tween(
                                    begin: 0,
                                    end: 1,
                                  ),

                                  duration: Duration(
                                    milliseconds:
                                        450 + (i % 8) * 90,
                                  ),

                                  curve: Curves.easeOutBack,

                                  builder:
                                      (context, value, child) {
                                    return Opacity(
                                      opacity: value
                                          .clamp(0.0, 1.0),

                                      child: Transform.translate(
                                        offset: Offset(
                                          0,
                                          35 * (1 - value),
                                        ),

                                        child: Transform.scale(
                                          scale:
                                              0.88 + (0.12 * value),

                                          child: child,
                                        ),
                                      ),
                                    );
                                  },

                                  child: _CharacterCard(
                                    character: filteredData[i],
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// CHARACTER CARD WITH PRESS ANIMATION
// ==========================================

class _CharacterCard extends StatefulWidget {
  final CharacterModel character;

  const _CharacterCard({
    required this.character,
  });

  @override
  State<_CharacterCard> createState() =>
      _CharacterCardState();
}

class _CharacterCardState extends State<_CharacterCard> {

  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {

    final character = widget.character;

    return AnimatedScale(
      scale: _isPressed ? 0.95 : 1.0,

      duration: const Duration(milliseconds: 150),

      curve: Curves.easeOut,

      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF17141B).withOpacity(0.94),

          borderRadius: BorderRadius.circular(22),

          border: Border.all(
            color: Colors.white.withOpacity(0.10),
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.32),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),

        clipBehavior: Clip.antiAlias,

        child: GestureDetector(
          onTapDown: (_) {
            setState(() {
              _isPressed = true;
            });
          },

          onTapUp: (_) {
            setState(() {
              _isPressed = false;
            });
          },

          onTapCancel: () {
            setState(() {
              _isPressed = false;
            });
          },

          onTap: () {
            Navigator.pushNamed(
              context,
              AppRouting.exploreDetail,
              arguments: character,
            );
          },

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [

              // CHARACTER IMAGE
              Expanded(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(
                      8, 8, 8, 0),

                  padding: const EdgeInsets.all(8),

                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,

                      colors: [
                        const Color(0xFFE5B8C8)
                            .withOpacity(0.14),

                        Colors.white.withOpacity(0.03),
                      ],
                    ),

                    borderRadius: BorderRadius.circular(16),

                    border: Border.all(
                      color: Colors.white.withOpacity(0.08),
                    ),
                  ),

                  child: Hero(
                    tag: 'char-${character.id}',

                    child: NetworkImageBox(
                      url: character.image,
                    ),
                  ),
                ),
              ),

              // CHARACTER INFORMATION
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    10, 8, 10, 10),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    Text(
                      character.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,

                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      character.race,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,

                      style: TextStyle(
                        color: Colors.white.withOpacity(0.58),
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      'Ki: ${character.ki}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,

                      style: const TextStyle(
                        color: Color(0xFFE5B8C8),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
