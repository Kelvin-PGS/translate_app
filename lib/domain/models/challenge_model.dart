/// Represents one multiple-choice challenge question.
class ChallengeModel {
  const ChallengeModel({
    required this.id,
    required this.sourceWord,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.options,
    required this.correctAnswer,
    this.hint,
  });

  final String id;
  final String sourceWord;
  final String sourceLanguage;
  final String targetLanguage;
  final List<String> options;  // 4 answer choices
  final String correctAnswer;
  final String? hint;

  bool isCorrect(String answer) => answer == correctAnswer;

  @override
  String toString() => 'ChallengeModel(id: $id, word: $sourceWord)';
}

/// Static seed data for challenges. 
/// In the future, this can be fetched from an API or local database.
class ChallengeRepository {
  ChallengeRepository._();

  static final List<ChallengeModel> indonesianToEnglish = [
    const ChallengeModel(
      id: 'id_en_001',
      sourceWord: 'Kucing',
      sourceLanguage: 'id',
      targetLanguage: 'en',
      options: ['Dog', 'Cat', 'Bird', 'Fish'],
      correctAnswer: 'Cat',
      hint: 'A furry pet that says "meow"',
    ),
    const ChallengeModel(
      id: 'id_en_002',
      sourceWord: 'Buku',
      sourceLanguage: 'id',
      targetLanguage: 'en',
      options: ['Pen', 'Pencil', 'Book', 'Notebook'],
      correctAnswer: 'Book',
      hint: 'You read this',
    ),
    const ChallengeModel(
      id: 'id_en_003',
      sourceWord: 'Rumah',
      sourceLanguage: 'id',
      targetLanguage: 'en',
      options: ['School', 'Office', 'Market', 'House'],
      correctAnswer: 'House',
      hint: 'A place where you live',
    ),
    const ChallengeModel(
      id: 'id_en_004',
      sourceWord: 'Langit',
      sourceLanguage: 'id',
      targetLanguage: 'en',
      options: ['Ocean', 'Sky', 'Mountain', 'River'],
      correctAnswer: 'Sky',
      hint: 'Look up outside',
    ),
    const ChallengeModel(
      id: 'id_en_005',
      sourceWord: 'Belajar',
      sourceLanguage: 'id',
      targetLanguage: 'en',
      options: ['Play', 'Sleep', 'Learn', 'Eat'],
      correctAnswer: 'Learn',
      hint: 'What you do at school',
    ),
    const ChallengeModel(
      id: 'id_en_006',
      sourceWord: 'Senyum',
      sourceLanguage: 'id',
      targetLanguage: 'en',
      options: ['Cry', 'Smile', 'Laugh', 'Frown'],
      correctAnswer: 'Smile',
      hint: 'Happy facial expression',
    ),
    const ChallengeModel(
      id: 'id_en_007',
      sourceWord: 'Jendela',
      sourceLanguage: 'id',
      targetLanguage: 'en',
      options: ['Door', 'Window', 'Wall', 'Floor'],
      correctAnswer: 'Window',
      hint: 'Glass panel in a building',
    ),
    const ChallengeModel(
      id: 'id_en_008',
      sourceWord: 'Bunga',
      sourceLanguage: 'id',
      targetLanguage: 'en',
      options: ['Tree', 'Grass', 'Flower', 'Leaf'],
      correctAnswer: 'Flower',
      hint: 'Colorful plant part',
    ),
  ];
}
