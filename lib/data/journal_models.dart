import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:lumeno/data/models.dart';

enum AttachmentType { photo, voice, drawing }

class Attachment {
  const Attachment(this.type, this.file);
  final AttachmentType type;
  final String file; 

  Map<String, dynamic> toJson() => {'type': type.name, 'file': file};

  factory Attachment.fromJson(Map<String, dynamic> j) => Attachment(
        AttachmentType.values.byName(j['type'] as String),
        j['file'] as String,
      );
}

class JournalEntry {
  JournalEntry({
    required this.id,
    required this.createdAt,
    this.text = '',
    this.mood,
    this.prompt,
    List<Attachment>? attachments,
  }) : attachments = attachments ?? [];

  final String id;
  final DateTime createdAt;
  String text;
  String? mood;
  String? prompt;
  List<Attachment> attachments;

  Iterable<Attachment> ofType(AttachmentType t) =>
      attachments.where((a) => a.type == t);

  Map<String, dynamic> toJson() => {
        'createdAt': Timestamp.fromDate(createdAt),
        'date': keyOf(createdAt),
        'text': text,
        'mood': mood,
        'prompt': prompt,
        'attachments': attachments.map((a) => a.toJson()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  factory JournalEntry.fromJson(String id, Map<String, dynamic> j) => JournalEntry(
        id: id,
        createdAt: (j['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        text: j['text'] as String? ?? '',
        mood: j['mood'] as String?,
        prompt: j['prompt'] as String?,
        attachments: ((j['attachments'] as List?) ?? [])
            .map((a) => Attachment.fromJson(Map<String, dynamic>.from(a as Map)))
            .toList(),
      );

  JournalEntry copy() => JournalEntry(
        id: id,
        createdAt: createdAt,
        text: text,
        mood: mood,
        prompt: prompt,
        attachments: [...attachments],
      );
}