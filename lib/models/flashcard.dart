class Flashcard {
  final int? id;
  final String deckId;
  final String question;
  final String answer;
  bool conocida;

  Flashcard({
    this.id,
    required this.deckId,
    required this.question,
    required this.answer,
    this.conocida = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'deckId': deckId,
      'question': question,
      'answer': answer,
      'conocida': conocida ? 1 : 0,
    };
  }

  factory Flashcard.fromMap(Map<String, dynamic> map) {
    return Flashcard(
      id: map['id'],
      deckId: map['deckId'],
      question: map['question'],
      answer: map['answer'],
      conocida: map['conocida'] == 1,
    );
  }
}

class Deck {
  final String id;
  final String title;
  final String topic;
  final DateTime createdAt;
  int totalCards;
  int knownCards;

  Deck({
    required this.id,
    required this.title,
    required this.topic,
    required this.createdAt,
    this.totalCards = 0,
    this.knownCards = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'topic': topic,
      'createdAt': createdAt.toIso8601String(),
      'totalCards': totalCards,
      'knownCards': knownCards,
    };
  }

  factory Deck.fromMap(Map<String, dynamic> map) {
    return Deck(
      id: map['id'],
      title: map['title'],
      topic: map['topic'],
      createdAt: DateTime.parse(map['createdAt']),
      totalCards: map['totalCards'],
      knownCards: map['knownCards'],
    );
  }
}
