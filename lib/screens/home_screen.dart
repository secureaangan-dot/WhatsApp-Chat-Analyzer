import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../services/analysis_service.dart';
import '../services/export_service.dart';
import '../services/import_service.dart';
import '../services/whatsapp_parser.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _importer = ImportService();
  final _exporter = ExportService();
  List<ChatMessage> _messages = [], _filtered = [];
  DateTime? _from, _to;
  bool _busy = false;

  Future<void> _run(Future<void> Function() task) async {
    setState(() => _busy = true);
    try {
      await task();
    } catch (e) {
      if (mounted) _show('Error: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() => _run(() async {
        final text = await _importer.pickChatText();
        if (text == null) return;
        _messages = await compute(WhatsAppParser.parse, text);
        _from = _to = null;
        _filtered = _messages;
        if (_messages.isEmpty && mounted) _show('No messages found. Check the export format.');
      });

  Future<void> _pick(bool isFrom) async {
    final current = (isFrom ? _from : _to) ??
        (_messages.isEmpty ? DateTime.now() : (isFrom ? _messages.first : _messages.last).dateTime);
    final date = await showDatePicker(
        context: context, initialDate: current, firstDate: DateTime(2000), lastDate: DateTime(2100));
    if (date == null || !mounted) return;
    final time = await showTimePicker(
        context: context,
        initialTime: isFrom ? const TimeOfDay(hour: 0, minute: 0) : const TimeOfDay(hour: 23, minute: 59));
    if (time == null || !mounted) return;
    setState(() {
      final value = DateTime(date.year, date.month, date.day, time.hour, time.minute);
      if (isFrom) {
        _from = value;
      } else {
        _to = value;
      }
      _filtered = AnalysisService.filter(_messages, _from, _to);
    });
  }

  void _show(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Widget _range(String label, DateTime? value, bool isFrom) => OutlinedButton(
        onPressed: _messages.isEmpty ? null : () => _pick(isFrom),
        child: Text('$label: ${value == null ? 'All' : ChatMessage.format(value)}'),
      );

  @override
  Widget build(BuildContext context) {
    final canExport = _filtered.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Chat Filter')),
      body: SafeArea(
        child: _busy
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  FilledButton(onPressed: _import, child: const Text('Add chat (ZIP / TXT)')),
                  _range('From', _from, true),
                  _range('To', _to, false),
                  TextButton(
                    onPressed: () => setState(() {
                      _from = _to = null;
                      _filtered = _messages;
                    }),
                    child: const Text('Clear filter'),
                  ),
                  Text('Messages: ${_filtered.length} / ${_messages.length}'),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _filtered.length,
                      itemBuilder: (_, i) {
                        final m = _filtered[i];
                        return ListTile(
                          title: Text(m.sender.isEmpty ? 'System' : m.sender),
                          subtitle: Text('${m.message}\n${ChatMessage.format(m.dateTime)}'),
                        );
                      },
                    ),
                  ),
                  FilledButton(
                      onPressed: canExport ? () => _run(() => _exporter.exportTxt(_filtered)) : null,
                      child: const Text('Export TXT')),
                  OutlinedButton(
                      onPressed: canExport ? () => _run(() => _exporter.exportExcel(_filtered)) : null,
                      child: const Text('Export Excel')),
                ]),
              ),
      ),
    );
  }
}
