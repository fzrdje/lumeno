enum MoodGroup { good, neutral, low }

class Mood {
  const Mood(this.id, this.label, this.group);
  final String id, label;
  final MoodGroup group;
}

const moods = <Mood>[
  Mood('happy', 'Happy', MoodGroup.good),
  Mood('enthusiastic', 'Enthusiastic', MoodGroup.good),
  Mood('calm', 'Calm', MoodGroup.good),
  Mood('grateful', 'Grateful', MoodGroup.good),
  Mood('loved', 'Loved', MoodGroup.good),
  Mood('okay', 'Okay', MoodGroup.neutral),
  Mood('tired', 'Tired', MoodGroup.neutral),
  Mood('sad', 'Sad', MoodGroup.low),
  Mood('anxious', 'Anxious', MoodGroup.low),
  Mood('angry', 'Angry', MoodGroup.low),
  Mood('lonely', 'Lonely', MoodGroup.low),
  Mood('stressed', 'Stressed', MoodGroup.low),
  Mood('depressed', 'Depressed', MoodGroup.low),
];

Mood? moodById(String? id) {
  for (final m in moods) {
    if (m.id == id) return m;
  }
  return null;
}