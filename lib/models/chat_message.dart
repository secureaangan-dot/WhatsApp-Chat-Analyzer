class ChatMessage {
  ChatMessage({required this.dateTime, required this.sender, required this.message});

  final DateTime dateTime;
  final String sender; // empty for system lines
  String message;

  static String _two(int n) => n.toString().padLeft(2, '0');
  static String format(DateTime d) =>
      '${_two(d.day)}/${_two(d.month)}/${d.year} ${_two(d.hour)}:${_two(d.minute)}';
}
