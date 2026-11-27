import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ujian_uts_azis/services/crud_services.dart';

import '../models/character_card_model.dart';
import '../models/faction_model.dart';
import '../routes/app_routing.dart';
import '../screens/network_image_box.dart';

/// CollectionPage : 2 tab
///  - Tab "Faksi" -> CRUD Tabel 1 (factions)
///  - Tab "Kartu" -> CRUD Tabel 2 (character_cards) + filter per faksi
class CollectionPage extends StatelessWidget {
  const CollectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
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
                  height: 270,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFFC996A8).withOpacity(0.45),
                        const Color(0xFF6B4858).withOpacity(0.18),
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
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Koleksi Saya',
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
                                'Kelola faksi dan kartu deck milikmu',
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
                      ],
                    ),
                  ),

                  // Segmented / Pill TabBar gelap
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF17141B).withOpacity(0.92),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.12),
                        ),
                      ),
                      child: TabBar(
                        indicatorSize: TabBarIndicatorSize.tab,
                        dividerColor: Colors.transparent,
                        labelColor: const Color(0xFF141017),
                        unselectedLabelColor: Colors.white.withOpacity(0.68),
                        labelStyle: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                        unselectedLabelStyle: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 13.5,
                        ),
                        indicator: BoxDecoration(
                          color: const Color(0xFFE2B4C4),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        tabs: const [
                          Tab(
                            height: 42,
                            iconMargin: EdgeInsets.zero,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.shield_outlined, size: 17),
                                SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Faksi',
                                    maxLines: 1,
                                    softWrap: false,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Tab(
                            height: 42,
                            iconMargin: EdgeInsets.zero,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.style_outlined, size: 17),
                                SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Kartu',
                                    maxLines: 1,
                                    softWrap: false,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  const Expanded(
                    child: TabBarView(children: [FactionTab(), CardTab()]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _snack(BuildContext context, String msg) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: const Color(0xFF261E29),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      content: Text(
        msg.replaceFirst('Exception: ', ''),
        style: const TextStyle(color: Colors.white),
      ),
    ),
  );
}

Future<bool> _confirmDelete(BuildContext context, String name) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: const Color(0xFF1B1721),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: Colors.white.withOpacity(0.12)),
      ),
      title: const Text(
        'Hapus?',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      ),
      content: Text(
        'Yakin ingin menghapus "$name"?',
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
            'Hapus',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
  return ok ?? false;
}

InputDecoration _dialogInputDecoration({
  required String label,
  required IconData icon,
}) {
  return InputDecoration(
    labelText: label,
    labelStyle: TextStyle(color: Colors.white.withOpacity(0.72), fontSize: 13.5),
    prefixIcon: Icon(icon, color: const Color(0xFFE5B8C8), size: 20),
    filled: true,
    fillColor: Colors.white.withOpacity(0.06),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFE5B8C8), width: 1.4),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFFF7A90)),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFFF7A90), width: 1.4),
    ),
    errorStyle: const TextStyle(color: Color(0xFFFF8FA3)),
  );
}

// =====================================================================
//                         TAB FAKSI (TABEL 1)
// =====================================================================
class FactionTab extends StatefulWidget {
  const FactionTab({super.key});

  @override
  State<FactionTab> createState() => _FactionTabState();
}

class _FactionTabState extends State<FactionTab> {
  final _service = CrudService();
  List<FactionModel> _factions = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _factions = await _service.getFactions();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    }
    if (mounted) setState(() => _loading = false);
  }

  /// Dialog tambah (faction == null) atau edit (faction != null)
  Future<void> _openForm({FactionModel? faction}) async {
    final nameC = TextEditingController(text: faction?.name ?? '');
    final descC = TextEditingController(text: faction?.description ?? '');
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        bool saving = false;
        return StatefulBuilder(builder: (ctx, setDialog) {
          return AlertDialog(
            backgroundColor: const Color(0xFF1B1721),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(color: Colors.white.withOpacity(0.12)),
            ),
            title: Text(
              faction == null ? 'Tambah Faksi' : 'Edit Faksi',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameC,
                      style: const TextStyle(color: Colors.white),
                      cursorColor: const Color(0xFFE5B8C8),
                      decoration: _dialogInputDecoration(
                        label: 'Nama Faksi',
                        icon: Icons.shield_outlined,
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: descC,
                      maxLines: 2,
                      style: const TextStyle(color: Colors.white),
                      cursorColor: const Color(0xFFE5B8C8),
                      decoration: _dialogInputDecoration(
                        label: 'Deskripsi (opsional)',
                        icon: Icons.description_outlined,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.pop(ctx, false),
                child: Text(
                  'Batal',
                  style: TextStyle(color: Colors.white.withOpacity(0.70)),
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFE2B4C4),
                  foregroundColor: const Color(0xFF141017),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: saving
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;
                        setDialog(() => saving = true);
                        try {
                          final desc =
                              descC.text.trim().isEmpty ? null : descC.text.trim();
                          if (faction == null) {
                            await _service.createFaction(nameC.text.trim(), desc);
                          } else {
                            await _service.updateFaction(
                              faction.id,
                              nameC.text.trim(),
                              desc,
                            );
                          }
                          if (ctx.mounted) Navigator.pop(ctx, true);
                        } catch (e) {
                          setDialog(() => saving = false);
                          if (ctx.mounted) _snack(ctx, e.toString());
                        }
                      },
                child: saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF141017),
                        ),
                      )
                    : const Text(
                        'Simpan',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
              ),
            ],
          );
        });
      },
    );

    if (saved == true) {
      if (mounted) {
        _snack(context, faction == null ? 'Faksi ditambahkan' : 'Faksi diperbarui');
      }
      _load();
    }
  }

  Future<void> _delete(FactionModel faction) async {
    if (!await _confirmDelete(context, faction.name)) return;
    try {
      await _service.deleteFaction(faction.id);
      if (mounted) _snack(context, 'Faksi dihapus');
      _load();
    } catch (e) {
      if (mounted) _snack(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 76),
        child: FloatingActionButton.extended(
          heroTag: 'fab-faction',
          backgroundColor: const Color(0xFFE2B4C4),
          foregroundColor: const Color(0xFF141017),
          elevation: 6,
          onPressed: () => _openForm(),
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Faksi',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFE2B4C4)),
      );
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFFF8FA3)),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: _load,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFE5B8C8),
                ),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }
    if (_factions.isEmpty) {
      return RefreshIndicator(
        color: const Color(0xFFE2B4C4),
        backgroundColor: const Color(0xFF1B1721),
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 90, 24, 120),
          children: [
            Icon(
              Icons.folder_open_rounded,
              size: 64,
              color: Colors.white.withOpacity(0.32),
            ),
            const SizedBox(height: 14),
            Text(
              'Belum ada faksi (mis. Z-Fighters, Villain, Dewa).\nTekan tombol + untuk membuat.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.65),
                height: 1.45,
              ),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      color: const Color(0xFFE2B4C4),
      backgroundColor: const Color(0xFF1B1721),
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 165),
        itemCount: _factions.length,
        itemBuilder: (context, i) {
          final d = _factions[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF17141B).withOpacity(0.92),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.10)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 6,
              ),
              leading: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5B8C8).withOpacity(0.16),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFE5B8C8).withOpacity(0.32),
                  ),
                ),
                child: Text(
                  '${d.cardsCount}',
                  style: const TextStyle(
                    color: Color(0xFFF3C9D8),
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              title: Text(
                d.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15.5,
                ),
              ),
              subtitle: Text(
                d.description ?? '${d.cardsCount} kartu',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.62),
                  fontSize: 12.5,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.edit_rounded,
                      color: Color(0xFFE5B8C8),
                      size: 20,
                    ),
                    onPressed: () => _openForm(faction: d),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: Color(0xFFFF8FA3),
                      size: 20,
                    ),
                    onPressed: () => _delete(d),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// =====================================================================
//                         TAB KARTU (TABEL 2)
// =====================================================================
class CardTab extends StatefulWidget {
  const CardTab({super.key});

  @override
  State<CardTab> createState() => _CardTabState();
}

class _CardTabState extends State<CardTab> {
  final _service = CrudService();
  List<CharacterCardModel> _cards = [];
  List<FactionModel> _factions = [];
  int? _filterFactionId; // null = semua faction
  int _refreshTick = 0;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _factions = await _service.getFactions();
      // kalau faksi yang difilter sudah dihapus, reset filter
      if (_filterFactionId != null &&
          !_factions.any((d) => d.id == _filterFactionId)) {
        _filterFactionId = null;
      }
      _cards = await _service.getCards(factionId: _filterFactionId);
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    }
    if (mounted) {
      setState(() {
        _loading = false;
        _refreshTick++;
      });
    }
  }

  Future<void> _openForm({CharacterCardModel? card}) async {
    final changed = await Navigator.pushNamed(
      context,
      AppRouting.cardForm,
      arguments: CardFormArgs(card: card),
    );
    if (changed == true) _load();
  }

  Future<void> _delete(CharacterCardModel card) async {
    if (!await _confirmDelete(context, card.title)) return;
    try {
      await _service.deleteCard(card.id);
      if (mounted) _snack(context, 'Kartu dihapus');
      _load();
    } catch (e) {
      if (mounted) _snack(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 76),
        child: FloatingActionButton.extended(
          heroTag: 'fab-card',
          backgroundColor: const Color(0xFFE2B4C4),
          foregroundColor: const Color(0xFF141017),
          elevation: 6,
          onPressed: () => _openForm(),
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Kartu',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
      body: Column(
        children: [
          // ------- FILTER BERDASARKAN FAKSI -------
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF17141B).withOpacity(0.92),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withOpacity(0.12)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.filter_list_rounded,
                    color: Color(0xFFE5B8C8),
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButton<int?>(
                      isExpanded: true,
                      underline: const SizedBox(),
                      dropdownColor: const Color(0xFF1F1A24),
                      iconEnabledColor: const Color(0xFFE5B8C8),
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      value: _filterFactionId,
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('Semua Faksi'),
                        ),
                        ..._factions.map(
                          (d) => DropdownMenuItem<int?>(
                            value: d.id,
                            child: Text(
                              d.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (v) {
                        setState(() => _filterFactionId = v);
                        _load();
                      },
                    ),
                  ),
                  IconButton(
                    onPressed: _load,
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: Color(0xFFE5B8C8),
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFE2B4C4)),
      );
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFFF8FA3)),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: _load,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFE5B8C8),
                ),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }
    if (_cards.isEmpty) {
      return RefreshIndicator(
        color: const Color(0xFFE2B4C4),
        backgroundColor: const Color(0xFF1B1721),
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 90, 24, 120),
          children: [
            Icon(
              Icons.style_rounded,
              size: 64,
              color: Colors.white.withOpacity(0.32),
            ),
            const SizedBox(height: 14),
            Text(
              _factions.isEmpty
                  ? 'Buat faksi dulu di tab "Faksi",\nlalu tambahkan kartu.'
                  : 'Belum ada kartu.\nTambah dari tombol + atau dari halaman Explore.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.65),
                height: 1.45,
              ),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      color: const Color(0xFFE2B4C4),
      backgroundColor: const Color(0xFF1B1721),
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 165),
        itemCount: _cards.length,
        itemBuilder: (context, i) {
          final c = _cards[i];
          // format tanggal pakai intl, contoh: 26 Nov 2026
          final tanggal = c.createdAt != null
              ? DateFormat('d MMM yyyy', 'id_ID').format(c.createdAt!)
              : '-';
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF17141B).withOpacity(0.92),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white.withOpacity(0.10)),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _openForm(card: c),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    Container(
                      width: 78,
                      height: 94,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.10),
                        ),
                      ),
                      padding: const EdgeInsets.all(5),
                      child: NetworkImageBox(
                        url: c.imageUrl,
                        cacheBust: '${c.id}_$_refreshTick',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Faksi: ${c.factionName ?? '-'} • $tanggal',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFE5B8C8),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${c.race ?? '-'} • Ki ${c.ki ?? '-'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.78),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            c.notes ?? '-',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.52),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(
                            Icons.edit_rounded,
                            color: Color(0xFFE5B8C8),
                            size: 20,
                          ),
                          onPressed: () => _openForm(card: c),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: Color(0xFFFF8FA3),
                            size: 20,
                          ),
                          onPressed: () => _delete(c),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}