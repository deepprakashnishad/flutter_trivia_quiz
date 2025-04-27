enum HistoryStatus { win, lose, draw, pending }

class HistoryEntry {
  final String roundTitle;
  final String category;
  final DateTime date;
  final double amount;
  final HistoryStatus status;

  HistoryEntry({
    required this.roundTitle,
    required this.category,
    required this.date,
    required this.amount,
    required this.status,
  });
}