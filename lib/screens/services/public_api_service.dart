import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:ujian_uts_azis/constants/api_constants.dart';
import 'package:ujian_uts_azis/models/character_model.dart';

class PublicApiService {
  Future<List<CharacterModel>> getCharacters() async {
    final res = await http
        .get(Uri.parse(ApiConstant.charactersUrl))
        .timeout(const Duration(seconds: 15));

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      final List items = body['items'];
      return items.map((e) => CharacterModel.fromJson(e)).toList();
    }
    throw Exception('Gagal memuat karakter (${res.statusCode})');
  }
}
