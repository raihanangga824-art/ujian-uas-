/// Model Tabel 2 (anak) : character_cards -> berelasi ke factions lewat factionId
class CharacterCardModel {
  final int id;
  final int factionId;
  final String title; // nama karakter
  final String? race;
  final String? ki;
  final String? notes;
  final String? imageUrl;
  final String? factionName;
  final DateTime? createdAt; // diformat pakai intl (DateFormat)

  CharacterCardModel({
    this.createdAt,
    required this.id,
    required this.factionId,
    required this.title,
    this.race,
    this.ki,
    this.notes,
    this.imageUrl,
    this.factionName,
  });

  factory CharacterCardModel.fromJson(Map<String, dynamic> json) {
    return CharacterCardModel(
      id: json['id'],
      factionId: int.parse(json['faction_id'].toString()),
      title: json['title'] ?? '',
      race: json['race'],
      ki: json['ki'],
      notes: json['notes'],
      imageUrl: json['image_url'],
      factionName: json['faction'] != null ? json['faction']['name'] : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])?.toLocal()
          : null,
    );
  }
}
