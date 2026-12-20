import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_route.dart';
import '../../core/sound/feedback_audio_helper.dart';
import '../../core/sound/sound_service.dart';
import '../../core/theme/kotoba_colors.dart';
import '../../core/tts/tts_service.dart';
import '../../core/utils/kotoba_enums.dart';
import '../../data/models/kotoba_entry.dart';
import '../../data/repositories/bab_repository.dart';
import '../../data/repositories/progress_repository.dart';
import '../chapter/furigana_text.dart';
import '../review/correct_answer_overlay.dart';
import '../review/session_result.dart';
import '../review/session_result_screen.dart';
import '../settings/settings_controller.dart';
import 'multiple_choice_helper.dart';

class MultipleChoiceScreen extends StatefulWidget {
  final String judulSesi;
  final List<KotobaEntry> daftarItem;
  final AspekKotoba aspekSoal;
  final AspekKotoba aspekJawaban;
  final List<KotobaEntry> kolamPengecoh;

  const MultipleChoiceScreen({
    super.key,
    required this.judulSesi,
    required this.daftarItem,
    required this.aspekSoal,
    required this.aspekJawaban,
    this.kolamPengecoh = const [],
  });

  @override
  State<MultipleChoiceScreen> createState() => _MultipleChoiceScreenState();
}

class _MultipleChoiceScreenState extends State<MultipleChoiceScreen> {
  late final TtsService _ttsService;
  late final SoundService _soundService;
  late final List<KotobaEntry> _items;
  late final List<KotobaEntry> _kolamPengecoh;
  late final List<KotobaEntry> _kolamTambahan;

  final List<KotobaEntry> _daftarSalah = <KotobaEntry>[];
  List<PilihanGandaOpsi> _opsiAktif = const [];

  int _indeks = 0;
  int _jumlahBenar = 0;
  int _jumlahSalah = 0;
  int _tokenSoal = 0;

  int? _indeksDipilih;
  bool _jawabanBenar = false;
  bool _sedangTransisi = false;
  bool _sudahIngatkanVoice = false;
  bool _sudahDispose = false;
  bool _terakhirBenarAdalahAkhir = false;

  KotobaEntry? _entryTerakhirBenar;
  DateTime? _waktuTampilBenar;

  bool get _sudahDinilai => _indeksDipilih != null;

  KotobaEntry get _itemAktif => _items[_indeks];

  @override
  void initState() {
    super.initState();
    _ttsService = context.read<TtsService>();
    _soundService = context.read<SoundService>();
    _items = List<KotobaEntry>.from(widget.daftarItem);
    _kolamPengecoh = widget.kolamPengecoh.isNotEmpty
        ? List<KotobaEntry>.from(widget.kolamPengecoh)
        : List<KotobaEntry>.from(widget.daftarItem);
    _kolamTambahan = _ambilSemuaEntryDariRepo();

    if (_items.isNotEmpty) {
      _opsiAktif = _buatOpsiUntuk(_items[0]);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_sudahDispose && mounted) {
          _putarOtomatisJikaKana();
        }
      });
    }
  }

  @override
  void dispose() {
    _sudahDispose = true;
    _tokenSoal++;
    _ttsService.berhenti();
    _soundService.berhenti();
    super.dispose();
  }

  List<KotobaEntry> _ambilSemuaEntryDariRepo() {
    final repo = context.read<BabRepository>();
    final hasil = <KotobaEntry>[];
    for (final bab in repo.daftarBab) {
      for (final kotoba in bab.kotoba) {
        hasil.add(KotobaEntry(nomorBab: bab.nomor, kotoba: kotoba));
      }
    }
    return hasil;
  }

  List<PilihanGandaOpsi> _buatOpsiUntuk(KotobaEntry target) {
    return MultipleChoiceHelper.buatOpsi(
      target: target,
      kolamUtama: _items,
      kolamPengecoh: _kolamPengecoh,
      kolamTambahan: _kolamTambahan,
      aspekJawaban: widget.aspekJawaban,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (_items.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Pilihan Ganda'),
          backgroundColor: colorScheme.inversePrimary,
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
    final isTerakhir = _indeks + 1 >= _items.length;
    final tampilPopUpBenar = _sudahDinilai && _jawabanBenar;

    return Scaffold(
      appBar: AppBar(
        title: Text('Pilihan Ganda • ${_indeks + 1}/${_items.length}'),
        backgroundColor: colorScheme.inversePrimary,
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
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.0, end: progresNilai),
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      builder: (context, nilai, _) {
                        return LinearProgressIndicator(
                          value: nilai,
                          borderRadius: BorderRadius.circular(4),
                        );
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      final adalahBaru = child.key == ValueKey<int>(_indeks);
                      final awal = adalahBaru
                          ? const Offset(0.10, 0.0)
                          : const Offset(-0.08, 0.0);
                      final geser = Tween<Offset>(
                        begin: awal,
                        end: Offset.zero,
                      ).animate(animation);
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(position: geser, child: child),
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey<int>(_indeks),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildKartuSoal(context, entry),
                          const SizedBox(height: 16),
                          if (_opsiAktif.length < 4)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Text(
                                'Catatan: hanya tersedia ${_opsiAktif.length} opsi '
                                'unik dari data bab yang ada.',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          for (var i = 0; i < _opsiAktif.length; i++)
                            _buildKartuOpsi(context, i, _opsiAktif[i]),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            alignment: Alignment.topCenter,
                            child: (_sudahDinilai && !_jawabanBenar)
                                ? Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: _buildKartuInfoSalah(context, entry),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              _buildFooterAksi(context, isTerakhir),
            ],
          ),
          CorrectAnswerOverlay(
            visible: tampilPopUpBenar,
            entry: _entryTerakhirBenar ?? entry,
            isTerakhir: _terakhirBenarAdalahAkhir,
            bisaLewati: _sedangTransisi,
            onSkip: _lewatiJedaDanLanjut,
          ),
        ],
      ),
    );
  }

  Widget _buildFooterAksi(BuildContext context, bool isTerakhir) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    Widget isiFooter;
    if (!_sudahDinilai) {
      isiFooter = Center(
        child: Text(
          'Pilih 1 jawaban. Jika benar, pop-up muncul dan otomatis lanjut '
          'setelah suara selesai.',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      );
    } else if (_jawabanBenar) {
      isiFooter = const SizedBox.shrink();
    } else {
      isiFooter = SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: _lanjutAtauSelesai,
          icon: Icon(
            isTerakhir ? Icons.assessment_outlined : Icons.arrow_forward,
          ),
          label: Text(isTerakhir ? 'Lihat Hasil' : 'Lanjut'),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 72),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
        ),
        child: Center(child: isiFooter),
      ),
    );
  }

  Widget _buildKartuSoal(BuildContext context, KotobaEntry entry) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final kotoba = entry.kotoba;

    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                widget.aspekSoal == AspekKotoba.kana && kotoba.hasKanji
                    ? 'SOAL • Kana / Kanji'
                    : 'SOAL • ${widget.aspekSoal.label}',
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (widget.aspekSoal == AspekKotoba.kana)
              FuriganaText(
                kana: kotoba.kana,
                kanji: kotoba.kanji,
                mainStyle: textTheme.displaySmall,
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
          ],
        ),
      ),
    );
  }

  Widget _buildKartuOpsi(
    BuildContext context,
    int index,
    PilihanGandaOpsi opsi,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final labelHuruf = String.fromCharCode(65 + index);
    final isTerpilih = index == _indeksDipilih;
    final kotoba = opsi.entry.kotoba;

    Color warnaLatar = colorScheme.surface;
    Color warnaBorder = colorScheme.outlineVariant;
    Color warnaTeks = colorScheme.onSurface;
    IconData? ikonStatus;
    var opacity = 1.0;

    if (_sudahDinilai) {
      if (opsi.isBenar) {
        warnaLatar = colorScheme.secondaryContainer;
        warnaBorder = colorScheme.secondary;
        warnaTeks = colorScheme.onSecondaryContainer;
        ikonStatus = Icons.check_circle_outline;
      } else if (isTerpilih) {
        warnaLatar = colorScheme.errorContainer;
        warnaBorder = colorScheme.error;
        warnaTeks = colorScheme.onErrorContainer;
        ikonStatus = Icons.cancel_outlined;
      } else {
        warnaTeks = colorScheme.onSurfaceVariant;
        opacity = 0.45;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: opacity,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: warnaLatar,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: warnaBorder,
              width: (_sudahDinilai && (opsi.isBenar || isTerpilih)) ? 1.5 : 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _sudahDinilai ? null : () => _pilihOpsi(index),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor:
                            _sudahDinilai && (opsi.isBenar || isTerpilih)
                            ? warnaTeks.withValues(alpha: 0.14)
                            : colorScheme.surfaceContainerHighest,
                        foregroundColor:
                            _sudahDinilai && (opsi.isBenar || isTerpilih)
                            ? warnaTeks
                            : colorScheme.onSurfaceVariant,
                        child: Text(
                          labelHuruf,
                          style: textTheme.labelMedium?.copyWith(
                            color: _sudahDinilai && (opsi.isBenar || isTerpilih)
                                ? warnaTeks
                                : colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: widget.aspekJawaban == AspekKotoba.kana
                            ? FuriganaText(
                                kana: kotoba.kana,
                                kanji: kotoba.kanji,
                                alignment: CrossAxisAlignment.start,
                                mainStyle: textTheme.titleLarge?.copyWith(
                                  color: warnaTeks,
                                ),
                                furiganaStyle: textTheme.labelSmall?.copyWith(
                                  color: warnaTeks,
                                ),
                              )
                            : Text(
                                widget.aspekJawaban == AspekKotoba.romaji
                                    ? kotoba.romaji
                                    : kotoba.displayArti,
                                style: textTheme.titleMedium?.copyWith(
                                  color: warnaTeks,
                                ),
                              ),
                      ),
                      if (ikonStatus != null) ...[
                        const SizedBox(width: 8),
                        Icon(ikonStatus, color: warnaTeks),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKartuInfoSalah(BuildContext context, KotobaEntry entry) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final kotoba = entry.kotoba;
    final warnaTeks = colorScheme.onErrorContainer;

    return Card(
      color: colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Belum tepat. Jawaban benar:',
              style: textTheme.titleSmall?.copyWith(
                color: warnaTeks,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            FuriganaText(
              kana: kotoba.kana,
              kanji: kotoba.kanji,
              alignment: CrossAxisAlignment.start,
              mainStyle: textTheme.titleLarge?.copyWith(color: warnaTeks),
              furiganaStyle: textTheme.labelSmall?.copyWith(color: warnaTeks),
            ),
            const SizedBox(height: 4),
            Text(
              kotoba.romaji,
              style: textTheme.bodyMedium?.copyWith(
                color: warnaTeks,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              kotoba.displayArti,
              style: textTheme.bodyMedium?.copyWith(color: warnaTeks),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pilihOpsi(int index) async {
    if (_sudahDinilai || _sudahDispose) {
      return;
    }

    final token = _tokenSoal;
    final settings = context.read<SettingsController>();
    final progress = context.read<ProgressRepository>();
    final entry = _itemAktif;
    final benar = _opsiAktif[index].isBenar;

    setState(() {
      _indeksDipilih = index;
      _jawabanBenar = benar;
      _sedangTransisi = benar;
      if (benar) {
        _entryTerakhirBenar = entry;
        _terakhirBenarAdalahAkhir = _indeks + 1 >= _items.length;
        _waktuTampilBenar = DateTime.now();
        _jumlahBenar++;
      } else {
        _waktuTampilBenar = null;
        _jumlahSalah++;
        _daftarSalah.add(entry);
      }
    });

    if (benar) {
      final hasilTts = await FeedbackAudioHelper.putarFeedbackBenar(
        soundService: _soundService,
        ttsService: _ttsService,
        kana: entry.kotoba.kana,
        playCorrectSound: settings.correctSoundEnabled,
        speakOnCorrect: settings.speakOnCorrect,
        speechRate: settings.speechRate,
        isCancelled: () => _sudahDispose || !mounted || token != _tokenSoal,
      );

      if (!mounted || _sudahDispose || token != _tokenSoal) {
        return;
      }
      if (hasilTts == false) {
        _ingatkanVoiceSekali();
      }

      final adaAudio = settings.correctSoundEnabled || hasilTts == true;
      await Future<void>.delayed(Duration(milliseconds: adaAudio ? 350 : 650));

      if (!mounted || _sudahDispose || token != _tokenSoal) {
        return;
      }

      _lanjutAtauSelesai();
      return;
    }

    await _ttsService.berhenti();
    await progress.catatSalah(entry.progressKey);
  }

  Future<void> _lewatiJedaDanLanjut() async {
    if (_sudahDispose || !_sudahDinilai || !_jawabanBenar || !_sedangTransisi) {
      return;
    }
    if (_waktuTampilBenar != null) {
      final selisihMs = DateTime.now()
          .difference(_waktuTampilBenar!)
          .inMilliseconds;
      if (selisihMs < 180) {
        return;
      }
    }

    final skipToken = ++_tokenSoal;
    setState(() => _sedangTransisi = false);
    await _ttsService.berhenti();
    await _soundService.berhenti();
    if (!mounted || _sudahDispose || skipToken != _tokenSoal) {
      return;
    }
    _lanjutAtauSelesai();
  }

  void _lanjutAtauSelesai() {
    if (_sudahDispose || !mounted) {
      return;
    }

    _tokenSoal++;
    _waktuTampilBenar = null;

    if (_indeks + 1 < _items.length) {
      setState(() {
        _indeks++;
        _indeksDipilih = null;
        _jawabanBenar = false;
        _sedangTransisi = false;
        _opsiAktif = _buatOpsiUntuk(_items[_indeks]);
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
    final kolamPengecoh = List<KotobaEntry>.from(_kolamPengecoh);

    final hasil = SessionResult(
      judulSesi: judulDasar,
      mode: ModeLatihan.pilihanGanda,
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
                MultipleChoiceScreen(
                  judulSesi: judulUlangi,
                  daftarItem: salah,
                  aspekSoal: aspekSoal,
                  aspekJawaban: aspekJawaban,
                  kolamPengecoh: kolamPengecoh,
                ),
              ),
            );
          },
          onUlangiSemua: (resultContext) {
            Navigator.of(resultContext).pushReplacement(
              AppRoute.ke<void>(
                MultipleChoiceScreen(
                  judulSesi: judulDasar,
                  daftarItem: semuaAwal,
                  aspekSoal: aspekSoal,
                  aspekJawaban: aspekJawaban,
                  kolamPengecoh: kolamPengecoh,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _putarOtomatisJikaKana() async {
    if (_sudahDispose || !mounted || _items.isEmpty) {
      return;
    }
    if (widget.aspekSoal != AspekKotoba.kana) {
      return;
    }

    final token = _tokenSoal;
    final settings = context.read<SettingsController>();
    if (!settings.autoPlayOnQuestion) {
      return;
    }

    final berhasil = await _ttsService.bicaraJepang(
      _itemAktif.kotoba.kana,
      speechRate: settings.speechRate,
    );
    if (!mounted || _sudahDispose || token != _tokenSoal || berhasil) {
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
              'Voice Jepang (ja-JP) belum terpasang. Lihat panduan unduh di '
                  'menu Pengaturan.',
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
