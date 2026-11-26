import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:ujian_uts_azis/screens/services/crud_services.dart';

import '../models/faction_model.dart';
import '../routes/app_routing.dart';
import 'network_image_box.dart';

/// Form Tambah / Edit Kartu (Tabel 2).
/// Pilihan faksi diambil dari Tabel 1 lewat DropdownButton.
class CardFormPage extends StatefulWidget {
  final CardFormArgs args;
  const CardFormPage({super.key, required this.args});

  @override
  State<CardFormPage> createState() => _CardFormPageState();
}

class _CardFormPageState extends State<CardFormPage> {
  final _service = CrudService();
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleC;
  late final TextEditingController _notesC;
  late final TextEditingController _imageC;
  late final TextEditingController _raceC;
  late final TextEditingController _kiC;

  List<FactionModel> _factions = [];
  int? _selectedFactionId;
  bool _loadingFactions = true;
  bool _saving = false;
  String? _factionError;

  // ---------- image_picker ----------
  final _picker = ImagePicker();
  XFile? _pickedImage; // file yang akan diupload
  Uint8List? _pickedBytes; // untuk preview (Image.memory jalan di Android & web)

  bool get _isEdit => widget.args.card != null;

  @override
  void initState() {
    super.initState();
    final card = widget.args.card;
    _titleC = TextEditingController(
      text: card?.title ?? widget.args.prefillTitle ?? '',
    );
    _notesC = TextEditingController(
      text: card?.notes ?? widget.args.prefillNotes ?? '',
    );
    _imageC = TextEditingController(
      text: card?.imageUrl ?? widget.args.prefillImage ?? '',
    );
    _raceC = TextEditingController(
      text: card?.race ?? widget.args.prefillRace ?? '',
    );
    _kiC = TextEditingController(
      text: card?.ki ?? widget.args.prefillKi ?? '',
    );
    _selectedFactionId = card?.factionId;
    _imageC.addListener(() => setState(() {})); // update preview gambar
    _loadFactions();
  }

  Future<void> _loadFactions() async {
    try {
      final factions = await _service.getFactions();
      if (!mounted) return;
      setState(() {
        _factions = factions;
        // tambah baru: default pilih faksi pertama
        if (_selectedFactionId == null && factions.isNotEmpty) {
          _selectedFactionId = factions.first.id;
        }
      });
    } catch (e) {
      _factionError = e.toString().replaceFirst('Exception: ', '');
    }
    if (mounted) setState(() => _loadingFactions = false);
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1080, // perkecil supaya < 2 MB (batas validasi Laravel)
        imageQuality: 75,
      );
      if (file == null) return; // user batal memilih
      final bytes = await file.readAsBytes();
      setState(() {
        _pickedImage = file;
        _pickedBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;
      _showSnack('Gagal memilih foto: $e');
    }
  }

  void _clearPicked() => setState(() {
        _pickedImage = null;
        _pickedBytes = null;
      });

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF261E29),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedFactionId == null) {
      _showSnack('Pilih faksi terlebih dahulu');
      return;
    }
    setState(() => _saving = true);
    try {
      final notes = _notesC.text.trim().isEmpty ? null : _notesC.text.trim();
      final image = _imageC.text.trim().isEmpty ? null : _imageC.text.trim();
      final race = _raceC.text.trim().isEmpty ? null : _raceC.text.trim();
      final ki = _kiC.text.trim().isEmpty ? null : _kiC.text.trim();
      if (_isEdit) {
        await _service.updateCard(
          id: widget.args.card!.id,
          factionId: _selectedFactionId!,
          title: _titleC.text.trim(),
          race: race,
          ki: ki,
          notes: notes,
          imageUrl: image,
          image: _pickedImage,
        );
      } else {
        await _service.createCard(
          factionId: _selectedFactionId!,
          title: _titleC.text.trim(),
          race: race,
          ki: ki,
          notes: notes,
          imageUrl: image,
          image: _pickedImage,
        );
      }
      if (!mounted) return;
      _showSnack(_isEdit ? 'Kartu diperbarui' : 'Kartu ditambahkan');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      _showSnack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _titleC.dispose();
    _notesC.dispose();
    _imageC.dispose();
    _raceC.dispose();
    _kiC.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration({
    required String label,
    String? hint,
    String? helperText,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helperText,
      labelStyle: TextStyle(color: Colors.white.withOpacity(0.72), fontSize: 13.5),
      hintStyle: TextStyle(color: Colors.white.withOpacity(0.36), fontSize: 13),
      helperStyle: TextStyle(color: Colors.white.withOpacity(0.50), fontSize: 11.5),
      helperMaxLines: 2,
      prefixIcon: Icon(prefixIcon, color: const Color(0xFFE5B8C8), size: 20),
      filled: true,
      fillColor: Colors.white.withOpacity(0.06),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.06)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFFE5B8C8), width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFFFF7A90)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFFFF7A90), width: 1.4),
      ),
      errorStyle: const TextStyle(color: Color(0xFFFF8FA3)),
    );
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
            child: Column(
              children: [
                // Custom top bar gelap transparan
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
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
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isEdit ? 'Edit Kartu' : 'Tambah Kartu',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                              ),
                            ),
                            Text(
                              'Atur faksi, statistik, dan catatan kartu',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.62),
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: _loadingFactions
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFE2B4C4),
                          ),
                        )
                      : SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Card Preview Gambar & Picker
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF17141B).withOpacity(0.94),
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.10),
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Container(
                                        height: 170,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.05),
                                          borderRadius: BorderRadius.circular(18),
                                          border: Border.all(
                                            color: Colors.white.withOpacity(0.10),
                                          ),
                                        ),
                                        padding: const EdgeInsets.all(10),
                                        child: _pickedBytes != null
                                            ? ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                child: Image.memory(
                                                  _pickedBytes!,
                                                  fit: BoxFit.contain,
                                                ),
                                              )
                                            : NetworkImageBox(
                                                url: _imageC.text.trim(),
                                              ),
                                      ),
                                      const SizedBox(height: 12),

                                      // Tombol image_picker
                                      Wrap(
                                        alignment: WrapAlignment.center,
                                        spacing: 8,
                                        runSpacing: 6,
                                        children: [
                                          OutlinedButton.icon(
                                            onPressed: () =>
                                                _pickImage(ImageSource.gallery),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: const Color(0xFFE5B8C8),
                                              backgroundColor:
                                                  Colors.white.withOpacity(0.05),
                                              side: BorderSide(
                                                color: Colors.white.withOpacity(0.16),
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(14),
                                              ),
                                            ),
                                            icon: const Icon(
                                              Icons.photo_library_outlined,
                                              size: 18,
                                            ),
                                            label: const Text('Galeri'),
                                          ),
                                          if (!kIsWeb) // kamera tidak tersedia di Chrome
                                            OutlinedButton.icon(
                                              onPressed: () =>
                                                  _pickImage(ImageSource.camera),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor:
                                                    const Color(0xFFE5B8C8),
                                                backgroundColor:
                                                    Colors.white.withOpacity(0.05),
                                                side: BorderSide(
                                                  color: Colors.white
                                                      .withOpacity(0.16),
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                ),
                                              ),
                                              icon: const Icon(
                                                Icons.photo_camera_outlined,
                                                size: 18,
                                              ),
                                              label: const Text('Kamera'),
                                            ),
                                          if (_pickedImage != null)
                                            TextButton.icon(
                                              onPressed: _clearPicked,
                                              style: TextButton.styleFrom(
                                                foregroundColor:
                                                    const Color(0xFFFF8FA3),
                                              ),
                                              icon: const Icon(
                                                Icons.close_rounded,
                                                size: 18,
                                              ),
                                              label: const Text('Batal pilih'),
                                            ),
                                        ],
                                      ),

                                      if (_pickedImage != null) ...[
                                        const SizedBox(height: 6),
                                        Text(
                                          'Foto dipilih: ${_pickedImage!.name}',
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.white.withOpacity(0.58),
                                          ),
                                        ),
                                      ],

                                      // tanggal dibuat (intl) saat edit
                                      if (_isEdit &&
                                          widget.args.card!.createdAt != null) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          'Dibuat: ${DateFormat('EEEE, d MMMM yyyy • HH:mm', 'id_ID').format(widget.args.card!.createdAt!)}',
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.white.withOpacity(0.52),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 16),

                                // Card Form Input
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF17141B).withOpacity(0.94),
                                    borderRadius: BorderRadius.circular(26),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.10),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.45),
                                        blurRadius: 28,
                                        offset: const Offset(0, 14),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      // ---------- DROPDOWN FAKSI (data dari Tabel 1) ----------
                                      Text(
                                        'Faksi',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13.5,
                                          color: Colors.white.withOpacity(0.85),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      if (_factionError != null)
                                        Text(
                                          _factionError!,
                                          style: const TextStyle(
                                            color: Color(0xFFFF8FA3),
                                            fontSize: 13,
                                          ),
                                        )
                                      else if (_factions.isEmpty)
                                        Container(
                                          padding: const EdgeInsets.all(14),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFF7A90)
                                                .withOpacity(0.10),
                                            borderRadius: BorderRadius.circular(16),
                                            border: Border.all(
                                              color: const Color(0xFFFF7A90)
                                                  .withOpacity(0.35),
                                            ),
                                          ),
                                          child: const Text(
                                            'Kamu belum punya faksi. Buat faksi dulu di menu Koleksi > tab Faksi.',
                                            style: TextStyle(
                                              color: Color(0xFFFF8FA3),
                                              fontSize: 13,
                                            ),
                                          ),
                                        )
                                      else
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.06),
                                            borderRadius: BorderRadius.circular(18),
                                            border: Border.all(
                                              color: Colors.white.withOpacity(0.12),
                                            ),
                                          ),
                                          child: DropdownButton<int>(
                                            isExpanded: true,
                                            underline: const SizedBox(),
                                            dropdownColor: const Color(0xFF1F1A24),
                                            iconEnabledColor:
                                                const Color(0xFFE5B8C8),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 14.5,
                                            ),
                                            value: _selectedFactionId,
                                            hint: Text(
                                              'Pilih Faksi',
                                              style: TextStyle(
                                                color: Colors.white.withOpacity(0.45),
                                              ),
                                            ),
                                            items: _factions
                                                .map(
                                                  (d) => DropdownMenuItem<int>(
                                                    value: d.id,
                                                    child: Text(
                                                      d.name,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                )
                                                .toList(),
                                            onChanged: (v) => setState(
                                              () => _selectedFactionId = v,
                                            ),
                                          ),
                                        ),

                                      const SizedBox(height: 16),

                                      TextFormField(
                                        controller: _titleC,
                                        style: const TextStyle(color: Colors.white),
                                        cursorColor: const Color(0xFFE5B8C8),
                                        decoration: _fieldDecoration(
                                          label: 'Judul / Nama Karakter',
                                          prefixIcon: Icons.title_rounded,
                                        ),
                                        validator: (v) =>
                                            (v == null || v.trim().isEmpty)
                                                ? 'Judul wajib diisi'
                                                : null,
                                      ),

                                      const SizedBox(height: 16),

                                      Row(
                                        children: [
                                          Expanded(
                                            child: TextFormField(
                                              controller: _raceC,
                                              style: const TextStyle(
                                                color: Colors.white,
                                              ),
                                              cursorColor: const Color(0xFFE5B8C8),
                                              decoration: _fieldDecoration(
                                                label: 'Ras',
                                                prefixIcon: Icons.public_rounded,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: TextFormField(
                                              controller: _kiC,
                                              style: const TextStyle(
                                                color: Colors.white,
                                              ),
                                              cursorColor: const Color(0xFFE5B8C8),
                                              decoration: _fieldDecoration(
                                                label: 'Ki',
                                                prefixIcon: Icons.bolt_rounded,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 16),

                                      TextFormField(
                                        controller: _notesC,
                                        maxLines: 3,
                                        style: const TextStyle(color: Colors.white),
                                        cursorColor: const Color(0xFFE5B8C8),
                                        decoration: _fieldDecoration(
                                          label: 'Catatan',
                                          prefixIcon: Icons.notes_rounded,
                                        ),
                                      ),

                                      const SizedBox(height: 16),

                                      TextFormField(
                                        controller: _imageC,
                                        enabled: _pickedImage == null,
                                        style: TextStyle(
                                          color: _pickedImage == null
                                              ? Colors.white
                                              : Colors.white.withOpacity(0.45),
                                        ),
                                        cursorColor: const Color(0xFFE5B8C8),
                                        decoration: _fieldDecoration(
                                          label: 'URL Foto (opsional)',
                                          prefixIcon: Icons.image_outlined,
                                          helperText: _pickedImage != null
                                              ? 'Foto dari galeri/kamera akan diupload'
                                              : 'Atau pilih foto lewat tombol Galeri/Kamera',
                                        ),
                                      ),

                                      const SizedBox(height: 24),

                                      SizedBox(
                                        height: 52,
                                        child: ElevatedButton.icon(
                                          onPressed:
                                              (_saving || _factions.isEmpty)
                                                  ? null
                                                  : _save,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(0xFFE2B4C4),
                                            foregroundColor: const Color(0xFF141017),
                                            disabledBackgroundColor:
                                                const Color(0xFFE2B4C4)
                                                    .withOpacity(0.35),
                                            disabledForegroundColor:
                                                const Color(0xFF141017)
                                                    .withOpacity(0.55),
                                            elevation: 0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(18),
                                            ),
                                          ),
                                          icon: _saving
                                              ? const SizedBox(
                                                  width: 18,
                                                  height: 18,
                                                  child: CircularProgressIndicator(
                                                    color: Color(0xFF141017),
                                                    strokeWidth: 2.2,
                                                  ),
                                                )
                                              : const Icon(Icons.save_rounded),
                                          label: Text(
                                            _isEdit
                                                ? 'SIMPAN PERUBAHAN'
                                                : 'SIMPAN KARTU',
                                            style: const TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.3,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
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