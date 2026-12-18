import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:dart_core_extensions/dart_core_extensions.dart';
import 'package:dual_store/dual_store.dart';
import 'package:than_reader/const_keys.dart';
import 'package:than_reader/core/utils/path_scanner.dart';
import 'package:than_reader/core/utils/platform_util.dart';
import 'package:than_reader/platforms/pages/novel/models/novel_file.dart';

class NovelFileScanner extends PathScanner {
  new({required super.scanFolders});

  @override
  PathScannerTest onFolderTest(FileSystemEntity file, String name) {
    if (name == 'Android' || name.startsWith('.')) return .skip;
    return .add;
  }

  @override
  PathScannerTest onFileTest(FileSystemEntity file, String name) {
    if (name == 'Android' || name.startsWith('.')) return .skip;
    if (name.endsWith('.$novelExtName')) return .add;
    return .skip;
  }

  static Future<List<NovelFile>> scanAll() async {
    final scanFolders = PlatformUtil.getPlatformScanFolders();

    // print(scanFolders);
    return await Isolate.run(() async {
      final list = <NovelFile>[];
      final entries = await NovelFileScanner(scanFolders: scanFolders).scan();
      for (var entry in entries) {
        final res = DualStore.readHeaderSync(entry.path);
        if (res.isErr) continue;
        final id = sha1
            .convert(utf8.encode('${entry.onlyName}-${entry.size}'))
            .toString();
        list.add(
          .new(
            id: id,
            name: entry.onlyName,
            path: entry.path,
            ext: entry.extName,
            size: entry.size,
            date: entry.modifiedDate,
          ),
        );
      }
      list.sort((a, b) => b.date.compareTo(a.date));
      // sort newest
      return list;
    });
  }
}
