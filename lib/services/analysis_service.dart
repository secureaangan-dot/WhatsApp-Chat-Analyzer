import '../models/chat_message.dart';

class AnalysisService {
  /// Both ends inclusive, to the minute.
  static List<ChatMessage> filter(List<ChatMessage> messages, DateTime? from, DateTime? to) =>
      messages.where((m) =>
          (from == null || !m.dateTime.isBefore(from)) &&
          (to == null || !m.dateTime.isAfter(to))).toList();
}
