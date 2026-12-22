import '../models/chat_message.dart';

class WhatsAppParser {
  // Android export: 20/12/23, 4:48 pm - Sender: message
  static final RegExp _line = RegExp(
    r'^\u200e?(\d{1,2})[/-](\d{1,2})[/-](\d{2,4}),?\s+(\d{1,2}):(\d{2})\s*([ap]\.?m\.?)?\s+-\s+(.*)$',
    caseSensitive: false,
  );

  static List<ChatMessage> parse(String input) {
    final lines = input.split(RegExp(r'\r\n|\r|\n'));
    final matches = [for (final l in lines) _line.firstMatch(l)];
    // One date order for the whole file: month/day only if a second part exceeds 12.
    final monthFirst = matches.any((m) => m != null && int.parse(m.group(2)!) > 12);

    final messages = <ChatMessage>[];
    for (var i = 0; i < lines.length; i++) {
      final m = matches[i];
      if (m == null) {
        if (messages.isNotEmpty) messages.last.message += '\n${lines[i]}';
        continue;
      }
      final a = int.parse(m.group(1)!), b = int.parse(m.group(2)!);
      var year = int.parse(m.group(3)!);
      if (year < 100) year += 2000;
      var hour = int.parse(m.group(4)!);
      final ap = m.group(6)?.toLowerCase();
      if (ap != null) hour = hour % 12 + (ap.startsWith('p') ? 12 : 0);
      final rest = m.group(7)!;
      final sep = rest.indexOf(': ');
      messages.add(ChatMessage(
        dateTime: DateTime(year, monthFirst ? a : b, monthFirst ? b : a, hour, int.parse(m.group(5)!)),
        sender: sep > 0 ? rest.substring(0, sep) : '',
        message: sep > 0 ? rest.substring(sep + 2) : rest,
      ));
    }
    return messages;
  }
}
