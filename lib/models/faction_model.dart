/// Model Tabel 1 (induk) : factions
class FactionModel {
  final int id;
  final String name;
  final String? description;
  final int cardsCount;

  FactionModel({
    required this.id,
    required this.name,
    this.description,
    this.cardsCount = 0,
  });

  factory FactionModel.fromJson(Map<String, dynamic> json) {
    return FactionModel(
      id: json['id'],
      name: json['name'] ?? '',
      description: json['description'],
      cardsCount: json['character_cards_count'] ?? 0,
    );
  }
}
