class Question {
  final int id;
  final int topicId;
  final int qnum;
  final String title;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;
  final String answer;
  final bool mandatory;
  final String status;

  Question({
    this.id = 0,
    required this.topicId,
    required this.qnum,
    required this.title,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.answer,
    this.mandatory = false,
    required this.status,
  });

  factory Question.fromMap(Map<String, dynamic> map) {
    return Question(
      id: map['id'] ?? 0,
      topicId: map['topic_id'] ?? 0,
      qnum: map['qnum'] ?? 0,
      title: map['title'] ?? '',
      optionA: map['option_a'] ?? '',
      optionB: map['option_b'] ?? '',
      optionC: map['option_c'] ?? '',
      optionD: map['option_d'] ?? '',
      answer: map['answer'] ?? '',
      mandatory: (map['mandatory'] ?? 0) == 1,
      status: map['status'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'topic_id': topicId,
      'qnum': qnum,
      'title': title,
      'option_a': optionA,
      'option_b': optionB,
      'option_c': optionC,
      'option_d': optionD,
      'answer': answer,
      'mandatory': mandatory ? 1 : 0,
      'status': status,
    };
  }
}
