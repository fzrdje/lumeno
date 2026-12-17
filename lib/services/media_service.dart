import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:path_provider/path_provider.dart';

class MediaService {
  MediaService._();

  static Future<Directory> dir() async {
    final docs = await getApplicationDocumentsDirectory();
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'shared';
    final d = Directory('${docs.path}/media/$uid');
    if (!await d.exists()) await d.create(recursive: true);
    return d;
  }

  static String newName(String ext) =>
      '${DateTime.now().microsecondsSinceEpoch}.$ext';

  static Future<File> file(String name) async => File('${(await dir()).path}/$name');

  static Future<String> importFile(String sourcePath, String ext) async {
    final name = newName(ext);
    await File(sourcePath).copy((await file(name)).path);
    return name;
  }

  static Future<String> saveBytes(Uint8List bytes, String ext) async {
    final name = newName(ext);
    await (await file(name)).writeAsBytes(bytes);
    return name;
  }

  static Future<void> delete(String name) async {
    final f = await file(name);
    if (await f.exists()) await f.delete();
  }

  static Future<void> deleteAllForCurrentUser() async {
    final d = await dir();
    if (await d.exists()) await d.delete(recursive: true);
  }
}