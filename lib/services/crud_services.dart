import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:ujian_uts_azis/constants/api_constants.dart';
import 'package:ujian_uts_azis/models/character_card_model.dart';
import 'package:ujian_uts_azis/models/faction_model.dart';
import 'package:ujian_uts_azis/services/auth_service.dart';

/// CRUD untuk Tabel 1 (factions) dan Tabel 2 (character_cards)
class CrudService {
  Uri _url(String path) => Uri.parse(ApiConstant.baseUrlLaravel + path);

  void _check(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(AuthService.parseError(res));
    }
  }

  // ===================== FACTION (TABEL 1) =====================
  Future<List<FactionModel>> getFactions() async {
    final res = await http.get(_url(ApiConstant.factions),
        headers: await AuthService.headers());
    _check(res);
    final List data = jsonDecode(res.body);
    return data.map((e) => FactionModel.fromJson(e)).toList();
  }

  Future<void> createFaction(String name, String? description) async {
    final res = await http.post(
      _url(ApiConstant.factions),
      headers: await AuthService.headers(),
      body: jsonEncode({'name': name, 'description': description}),
    );
    _check(res);
  }

  Future<void> updateFaction(int id, String name, String? description) async {
    final res = await http.put(
      _url('${ApiConstant.factions}/$id'),
      headers: await AuthService.headers(),
      body: jsonEncode({'name': name, 'description': description}),
    );
    _check(res);
  }

  Future<void> deleteFaction(int id) async {
    final res = await http.delete(_url('${ApiConstant.factions}/$id'),
        headers: await AuthService.headers());
    _check(res);
  }

  // ===================== CHARACTER CARD (TABEL 2) =====================
  /// [factionId] opsional untuk filter berdasarkan faksi
  Future<List<CharacterCardModel>> getCards({int? factionId}) async {
    final path = factionId == null
        ? ApiConstant.characterCards
        : '${ApiConstant.characterCards}?faction_id=$factionId';
    final res = await http.get(_url(path), headers: await AuthService.headers());
    _check(res);
    final List data = jsonDecode(res.body);
    return data.map((e) => CharacterCardModel.fromJson(e)).toList();
  }

  /// Kirim kartu sebagai multipart/form-data agar bisa sekalian upload foto.
  /// [image] = file dari image_picker (opsional).
  /// Untuk UPDATE: PHP tidak membaca file pada request PUT, jadi kirim POST
  /// + field `_method=PUT` (method spoofing Laravel).
  Future<void> _sendCard({
    required String path,
    required bool isUpdate,
    required int factionId,
    required String title,
    String? race,
    String? ki,
    String? notes,
    String? imageUrl,
    XFile? image,
  }) async {
    final request = http.MultipartRequest('POST', _url(path));

    // header token (tanpa Content-Type, diisi otomatis oleh MultipartRequest)
    final headers = await AuthService.headers();
    headers.remove('Content-Type');
    request.headers.addAll(headers);

    // string kosong otomatis jadi null di Laravel (ConvertEmptyStringsToNull)
    request.fields.addAll({
      if (isUpdate) '_method': 'PUT',
      'faction_id': factionId.toString(),
      'title': title,
      'race': race ?? '',
      'ki': ki ?? '',
      'notes': notes ?? '',
      'image_url': imageUrl ?? '',
    });

    if (image != null) {
      // readAsBytes -> jalan di Android maupun Chrome (web)
      request.files.add(http.MultipartFile.fromBytes(
        'image',
        await image.readAsBytes(),
        filename: image.name,
      ));
    }

    final streamed = await request.send();
    _check(await http.Response.fromStream(streamed));
  }

  Future<void> createCard({
    required int factionId,
    required String title,
    String? race,
    String? ki,
    String? notes,
    String? imageUrl,
    XFile? image,
  }) =>
      _sendCard(
        path: ApiConstant.characterCards,
        isUpdate: false,
        factionId: factionId,
        title: title,
        race: race,
        ki: ki,
        notes: notes,
        imageUrl: imageUrl,
        image: image,
      );

  Future<void> updateCard({
    required int id,
    required int factionId,
    required String title,
    String? race,
    String? ki,
    String? notes,
    String? imageUrl,
    XFile? image,
  }) =>
      _sendCard(
        path: '${ApiConstant.characterCards}/$id',
        isUpdate: true,
        factionId: factionId,
        title: title,
        race: race,
        ki: ki,
        notes: notes,
        imageUrl: imageUrl,
        image: image,
      );

  Future<void> deleteCard(int id) async {
    final res = await http.delete(_url('${ApiConstant.characterCards}/$id'),
        headers: await AuthService.headers());
    _check(res);
  }
}
