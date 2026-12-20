import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/constants/app_constants.dart';
import '../models/bab.dart';
import 'bab_json_validator.dart';

class HasilMuatLocal {
  final List<Bab> daftarBab;
  final List<String> daftarError;

  HasilMuatLocal({
    required List<Bab> daftarBab,
    required List<String> daftarError,
  })  : daftarBab = List.unmodifiable(daftarBab),
        daftarError = List.unmodifiable(daftarError);
}

class LocalBabStorage {
  const LocalBabStorage();

  Future<HasilMuatLocal> muatSemuaBabImport() async {
    final daftarBab = <Bab>[];
    final daftarError = <String>[];

    final Directory folder;
    try {
      folder = await _dapatkanFolderImport();
      if (!await folder.exists()) {
        return HasilMuatLocal(
          daftarBab: daftarBab,
          daftarError: daftarError,
        );
      }
    } catch (e) {
      daftarError.add('Gagal mengakses folder bab import: $e');
      return HasilMuatLocal(
        daftarBab: daftarBab,
        daftarError: daftarError,
      );
    }

    final List<File> daftarFile;
    try {
      final entities = await folder.list(followLinks: false).toList();
      daftarFile = entities
          .whereType<File>()
          .where(
            (file) => _ambilNamaFile(file)
                .toLowerCase()
                .endsWith(AppConstants.jsonExtension),
          )
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
    } catch (e) {
      daftarError.add('Gagal membaca daftar file bab import: $e');
      return HasilMuatLocal(
        daftarBab: daftarBab,
        daftarError: daftarError,
      );
    }

    for (final file in daftarFile) {
      final namaFile = _ambilNamaFile(file);
      try {
        final ukuran = await file.length();
        if (ukuran > AppConstants.maxImportFileBytes) {
          daftarError.add('$namaFile: Ukuran file melebihi batas 5 MB.');
          continue;
        }

        final bytes = await file.readAsBytes();
        final rawJson = utf8.decode(bytes, allowMalformed: false);
        final bab = BabJsonValidator.parseDanValidasi(
          rawJson,
          sumber: SumberBab.importLokal,
          filePath: file.path,
        );

        daftarBab.add(bab);
      } on FormatException {
        daftarError.add(
          '$namaFile: File tidak menggunakan encoding UTF-8 yang valid.',
        );
      } on FormatBabException catch (e) {
        daftarError.add('$namaFile: ${e.message}');
      } catch (e) {
        daftarError.add('$namaFile: Gagal memuat file ($e).');
      }
    }

    return HasilMuatLocal(
      daftarBab: daftarBab,
      daftarError: daftarError,
    );
  }

  Future<Bab> simpanBab(Bab bab) async {
    final folder = await _dapatkanFolderImport();
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }

    final nomorRapi = bab.nomor.toString().padLeft(3, '0');
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final namaFile =
        '${AppConstants.builtInBabPrefix}${nomorRapi}_$stamp${AppConstants.jsonExtension}';
    final targetFile = File('${folder.path}${Platform.pathSeparator}$namaFile');

    const encoder = JsonEncoder.withIndent('  ');
    final rawJson = encoder.convert(bab.toJson());
    await targetFile.writeAsString(rawJson, encoding: utf8, flush: true);

    return Bab(
      nomor: bab.nomor,
      judul: bab.judul,
      kotoba: bab.kotoba,
      sumber: SumberBab.importLokal,
      filePath: targetFile.path,
    );
  }

  Future<void> hapusFileBab(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<Directory> _dapatkanFolderImport() async {
    final docDir = await getApplicationDocumentsDirectory();
    return Directory(
      '${docDir.path}${Platform.pathSeparator}${AppConstants.importedDataDirName}',
    );
  }

  String _ambilNamaFile(File file) {
    final segments = file.uri.pathSegments;
    if (segments.isNotEmpty) {
      return segments.last;
    }
    return file.path;
  }
}