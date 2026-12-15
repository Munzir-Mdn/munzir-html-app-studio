import 'dart:io';
import 'dart:math';
import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

const maxBytes = 20 * 1024 * 1024;
const maxEntries = 500;

String safeEntry(String name) {
  final n = name.replaceAll('\\', '/');
  if (n.startsWith('/') || n.contains(':') || n.contains('\u0000') ||
      n.split('/').any((s) => s == '..' || s == '.')) {
    throw const FormatException('Unsafe archive path');
  }
  return n;
}

class ProjectStore {
  final Directory root;
  ProjectStore(this.root);
  Future<List<Directory>> list() async {
    await root.create(recursive: true);
    final result = await root.list(followLinks: false).where((e) => e is Directory && !p.basename(e.path).startsWith('.')).cast<Directory>().toList();
    result.sort((a,b) => a.path.compareTo(b.path));
    return result;
  }
  Future<Directory> import(File source) async {
    if (await source.length() > maxBytes) throw const FormatException('File exceeds 20 MB');
    await root.create(recursive: true);
    final id = '${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 30)}';
    final stage = Directory(p.join(root.path, '.$id'));
    await stage.create();
    try {
      final ext = p.extension(source.path).toLowerCase();
      if (ext == '.html' || ext == '.htm') {
        await source.copy(p.join(stage.path, 'index.html'));
      } else if (ext == '.zip') {
        final archive = ZipDecoder().decodeBytes(await source.readAsBytes());
        if (archive.length > maxEntries) throw const FormatException('Too many entries');
        var total = 0;
        final seen = <String>{};
        for (final entry in archive) {
          final name = safeEntry(entry.name);
          if (name.isEmpty || !seen.add(name.toLowerCase()) || entry.isSymbolicLink) throw const FormatException('Unsupported archive entry');
          total += entry.size;
          if (total > maxBytes || entry.size < 0) throw const FormatException('Expanded archive exceeds limit');
        }
        for (final entry in archive) {
          final target = p.join(stage.path, safeEntry(entry.name));
          if (!entry.isFile) { await Directory(target).create(recursive: true); continue; }
          final content = entry.content as List<int>;
          if (content.length != entry.size) throw const FormatException('Invalid entry size');
          final f = File(target);
          await f.parent.create(recursive: true);
          await f.writeAsBytes(content);
        }
      } else { throw const FormatException('Select HTML or ZIP'); }
      if (!await File(p.join(stage.path,'index.html')).exists()) throw const FormatException('ZIP requires index.html at root');
      final name = p.basenameWithoutExtension(source.path).replaceAll(RegExp(r'[^a-zA-Z0-9 _-]'), '_');
      return await stage.rename(p.join(root.path, '$name-$id'));
    } catch (_) { if (await stage.exists()) await stage.delete(recursive: true); rethrow; }
  }
  Future<void> remove(Directory project) async {
    if (p.dirname(project.path) != root.path) throw ArgumentError('Invalid project');
    await project.delete(recursive: true);
  }
}
