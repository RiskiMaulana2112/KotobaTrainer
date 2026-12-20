import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../../core/constants/app_constants.dart';
import '../../data/loaders/bab_json_validator.dart';
import '../../data/models/bab.dart';

class ImportBabService {
  const ImportBabService();

  /// Membuka file picker dan memvalidasi isi JSON bab.
  /// Mengembalikan null jika pengguna membatalkan pemilihan file.
  Future<Bab?> pilihDanValidasiBab() async {
    final fileTerpilih = await FilePicker.pickFile(
      type: FileType.any,
    );

    if (fileTerpilih == null) {
      return null;
    }

    final namaFile = fileTerpilih.name;
    if (!namaFile.toLowerCase().endsWith(AppConstants.jsonExtension)) {
      throw FormatBabException(
        'File "$namaFile" bukan file .json. Pilih file bab berformat JSON.',
      );
    }

    final bytes = await _bacaBytesDenganBatas(fileTerpilih);
    final String rawJson;
    try {
      rawJson = utf8.decode(bytes, allowMalformed: false);
    } on FormatException {
      throw const FormatBabException(
        'File tidak menggunakan encoding teks UTF-8 yang valid.',
      );
    }

    return BabJsonValidator.parseDanValidasi(
      rawJson,
      sumber: SumberBab.importLokal,
    );
  }

  Future<Uint8List> _bacaBytesDenganBatas(PlatformFile fileTerpilih) async {
    final ukuran = fileTerpilih.lengthSync() ?? await fileTerpilih.length();
    if (ukuran != null && ukuran > AppConstants.maxImportFileBytes) {
      throw const FormatBabException(
        'Ukuran file terlalu besar (maksimal 5 MB).',
      );
    }

    final builder = BytesBuilder(copy: false);
    var totalBytes = 0;

    await for (final chunk in fileTerpilih.readAsByteStream()) {
      totalBytes += chunk.length;
      if (totalBytes > AppConstants.maxImportFileBytes) {
        throw const FormatBabException(
          'Ukuran file terlalu besar (maksimal 5 MB).',
        );
      }
      builder.add(chunk);
    }

    return builder.takeBytes();
  }
}