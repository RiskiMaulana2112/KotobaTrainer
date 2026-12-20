import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/sound/sound_service.dart';
import '../../core/tts/tts_service.dart';
import '../../data/repositories/bab_repository.dart';
import 'settings_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  double? _previewKecepatan;
  bool _sedangTesAudio = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final tts = context.read<TtsService>();
      if (tts.statusVoice == StatusVoiceJepang.belumDicek) {
        tts.cekVoiceJepang();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final tts = context.watch<TtsService>();
    final colorScheme = Theme.of(context).colorScheme;
    final kecepatanTampil = _previewKecepatan ?? settings.speechRate;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        backgroundColor: colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (settings.pesanError != null) ...[
            _KartuPeringatan(
              judul: 'Kesalahan Penyimpanan',
              isi: settings.pesanError!,
              isError: true,
            ),
            const SizedBox(height: 12),
          ],
          Text(
            'Audio & Pengucapan',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Suara otomatis saat soal muncul'),
                  subtitle: const Text(
                    'Hanya berbunyi otomatis jika soal berupa kana.',
                  ),
                  value: settings.autoPlayOnQuestion,
                  onChanged: settings.setAutoPlayOnQuestion,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Efek suara "ting"'),
                  subtitle: const Text(
                    'Diputar saat jawaban benar sebelum suara kotoba.',
                  ),
                  value: settings.correctSoundEnabled,
                  onChanged: settings.setCorrectSoundEnabled,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Bacakan kotoba saat benar'),
                  subtitle: const Text(
                    'Tetap membacakan kana meskipun soal berupa arti atau romaji.',
                  ),
                  value: settings.speakOnCorrect,
                  onChanged: settings.setSpeakOnCorrect,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Kecepatan bicara',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        kecepatanTampil.toStringAsFixed(2),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: colorScheme.primary,
                            ),
                      ),
                    ],
                  ),
                  Slider(
                    value: kecepatanTampil,
                    min: AppConstants.minSpeechRate,
                    max: AppConstants.maxSpeechRate,
                    divisions: 16,
                    label: kecepatanTampil.toStringAsFixed(2),
                    onChanged: (nilai) {
                      setState(() => _previewKecepatan = nilai);
                    },
                    onChangeEnd: (nilai) async {
                      await settings.setSpeechRate(nilai);
                      if (mounted) {
                        setState(() => _previewKecepatan = null);
                      }
                    },
                  ),
                  Text(
                    'Skala kecepatan dapat berbeda antar mesin TTS Android. '
                    'Sesuaikan lalu tekan tombol Tes Suara Jepang di bawah.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _sedangTesAudio ? null : _tesSuaraJepang,
                icon: const Icon(Icons.volume_up_outlined),
                label: const Text('Tes Suara Jepang'),
              ),
              OutlinedButton.icon(
                onPressed: _sedangTesAudio ? null : _tesEfekBenar,
                icon: const Icon(Icons.music_note_outlined),
                label: const Text('Tes Efek "ting"'),
              ),
              OutlinedButton.icon(
                onPressed: _sedangTesAudio ? null : _tesUrutanBenar,
                icon: const Icon(Icons.playlist_play),
                label: const Text('Tes Urutan Benar'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Status Voice Jepang Offline (ja-JP)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          _buildKartuStatusVoice(context, tts),
        ],
      ),
    );
  }

  Widget _buildKartuStatusVoice(BuildContext context, TtsService tts) {
    final String judulStatus;
    final String isiStatus;
    final bool isError;

    switch (tts.statusVoice) {
      case StatusVoiceJepang.belumDicek:
      case StatusVoiceJepang.sedangMengecek:
        judulStatus = 'Memeriksa voice Jepang...';
        isiStatus = 'Sedang mengecek ketersediaan ja-JP di mesin TTS Android.';
        isError = false;
      case StatusVoiceJepang.tersedia:
        judulStatus = 'Voice ja-JP terdeteksi';
        isiStatus = 'Catatan: sebagian HP Android melaporkan ja-JP tersedia '
            'meski paket suara offline belum terunduh. Pastikan tetap '
            'berbunyi saat mode pesawat aktif.';
        isError = false;
      case StatusVoiceJepang.tidakTersedia:
        judulStatus = 'Voice Jepang belum terpasang';
        isiStatus = tts.pesanErrorTerakhir ??
            'Bahasa ja-JP belum terdeteksi di mesin TTS perangkat ini.';
        isError = true;
      case StatusVoiceJepang.gagalCek:
        judulStatus = 'Gagal memeriksa TTS';
        isiStatus = tts.pesanErrorTerakhir ??
            'Terjadi kendala saat mengakses mesin TTS perangkat.';
        isError = true;
    }

    return Card(
      color: isError ? Theme.of(context).colorScheme.errorContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              judulStatus,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: isError
                        ? Theme.of(context).colorScheme.onErrorContainer
                        : null,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              isiStatus,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isError
                        ? Theme.of(context).colorScheme.onErrorContainer
                        : null,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              'Cara mengunduh voice Jepang offline di Android:',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: isError
                        ? Theme.of(context).colorScheme.onErrorContainer
                        : null,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              '1. Buka Pengaturan HP.\n'
              '2. Masuk ke Sistem / Manajemen Umum / Aksesibilitas.\n'
              '3. Pilih Keluaran Text-to-Speech (TTS).\n'
              '4. Ketuk ikon pengaturan di samping mesin utama '
              '(biasanya Speech Services by Google).\n'
              '5. Pilih Instal data suara → unduh Bahasa Jepang (ja-JP).\n'
              '6. Kembali ke aplikasi ini lalu tekan "Cek Ulang Voice".\n'
              '(Nama menu bisa sedikit berbeda tiap merek HP Android.)',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isError
                        ? Theme.of(context).colorScheme.onErrorContainer
                        : null,
                  ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: tts.statusVoice == StatusVoiceJepang.sedangMengecek
                  ? null
                  : tts.cekVoiceJepang,
              icon: const Icon(Icons.refresh),
              label: const Text('Cek Ulang Voice'),
            ),
          ],
        ),
      ),
    );
  }

  String? _ambilContohKanaDariBab() {
    final repo = context.read<BabRepository>();
    for (final bab in repo.daftarBab) {
      if (bab.kotoba.isNotEmpty) {
        return bab.kotoba.first.kana;
      }
    }
    return null;
  }

  Future<void> _tesSuaraJepang() async {
    final contohKana = _ambilContohKanaDariBab();
    if (contohKana == null) {
      _tampilkanPesan(
        'Belum ada kotoba untuk dites. Tambahkan bab JSON terlebih dahulu.',
      );
      return;
    }

    final tts = context.read<TtsService>();
    final settings = context.read<SettingsController>();
    final kecepatan = _previewKecepatan ?? settings.speechRate;

    setState(() => _sedangTesAudio = true);
    try {
      final berhasil = await tts.bicaraJepang(
        contohKana,
        speechRate: kecepatan,
      );
      if (!mounted) {
        return;
      }
      if (!berhasil) {
        _tampilkanPesan(
          tts.pesanErrorTerakhir ??
              'Voice Jepang belum tersedia. Lihat petunjuk unduh di bawah.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _sedangTesAudio = false);
      }
    }
  }

  Future<void> _tesEfekBenar() async {
    final sound = context.read<SoundService>();
    setState(() => _sedangTesAudio = true);
    try {
      await sound.putarEfekBenarDanTunggu();
      if (!mounted) {
        return;
      }
      if (sound.pesanErrorTerakhir != null) {
        _tampilkanPesan(sound.pesanErrorTerakhir!);
      }
    } finally {
      if (mounted) {
        setState(() => _sedangTesAudio = false);
      }
    }
  }

  Future<void> _tesUrutanBenar() async {
    final settings = context.read<SettingsController>();
    if (!settings.correctSoundEnabled && !settings.speakOnCorrect) {
      _tampilkanPesan(
        'Aktifkan efek "ting" atau pembacaan saat benar terlebih dahulu.',
      );
      return;
    }

    final sound = context.read<SoundService>();
    final tts = context.read<TtsService>();
    final contohKana = _ambilContohKanaDariBab();
    final kecepatan = _previewKecepatan ?? settings.speechRate;

    setState(() => _sedangTesAudio = true);
    try {
      if (settings.correctSoundEnabled) {
        await sound.putarEfekBenarDanTunggu();
        if (!mounted) {
          return;
        }
        if (sound.pesanErrorTerakhir != null) {
          _tampilkanPesan(sound.pesanErrorTerakhir!);
        }
      }

      if (settings.speakOnCorrect) {
        if (contohKana == null) {
          _tampilkanPesan(
            'Belum ada kotoba untuk dibacakan. Tambahkan bab JSON terlebih dahulu.',
          );
          return;
        }
        final berhasil = await tts.bicaraJepang(
          contohKana,
          speechRate: kecepatan,
        );
        if (!mounted) {
          return;
        }
        if (!berhasil) {
          _tampilkanPesan(
            tts.pesanErrorTerakhir ??
                'Voice Jepang belum tersedia. Lihat petunjuk unduh di bawah.',
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _sedangTesAudio = false);
      }
    }
  }

  void _tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }
}

class _KartuPeringatan extends StatelessWidget {
  final String judul;
  final String isi;
  final bool isError;

  const _KartuPeringatan({
    required this.judul,
    required this.isi,
    required this.isError,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bgColor =
        isError ? colorScheme.errorContainer : colorScheme.secondaryContainer;
    final fgColor = isError
        ? colorScheme.onErrorContainer
        : colorScheme.onSecondaryContainer;

    return Card(
      color: bgColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              judul,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: fgColor,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              isi,
              style: TextStyle(color: fgColor),
            ),
          ],
        ),
      ),
    );
  }
}