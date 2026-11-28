class Game {
  const Game({
    required this.id,
    required this.title,
    required this.sport,
    required this.hostName,
    required this.dateLabel,
    required this.timeLabel,
    required this.venueName,
    required this.locality,
    required this.slotsLeft,
    required this.totalSlots,
    required this.level,
    this.isHosted = false,
    this.isJoined = false,
  });

  final String id;
  final String title;
  final String sport;
  final String hostName;
  final String dateLabel;
  final String timeLabel;
  final String venueName;
  final String locality;
  final int slotsLeft;
  final int totalSlots;
  final String level;
  final bool isHosted;
  final bool isJoined;

  bool get hasSlots => slotsLeft > 0;
  String get slotsLabel => '$slotsLeft/$totalSlots spots';
}
