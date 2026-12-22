import 'dart:convert';
import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';

class ImportService {
  Future<String?> pickChatText() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip', 'txt'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.first;
    final bytes = file.bytes;
    if (bytes == null) throw Exception('Could not read selected file.');
    if (file.extension?.toLowerCase() == 'txt') return _decode(bytes);
    final archive = ZipDecoder().decodeBytes(bytes);
    final candidates = archive.files.where((f) =>
      f.isFile && f.name.toLowerCase().endsWith('.txt')).toList();
    if (candidates.isEmpty) throw Exception('No TXT chat file found in ZIP.');
    // WhatsApp export ZIP usually contains one chat TXT plus VCF contacts.
    final entry = candidates.first;
    final content = entry.content;
    if (content is List<int>) return _decode(content);
    throw Exception('Unsupported TXT entry in ZIP.');
  }

  String _decode(List<int> bytes) {
    try { return utf8.decode(bytes, allowMalformed: true); }
    catch (_) { return latin1.decode(bytes); }
  }
}
