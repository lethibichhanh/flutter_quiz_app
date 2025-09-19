class Question {
  final int? id;
  final int qnum;
  final int topicId;
  final String title;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;
  final String answer;
  final bool mandatory;
  final String status;
  final String? imagePath;

  Question({
    this.id,
    required this.qnum,
    required this.topicId,
    required this.title,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.answer,
    required this.mandatory,
    required this.status,
    this.imagePath,
  });

  factory Question.fromMap(Map<String, dynamic> map) {
    return Question(
      id: map['id'] as int?,
      qnum: map['qnum'] as int,
      topicId: map['topic_id'] as int,
      title: map['title'] as String? ?? '',
      optionA: map['option_a'] as String? ?? '',
      optionB: map['option_b'] as String? ?? '',
      optionC: map['option_c'] as String? ?? '',
      optionD: map['option_d'] as String? ?? '',
      answer: (map['answer'] as String? ?? '').toUpperCase(),
      mandatory: (map['mandatory'] as int? ?? 0) == 1,
      status: map['status'] as String? ?? 'active',
      imagePath: map['image_path'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'qnum': qnum,
      'topic_id': topicId,
      'title': title,
      'option_a': optionA,
      'option_b': optionB,
      'option_c': optionC,
      'option_d': optionD,
      'answer': answer.toUpperCase(),
      'mandatory': mandatory ? 1 : 0,
      'status': status,
      'image_path': imagePath,
    };
  }
}