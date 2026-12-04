import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/store.dart';

/// Backup e esportazione su file. DA PROVARE SUL TELEFONO (share sheet e picker).
const _lastKey = 'app_salute_last_backup';

String _stamp() {
  final n = DateTime.now();
  String t(int v) => v.toString().padLeft(2, '0');
  return '${n.year}-${t(n.month)}-${t(n.day)}';
}

bool get _mobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

/// Salva [text] in un file e lo condivide (Drive, e-mail, WhatsApp…) su telefono;
/// su desktop apre "Salva con nome". Ritorna true se è stato fatto qualcosa.
Future<bool> shareFile(String name, String text, String mime) async {
  final bytes = Uint8List.fromList(utf8.encode(text));
  if (_mobile) {
    final dir = await getTemporaryDirectory();
    final f = File('${dir.path}/$name');
    await f.writeAsBytes(bytes);
    final r = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(f.path, mimeType: mime)],
        subject: name,
      ),
    );
    return r.status != ShareResultStatus.dismissed;
  }
  final out = await FilePicker.saveFile(
    fileName: name,
    bytes: bytes,
    mimeType: mime,
    dialogTitle: 'Salva',
  );
  return out != null;
}

Future<bool> backupToFile() async {
  final ok = await shareFile(
    'app_salute_backup_${_stamp()}.json',
    store.exportJson(),
    'application/json',
  );
  if (ok) {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_lastKey, DateTime.now().toIso8601String());
  }
  return ok;
}

Future<bool> exportToFile(bool csv) => shareFile(
  'app_salute_${_stamp()}.${csv ? 'csv' : 'json'}',
  csv ? store.exportCsv() : store.exportJson(),
  csv ? 'text/csv' : 'application/json',
);

Future<DateTime?> lastBackup() async {
  final sp = await SharedPreferences.getInstance();
  final s = sp.getString(_lastKey);
  return s == null ? null : DateTime.tryParse(s);
}

/// Sceglie un file di backup e ritorna il testo (null se annullato).
Future<String?> pickBackupText() async {
  final r = await FilePicker.pickFiles();
  if (r.isEmpty) return null;
  return utf8.decode(await r.first.readAsBytes());
}
