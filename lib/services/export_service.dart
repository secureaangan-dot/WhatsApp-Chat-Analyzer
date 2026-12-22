import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/chat_message.dart';

class ExportService {
  Future<void> exportTxt(List<ChatMessage> messages) async {
    final text = messages.map((m) {
      final who = m.sender.isEmpty ? '' : '${m.sender}: ';
      return '${ChatMessage.format(m.dateTime)} - $who${m.message}';
    }).join('\n');
    final file = await _file('chat_filtered.txt');
    await file.writeAsString(text, flush: true);
    await _share(file);
  }

  Future<void> exportExcel(List<ChatMessage> messages) async {
    final excel = Excel.createExcel();
    final sheet = excel['Chat'];
    excel.delete('Sheet1');
    sheet.appendRow([TextCellValue('Date Time'), TextCellValue('Sender'), TextCellValue('Message')]);
    for (final m in messages) {
      sheet.appendRow([
        TextCellValue(ChatMessage.format(m.dateTime)),
        TextCellValue(m.sender),
        TextCellValue(m.message),
      ]);
    }
    final file = await _file('chat_filtered.xlsx');
    await file.writeAsBytes(excel.encode()!, flush: true);
    await _share(file);
  }

  Future<File> _file(String name) async =>
      File('${(await getTemporaryDirectory()).path}/$name');

  Future<void> _share(File file) async {
    await Share.shareXFiles([XFile(file.path)]);
  }
}
