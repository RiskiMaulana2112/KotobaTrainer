import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_route.dart';
import '../../core/sound/feedback_audio_helper.dart';
import '../../core/sound/sound_service.dart';
import '../../core/theme/kotoba_colors.dart';
import '../../core/theme/washi_art.dart';
import '../../core/tts/tts_service.dart';
import '../../core/utils/kotoba_enums.dart';
import '../../data/models/kotoba_entry.dart';
import '../../data/repositories/progress_repository.dart';
import '../chapter/furigana_text.dart';
import '../review/session_result.dart';
import '../review/session_result_screen.dart';
import '../settings/settings_controller.dart';

enum _TahapKartu { depan, bantuRomaji, belakang }

class FlashcardScreen extends StatefulWidget {
  final String judulSesi;
  final List<KotobaEntry> daftarItem;
  final AspekKotoba aspekSoal;
  final AspekKotoba aspekJawaban;

  const FlashcardScreen({
    super.key,
    required this.judulSesi,
    required this.daftarItem,
    required this.aspekSoal,
    required this.aspekJawaban,
  });

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  late final TtsService _ttsService;
  late final SoundService _soundService;
  late final List<KotobaEntry> _items;

  final List<KotobaEntry> _daftarSalah = <KotobaEntry>[];
  int _indeks = 0;
  int _jumlahBenar = 0;
  int _jumlahSalah = 0;

  _TahapKartu _tahap = _TahapKartu.depan;
  bool _sudahTerbuka = false;
  bool _sedangTransisi = false;
  bool _sudahIngatkanVoice = false;
  bool _sudahDispose = false;

  bool get _pakaiTigaTahap =>
      widget.aspekSoal == AspekKotoba.kana &&
      widget.aspekJawaban == AspekKotoba.arti;

  KotobaEntry get _itemAktif => _items[_indeks];

  @override
  void initState() {
    super.initState();
    _ttsService = context.read<TtsService>();
    _soundService = context.read<SoundService>();
    _items = List<KotobaEntry>.from(widget.daftarItem);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_sudahDispose && mounted && _items.isNotEmpty) {
        _putarOtomatisJikaKana();
      }
    });
  }

  @override
  void dispose() {
    _sudahDispose = true;
    _ttsService.berhenti();
    _soundService.berhenti();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (_items.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Flashcard'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Tidak ada kotoba untuk dilatih.'),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final progress = context.watch<ProgressRepository>();
    final entry = _itemAktif;
    final isFavorit = progress.isFavorit(entry.progressKey);
    final progresNilai = (_indeks + 1) / _items.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Flashcard • ${_indeks + 1}/${_items.length}'),
        actions: [
          IconButton(
            onPressed: _sedangTransisi ? null : _putarManual,
            tooltip: 'Dengarkan pengucapan',
            icon: const Icon(Icons.volume_up_outlined),
          ),
          IconButton(
            onPressed: () => progress.toggleFavorit(entry.progressKey),
            tooltip: isFavorit ? 'Hapus dari favorit' : 'Tambah ke favorit',
            icon: Icon(
              isFavorit ? Icons.star : Icons.star_border,
              color: isFavorit
                  ? context.kotobaColors.star
                  : colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      widget.judulSesi,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${widget.aspekSoal.label} → ${widget.aspekJawaban.label}',
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: progresNilai,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Card(
                  elevation: 1,
                  shadowColor: colorScheme.onSurface.withValues(alpha: .25),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: _sedangTransisi ? null : _balikKartu,
                    child: Column(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Center(
                              child: SingleChildScrollView(
                                child: AnimatedSwitcher(
                                  duration:
                                      MediaQuery.disableAnimationsOf(context)
                                      ? Duration.zero
                                      : const Duration(milliseconds: 180),
                                  child: KeyedSubtree(
                                    key: ValueKey('${_indeks}_${_tahap.name}'),
                                    child: _buildIsiKartu(context, entry),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (MediaQuery.sizeOf(context).height >= 640)
                          const Align(
                            alignment: Alignment.bottomRight,
                            child: SizedBox(width: 124, child: WashiArt.koi()),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (!_sudahTerbuka)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _sedangTransisi ? null : _balikKartu,
                    icon: const Icon(Icons.touch_app_outlined),
                    label: Text(_labelTombolBalik()),
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colorScheme.error,
                          side: BorderSide(color: colorScheme.error),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: _sedangTransisi ? null : _jawabBelum,
                        icon: const Icon(Icons.close),
                        label: const Text('Belum'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: _sedangTransisi ? null : _jawabHafal,
                        icon: _sedangTransisi
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.check),
                        label: Text(_sedangTransisi ? 'Memutar...' : 'Hafal'),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIsiKartu(BuildContext context, KotobaEntry entry) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final kotoba = entry.kotoba;

    switch (_tahap) {
      case _TahapKartu.depan:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLabelTahap(
              context,
              widget.aspekSoal == AspekKotoba.kana && kotoba.hasKanji
                  ? 'SOAL • Kana / Kanji'
                  : 'SOAL • ${widget.aspekSoal.label}',
            ),
            const SizedBox(height: 20),
            if (widget.aspekSoal == AspekKotoba.kana)
              FuriganaText(
                kana: kotoba.kana,
                kanji: kotoba.kanji,
                mainStyle: textTheme.displaySmall?.copyWith(fontSize: 50),
                furiganaStyle: textTheme.titleSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            else if (widget.aspekSoal == AspekKotoba.romaji)
              Text(
                kotoba.romaji,
                textAlign: TextAlign.center,
                style: textTheme.headlineLarge,
              )
            else
              Text(
                kotoba.displayArti,
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium,
              ),
            const SizedBox(height: 24),
            Text(
              _sudahTerbuka
                  ? 'Ketuk kartu untuk melihat jawaban lagi'
                  : _pakaiTigaTahap
                  ? 'Ketuk kartu untuk melihat romaji'
                  : 'Ketuk kartu untuk melihat jawaban',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        );

      case _TahapKartu.bantuRomaji:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLabelTahap(context, 'LANGKAH 2 • Romaji'),
            const SizedBox(height: 20),
            FuriganaText(
              kana: kotoba.kana,
              kanji: kotoba.kanji,
              mainStyle: textTheme.headlineLarge,
              furiganaStyle: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              kotoba.romaji,
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Ketuk kartu lagi untuk melihat arti',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        );

      case _TahapKartu.belakang:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLabelTahap(context, 'JAWABAN LENGKAP'),
            const SizedBox(height: 18),
            FuriganaText(
              kana: kotoba.kana,
              kanji: kotoba.kanji,
              mainStyle: textTheme.headlineLarge,
              furiganaStyle: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              kotoba.romaji,
              textAlign: TextAlign.center,
              style: textTheme.titleLarge?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            const Divider(),
            const SizedBox(height: 10),
            Text(
              kotoba.displayArti,
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall,
            ),
            const SizedBox(height: 18),
            Text(
              'Ketuk kartu untuk melihat sisi soal',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        );
    }
  }

  Widget _buildLabelTahap(BuildContext context, String label) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.onSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: textTheme.labelSmall?.copyWith(
          color: colorScheme.surface,
          letterSpacing: 1,
        ),
      ),
    );
  }

  String _labelTombolBalik() {
    if (_pakaiTigaTahap && _tahap == _TahapKartu.depan) {
      return 'Lihat Romaji';
    }
    if (_pakaiTigaTahap && _tahap == _TahapKartu.bantuRomaji) {
      return 'Lihat Arti';
    }
    return 'Balik Kartu';
  }

  void _balikKartu() {
    setState(() {
      if (_pakaiTigaTahap) {
        switch (_tahap) {
          case _TahapKartu.depan:
            _tahap = _TahapKartu.bantuRomaji;
          case _TahapKartu.bantuRomaji:
            _tahap = _TahapKartu.belakang;
            _sudahTerbuka = true;
          case _TahapKartu.belakang:
            _tahap = _TahapKartu.depan;
            _sudahTerbuka = false;
        }
      } else {
        if (_tahap == _TahapKartu.belakang) {
          _tahap = _TahapKartu.depan;
          _sudahTerbuka = false;
        } else {
          _tahap = _TahapKartu.belakang;
          _sudahTerbuka = true;
        }
      }
    });
  }

  Future<void> _putarOtomatisJikaKana() async {
    if (_sudahDispose || !mounted || _items.isEmpty) {
      return;
    }
    if (widget.aspekSoal != AspekKotoba.kana) {
      return;
    }

    final settings = context.read<SettingsController>();
    if (!settings.autoPlayOnQuestion) {
      return;
    }

    final berhasil = await _ttsService.bicaraJepang(
      _itemAktif.kotoba.kana,
      speechRate: settings.speechRate,
    );
    if (!mounted || _sudahDispose || berhasil) {
      return;
    }
    _ingatkanVoiceSekali();
  }

  Future<void> _putarManual() async {
    if (_sedangTransisi || _sudahDispose) {
      return;
    }

    final settings = context.read<SettingsController>();
    final berhasil = await _ttsService.bicaraJepang(
      _itemAktif.kotoba.kana,
      speechRate: settings.speechRate,
    );
    if (!mounted || _sudahDispose || berhasil) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _ttsService.pesanErrorTerakhir ??
              'Voice Jepang (ja-JP) belum terpasang. Unduh di Pengaturan HP '
                  '(Text-to-Speech), atau cek panduan di menu Pengaturan aplikasi.',
        ),
      ),
    );
  }

  Future<void> _jawabBelum() async {
    if (_sedangTransisi || _sudahDispose) {
      return;
    }

    final progress = context.read<ProgressRepository>();
    final entry = _itemAktif;

    setState(() => _sedangTransisi = true);
    await _ttsService.berhenti();
    await progress.catatSalah(entry.progressKey);
    if (!mounted || _sudahDispose) {
      return;
    }

    _jumlahSalah++;
    _daftarSalah.add(entry);
    _lanjutAtauSelesai();
  }

  Future<void> _jawabHafal() async {
    if (_sedangTransisi || _sudahDispose) {
      return;
    }

    final settings = context.read<SettingsController>();
    final kana = _itemAktif.kotoba.kana;

    setState(() => _sedangTransisi = true);
    _jumlahBenar++;

    final hasilTts = await FeedbackAudioHelper.putarFeedbackBenar(
      soundService: _soundService,
      ttsService: _ttsService,
      kana: kana,
      playCorrectSound: settings.correctSoundEnabled,
      speakOnCorrect: settings.speakOnCorrect,
      speechRate: settings.speechRate,
      isCancelled: () => _sudahDispose || !mounted,
    );

    if (!mounted || _sudahDispose) {
      return;
    }
    if (hasilTts == false) {
      _ingatkanVoiceSekali();
    }

    _lanjutAtauSelesai();
  }

  void _lanjutAtauSelesai() {
    if (_indeks + 1 < _items.length) {
      setState(() {
        _indeks++;
        _tahap = _TahapKartu.depan;
        _sudahTerbuka = false;
        _sedangTransisi = false;
      });
      _putarOtomatisJikaKana();
      return;
    }

    final judulDasar = widget.judulSesi;
    final judulUlangi = judulDasar.endsWith('(Ulangi)')
        ? judulDasar
        : '$judulDasar (Ulangi)';
    final aspekSoal = widget.aspekSoal;
    final aspekJawaban = widget.aspekJawaban;
    final semuaAwal = List<KotobaEntry>.from(_items);

    final hasil = SessionResult(
      judulSesi: judulDasar,
      mode: ModeLatihan.flashcard,
      aspekSoal: aspekSoal,
      aspekJawaban: aspekJawaban,
      jumlahBenar: _jumlahBenar,
      jumlahSalah: _jumlahSalah,
      daftarSalah: _daftarSalah,
    );

    Navigator.of(context).pushReplacement(
      AppRoute.ke<void>(
        SessionResultScreen(
          hasil: hasil,
          onUlangiSalah: (resultContext, salah) {
            Navigator.of(resultContext).pushReplacement(
              AppRoute.ke<void>(
                FlashcardScreen(
                  judulSesi: judulUlangi,
                  daftarItem: salah,
                  aspekSoal: aspekSoal,
                  aspekJawaban: aspekJawaban,
                ),
              ),
            );
          },
          onUlangiSemua: (resultContext) {
            Navigator.of(resultContext).pushReplacement(
              AppRoute.ke<void>(
                FlashcardScreen(
                  judulSesi: judulDasar,
                  daftarItem: semuaAwal,
                  aspekSoal: aspekSoal,
                  aspekJawaban: aspekJawaban,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _ingatkanVoiceSekali() {
    if (_sudahIngatkanVoice || !mounted) {
      return;
    }
    _sudahIngatkanVoice = true;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Voice Jepang (ja-JP) belum terpasang. Lihat panduan unduh di menu '
          'Pengaturan.',
        ),
      ),
    );
  }
}
