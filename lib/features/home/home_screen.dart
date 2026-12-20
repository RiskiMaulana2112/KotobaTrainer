import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../data/loaders/bab_json_validator.dart';
import '../../data/models/bab.dart';
import '../../data/repositories/bab_repository.dart';
import '../../data/repositories/progress_repository.dart';
import '../chapter/chapter_screen.dart';
import '../chapter/multi_chapter_screen.dart';
import '../review/review_screen.dart';
import '../settings/settings_screen.dart';
import 'import_bab_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ImportBabService _importBabService = const ImportBabService();
  bool _sedangMemproses = false;

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<BabRepository>();
    final progress = context.watch<ProgressRepository>();
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        backgroundColor: colorScheme.inversePrimary,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              );
            },
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: _buildBody(context, repo, progress),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _sedangMemproses ? null : _mulaiImportBab,
        icon: _sedangMemproses
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.upload_file),
        label: const Text('Import Bab'),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    BabRepository repo,
    ProgressRepository progress,
  ) {
    if (repo.sedangMemuat && !repo.sudahDimuat) {
      return const Center(child: CircularProgressIndicator());
    }

    var jumlahFavorit = 0;
    var jumlahSalah = 0;
    for (final bab in repo.daftarBab) {
      for (final kotoba in bab.kotoba) {
        final key = kotoba.progressKey(bab.nomor);
        if (progress.isFavorit(key)) {
          jumlahFavorit++;
        }
        if (progress.jumlahSalahUntuk(key) > 0) {
          jumlahSalah++;
        }
      }
    }

    final children = <Widget>[];

    if (repo.daftarError.isNotEmpty) {
      children.add(_KartuError(daftarError: repo.daftarError));
      children.add(const SizedBox(height: 12));
    }

    children.add(
      _PanelAksiCepat(
        adaBab: repo.daftarBab.isNotEmpty,
        jumlahFavorit: jumlahFavorit,
        jumlahSalah: jumlahSalah,
        onBukaGabungBab: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const MultiChapterScreen()),
          );
        },
        onBukaReview: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const ReviewScreen()));
        },
      ),
    );
    children.add(const SizedBox(height: 16));

    if (repo.daftarBab.isEmpty) {
      children.add(const _TampilanKosong());
    } else {
      for (final bab in repo.daftarBab) {
        children.add(
          _KartuBab(
            bab: bab,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ChapterScreen(bab: bab),
                ),
              );
            },
            onHapus: (bab.isImport && !_sedangMemproses)
                ? () => _konfirmasiHapusBab(bab)
                : null,
          ),
        );
      }
    }

    return RefreshIndicator(
      onRefresh: repo.muatSemuaBab,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: children,
      ),
    );
  }

  Future<void> _mulaiImportBab() async {
    final repo = context.read<BabRepository>();
    if (!repo.sudahDimuat || repo.sedangMemuat) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tunggu daftar bab selesai dimuat.')),
      );
      return;
    }

    setState(() => _sedangMemproses = true);
    try {
      final calonBab = await _importBabService.pilihDanValidasiBab();
      if (calonBab == null) {
        return;
      }

      final pesanDuplikat = repo.cekDuplikat(calonBab);
      if (pesanDuplikat != null) {
        if (!mounted) {
          return;
        }
        await _tampilkanDialogError('Import Ditolak', pesanDuplikat);
        return;
      }

      if (!mounted) {
        return;
      }
      final setujuSimpan = await _tampilkanDialogRingkasan(calonBab);
      if (!setujuSimpan) {
        return;
      }

      await repo.simpanBabImport(calonBab);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Bab ${calonBab.nomor} (${calonBab.jumlahKotoba} kotoba) '
            'berhasil diimport.',
          ),
        ),
      );
    } on FormatBabException catch (e) {
      if (!mounted) {
        return;
      }
      await _tampilkanDialogError('Import Gagal', e.message);
    } catch (e) {
      if (!mounted) {
        return;
      }
      await _tampilkanDialogError(
        'Import Gagal',
        'Terjadi kesalahan saat membaca file bab: $e',
      );
    } finally {
      if (mounted) {
        setState(() => _sedangMemproses = false);
      }
    }
  }

  Future<void> _konfirmasiHapusBab(Bab bab) async {
    if (_sedangMemproses) {
      return;
    }

    final repo = context.read<BabRepository>();
    final progressRepo = context.read<ProgressRepository>();
    final setujuHapus =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            final colorScheme = Theme.of(dialogContext).colorScheme;
            return AlertDialog(
              title: const Text('Hapus bab ini?'),
              content: SingleChildScrollView(
                child: Text(
                  'Bab ${bab.nomor} — "${bab.judul}" '
                  '(${bab.jumlahKotoba} kotoba) beserta tanda favorit dan '
                  'catatan salahnya akan dihapus dari penyimpanan lokal.',
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: colorScheme.error,
                    foregroundColor: colorScheme.onError,
                  ),
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text('Hapus'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!setujuHapus || !mounted) {
      return;
    }

    setState(() => _sedangMemproses = true);
    try {
      await repo.hapusBabImport(bab);
      await progressRepo.hapusProgresBab(bab.nomor);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bab ${bab.nomor} berhasil dihapus.')),
      );
    } on FormatBabException catch (e) {
      if (!mounted) {
        return;
      }
      await _tampilkanDialogError('Hapus Gagal', e.message);
    } catch (e) {
      if (!mounted) {
        return;
      }
      await _tampilkanDialogError(
        'Hapus Gagal',
        'Terjadi kesalahan saat menghapus file bab: $e',
      );
    } finally {
      if (mounted) {
        setState(() => _sedangMemproses = false);
      }
    }
  }

  Future<bool> _tampilkanDialogRingkasan(Bab bab) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text('Ringkasan Bab Import'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nomor bab: ${bab.nomor}'),
                    const SizedBox(height: 6),
                    Text('Judul: ${bab.judul}'),
                    const SizedBox(height: 6),
                    Text('Jumlah kotoba: ${bab.jumlahKotoba}'),
                    const SizedBox(height: 12),
                    const Text('Simpan bab ini ke penyimpanan lokal aplikasi?'),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text('Simpan Bab'),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  Future<void> _tampilkanDialogError(String judul, String pesan) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(judul),
          content: SingleChildScrollView(child: Text(pesan)),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }
}

class _PanelAksiCepat extends StatelessWidget {
  final bool adaBab;
  final int jumlahFavorit;
  final int jumlahSalah;
  final VoidCallback onBukaGabungBab;
  final VoidCallback onBukaReview;

  const _PanelAksiCepat({
    required this.adaBab,
    required this.jumlahFavorit,
    required this.jumlahSalah,
    required this.onBukaGabungBab,
    required this.onBukaReview,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Expanded(
          child: Card(
            clipBehavior: Clip.antiAlias,
            color: adaBab
                ? colorScheme.primaryContainer
                : colorScheme.surfaceContainerHighest,
            child: InkWell(
              onTap: adaBab ? onBukaGabungBab : null,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.layers_outlined,
                      color: adaBab
                          ? colorScheme.onPrimaryContainer
                          : colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Gabung Bab',
                      style: textTheme.titleSmall?.copyWith(
                        color: adaBab
                            ? colorScheme.onPrimaryContainer
                            : colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Latih lintas bab',
                      style: textTheme.bodySmall?.copyWith(
                        color: adaBab
                            ? colorScheme.onPrimaryContainer
                            : colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Card(
            clipBehavior: Clip.antiAlias,
            color: colorScheme.secondaryContainer,
            child: InkWell(
              onTap: onBukaReview,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.bookmark_outline,
                      color: colorScheme.onSecondaryContainer,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Review',
                      style: textTheme.titleSmall?.copyWith(
                        color: colorScheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$jumlahFavorit ★ • $jumlahSalah salah',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _KartuBab extends StatelessWidget {
  final Bab bab;
  final VoidCallback onTap;
  final VoidCallback? onHapus;

  const _KartuBab({required this.bab, required this.onTap, this.onHapus});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final labelSumber = bab.isImport ? 'Import' : 'Bawaan';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: colorScheme.primaryContainer,
          foregroundColor: colorScheme.onPrimaryContainer,
          child: Text('${bab.nomor}'),
        ),
        title: Text(bab.judul),
        subtitle: Text('${bab.jumlahKotoba} kotoba • $labelSumber'),
        trailing: bab.isImport
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: onHapus,
                    tooltip: 'Hapus bab import',
                    icon: const Icon(Icons.delete_outline),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              )
            : const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _KartuError extends StatelessWidget {
  final List<String> daftarError;

  const _KartuError({required this.daftarError});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      color: colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.error_outline, color: colorScheme.onErrorContainer),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Sebagian file bab gagal dimuat',
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(color: colorScheme.onErrorContainer),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final pesan in daftarError)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '• $pesan',
                  style: TextStyle(color: colorScheme.onErrorContainer),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TampilanKosong extends StatelessWidget {
  const _TampilanKosong();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
      child: Column(
        children: [
          const Icon(Icons.menu_book_outlined, size: 56),
          const SizedBox(height: 16),
          Text(
            'Belum ada bab ditemukan',
            style: textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Letakkan file bab_01.json di folder assets/data/ atau tekan '
            'tombol "Import Bab" untuk menambahkan file JSON dari perangkat.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
