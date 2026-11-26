/// Model data Public API: https://dragonball-api.com/api/characters
class CharacterModel {
  final int id;
  final String name;
  final String ki;
  final String maxKi;
  final String race;
  final String gender;
  final String description;
  final String image;
  final String affiliation;

  CharacterModel({
    required this.id,
    required this.name,
    required this.ki,
    required this.maxKi,
    required this.race,
    required this.gender,
    required this.description,
    required this.image,
    required this.affiliation,
  });

  factory CharacterModel.fromJson(Map<String, dynamic> json) {
    return CharacterModel(
      id: json['id'],
      name: json['name'] ?? '-',
      ki: (json['ki'] ?? '-').toString().trim(),
      maxKi: (json['maxKi'] ?? '-').toString().trim(),
      race: json['race'] ?? '-',
      gender: json['gender'] ?? '-',
      description: json['description'] ?? '',
      // encodeFull: ada URL gambar yang mengandung spasi
      image: Uri.encodeFull(json['image'] ?? ''),
      affiliation: json['affiliation'] ?? '-',
    );
  }
}
