class UserModel {
  final int id;
  final String name;
  final String email;
  final int factionsCount;
  final int cardsCount;
  final DateTime? createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.factionsCount = 0,
    this.cardsCount = 0,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      factionsCount: json['factions_count'] ?? 0,
      cardsCount: json['character_cards_count'] ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])?.toLocal()
          : null,
    );
  }
}
