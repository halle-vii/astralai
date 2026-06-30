class TarotCard {
  final String name;
  final String meaning;
  final String reversedMeaning;
  final String imagePath;
  bool isReversed;

  TarotCard({
    required this.name,
    required this.meaning,
    required this.reversedMeaning,
    required this.imagePath,
    this.isReversed = false,
  });
}
