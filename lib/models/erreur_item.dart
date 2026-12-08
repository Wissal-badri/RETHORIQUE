import 'exercice.dart';

class ErreurItem {
  final String key; // "${exerciceId}_$questionIndex"
  final String leconId;
  final String leconTitre;
  final String niveauCode;
  final String niveauLibelle;
  final String competence;
  final String exerciceId;
  final String exerciceType;
  final int questionIndex;
  final Question question;
  final String reponseEleve;
  final String bonneReponse;
  final String explication;
  final int consecutiveSuccesses;
  final String lastDate;

  ErreurItem({
    required this.key,
    required this.leconId,
    required this.leconTitre,
    required this.niveauCode,
    required this.niveauLibelle,
    required this.competence,
    required this.exerciceId,
    required this.exerciceType,
    required this.questionIndex,
    required this.question,
    required this.reponseEleve,
    required this.bonneReponse,
    required this.explication,
    this.consecutiveSuccesses = 0,
    required this.lastDate,
  });

  ErreurItem copyWith({
    String? reponseEleve,
    int? consecutiveSuccesses,
    String? lastDate,
  }) {
    return ErreurItem(
      key: key,
      leconId: leconId,
      leconTitre: leconTitre,
      niveauCode: niveauCode,
      niveauLibelle: niveauLibelle,
      competence: competence,
      exerciceId: exerciceId,
      exerciceType: exerciceType,
      questionIndex: questionIndex,
      question: question,
      reponseEleve: reponseEleve ?? this.reponseEleve,
      bonneReponse: bonneReponse,
      explication: explication,
      consecutiveSuccesses: consecutiveSuccesses ?? this.consecutiveSuccesses,
      lastDate: lastDate ?? this.lastDate,
    );
  }

  factory ErreurItem.fromJson(Map<String, dynamic> json) {
    return ErreurItem(
      key: json['key'] as String? ?? '',
      leconId: json['leconId'] as String? ?? '',
      leconTitre: json['leconTitre'] as String? ?? '',
      niveauCode: json['niveauCode'] as String? ?? '',
      niveauLibelle: json['niveauLibelle'] as String? ?? '',
      competence: json['competence'] as String? ?? 'grammaire',
      exerciceId: json['exerciceId'] as String? ?? '',
      exerciceType: json['exerciceType'] as String? ?? 'qcm',
      questionIndex: (json['questionIndex'] as num?)?.toInt() ?? 0,
      question: Question.fromJson(json['question'] as Map<String, dynamic>),
      reponseEleve: json['reponseEleve'] as String? ?? '',
      bonneReponse: json['bonneReponse'] as String? ?? '',
      explication: json['explication'] as String? ?? '',
      consecutiveSuccesses: (json['consecutiveSuccesses'] as num?)?.toInt() ?? 0,
      lastDate: json['lastDate'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'key': key,
        'leconId': leconId,
        'leconTitre': leconTitre,
        'niveauCode': niveauCode,
        'niveauLibelle': niveauLibelle,
        'competence': competence,
        'exerciceId': exerciceId,
        'exerciceType': exerciceType,
        'questionIndex': questionIndex,
        'question': question.toJson(),
        'reponseEleve': reponseEleve,
        'bonneReponse': bonneReponse,
        'explication': explication,
        'consecutiveSuccesses': consecutiveSuccesses,
        'lastDate': lastDate,
      };
}
