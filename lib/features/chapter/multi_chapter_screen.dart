import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models/bab.dart';
import '../../data/models/kotoba_entry.dart';
import '../../data/repositories/bab_repository.dart';
import 'custom_session_screen.dart';

class MultiChapterScreen extends StatefulWidget {
  const MultiChapterScreen({super.key});

  @override
  State<MultiChapterScreen> createState() => _MultiChapterScreenState();
}

class _MultiChapterScreenState extends State<MultiChapterScreen> {
  final Set<int> _babTerpilih = <int>{};

  void _pilihSemua(List<Bab> daftarBab) {
    setState(() {
      _babTerpilih
        ..clear()
        ..addAll(
          daftarBab.where((bab) => bab.kotoba.isNotEmpty).map((b) => b.nomor),
        );
    });
  }

  void _kosongkan() {
    setState(() => _babTerpilih.clear());
  }

  void _toggleBab(int nomorBab, bool? dipilih) {
    setState(() {
      if (dipilih == true) {
        _babTerpilih.add(nomorBab);
      } else {
        _babTerpilih.remove(nomorBab);
      }
    });
  }

  String _buatJudul(List<Bab> babTerpilih) {
    if (babTerpilih.length == 1) {
      return babTerpilih.first.judul;
    }
    if (babTerpilih.length <= 3) {
      final daftarNomor = babTerpilih.map((b) => b.nomor).join(', ');
      return 'Gabungan Bab $daftarNomor';
    }
    return 'Gabungan ${babTerpilih.length} Bab';
  }

  void _lanjutKeSesi(List<Bab> babTerpilih, List<Bab> semuaBab) {
    if (babTerpilih.isEmpty) {
      return;
    }

    final entries = <KotobaEntry>[];
    for (final bab in babTerpilih) {
      for (final kotoba in bab.kotoba) {
        entries.add(KotobaEntry(nomorBab: bab.nomor, kotoba: kotoba));
      }
    }

    final semuaEntry = <KotobaEntry>[];
    for (final bab in semuaBab) {
      for (final kotoba in bab.kotoba) {
        semuaEntry.add(KotobaEntry(nomorBab: bab.nomor, kotoba: kotoba));
      }
    }

    final judul = _buatJudul(babTerpilih);
    final daftarNomor = babTerpilih.map((b) => b.nomor).join(', ');
    final subtitle =
        'Bab $daftarNomor • ${entries.length} kotoba gabungan';

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CustomSessionScreen(
          judul: judul,
          subtitle: subtitle,
          daftarItem: entries,
          kolamPengecoh: semuaEntry,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<BabRepository>();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final daftarBab = repo.daftarBab;
    final babTerpilih = daftarBab
        .where(
          (bab) => bab.kotoba.isNotEmpty && _babTerpilih.contains(bab.nomor),
        )
        .toList(growable: false);
    final totalKotoba = babTerpilih.fold<int>(
      0,
      (sum, bab) => sum + bab.jumlahKotoba,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gabung Bab'),
        backgroundColor: colorScheme.inversePrimary,
      ),
      body: daftarBab.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Belum ada bab yang bisa digabungkan.'),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Pilih bab yang ingin dilatih bersama.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => _pilihSemua(daftarBab),
                        child: const Text('Pilih Semua'),
                      ),
                      TextButton(
                        onPressed: _babTerpilih.isEmpty ? null : _kosongkan,
                        child: const Text('Kosongkan'),
                      ),
                    ],
                  ),
                ),
                if (babTerpilih.length == 1)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Tips: pilih 2 bab atau lebih untuk menggabungkan '
                        'kotoba lintas bab.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: daftarBab.length,
                    itemBuilder: (context, index) {
                      final bab = daftarBab[index];
                      final labelSumber = bab.isImport ? 'Import' : 'Bawaan';
                      final kosong = bab.kotoba.isEmpty;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: CheckboxListTile(
                          value: !kosong && _babTerpilih.contains(bab.nomor),
                          onChanged: kosong
                              ? null
                              : (nilai) => _toggleBab(bab.nomor, nilai),
                          title: Text('Bab ${bab.nomor} — ${bab.judul}'),
                          subtitle: Text(
                            '${bab.jumlahKotoba} kotoba • $labelSumber',
                          ),
                          controlAffinity: ListTileControlAffinity.leading,
                        ),
                      );
                    },
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      border: Border(
                        top: BorderSide(color: colorScheme.outlineVariant),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          babTerpilih.isEmpty
                              ? 'Belum ada bab dipilih'
                              : '${babTerpilih.length} bab dipilih • '
                                  '$totalKotoba kotoba',
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          onPressed: babTerpilih.isEmpty
                              ? null
                              : () => _lanjutKeSesi(babTerpilih, daftarBab),
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Baca & Latihan'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}