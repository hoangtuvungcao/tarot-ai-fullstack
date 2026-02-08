class TarotCard {
  final String name;
  final String number;
  final String arcana;
  final String? suit;
  final String img;

  TarotCard({
    required this.name,
    required this.number,
    required this.arcana,
    this.suit,
    required this.img,
  });

  factory TarotCard.fromJson(Map<String, dynamic> json) {
    return TarotCard(
      name: json['name'],
      number: json['number'],
      arcana: json['arcana'],
      suit: json['suit'],
      img: json['img'],
    );
  }
}

class TarotReading {
  final List<TarotCard> cards;
  final String interpretation;

  TarotReading({required this.cards, required this.interpretation});

  factory TarotReading.fromJson(Map<String, dynamic> json) {
    return TarotReading(
      cards: (json['cards'] as List)
          .map((cardJson) => TarotCard.fromJson(cardJson))
          .toList(),
      interpretation: json['interpretation'],
    );
  }
}
