import 'package:flutter_test/flutter_test.dart';
import 'package:whatsapp_chat_analyzer/services/analysis_service.dart';
import 'package:whatsapp_chat_analyzer/services/whatsapp_parser.dart';

void main() {
  test('parses multiline messages and filters by date and time', () {
    final all = WhatsAppParser.parse('20/12/23, 4:48 pm - Sunil: First\nsecond\n'
        '21/12/23, 12:05 am - Amol: Hi');
    expect(all.length, 2);
    expect(all.first.message, 'First\nsecond');
    expect(all.last.dateTime, DateTime(2023, 12, 21, 0, 5));
    final out = AnalysisService.filter(all, DateTime(2023, 12, 20, 17), null);
    expect(out.single.sender, 'Amol');
  });
}
