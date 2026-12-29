import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_route.dart';
import '../../core/sound/feedback_audio_helper.dart';
import '../../core/sound/sound_service.dart';
import '../../core/theme/kotoba_colors.dart';
import '../../core/tts/tts_service.dart';
import '../../core/utils/answer_checker.dart';
import '../../core/utils/kotoba_enums.dart';
import '../../data/models/kotoba_entry.dart';
import '../../data/repositories/progress_repository.dart';
import '../chapter/furigana_text.dart';
import '../review/correct_answer_overlay.dart';
import '../review/session_result.dart';
import '../review/session_result_screen.dart';
import '../settings/settings_controller.dart';

class TypingScreen extends StatefulWidget {
  final String judulSesi;
  final List<KotobaEntry> daftarItem;
  final AspekKotoba aspekSoal;
  final AspekKotoba aspekJawaban;

  const TypingScreen({
    super.key,
    required this.judulSesi,
    required this.daftarItem,
    required this.aspekSoal,
    required this.aspekJawaban,
  });

  @override
  State<TypingScreen> createState() => _TypingScreenState();
}

class _TypingScreenState extends State<TypingScreen> {
  late final TtsService _ttsService;
  late final SoundService _soundService;
  late final List<KotobaEntry> _items;

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final List<KotobaEntry> _daftarSalah = <KotobaEntry>[];

  int _indeks = 0;
  int _jumlahBenar = 0;
  int _jumlahSalah = 0;
  int _tokenSoal = 0;

  bool _sudahDinilai = false;
  bool _jawabanBenar = false;
  bool _sedangTransisi = false;
  bool _sudahIngatkanVoice = false;
  bool _sudahDispose = false;
  bool _terakhirBenarAdalahAkhir = false;

  KotobaEntry? _entryTerakhirBenar;
  DateTime? _waktuTampilBenar;

  String _jawabanTerakhirUser = '';
  String? _errorInput;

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
        _mintaFokusInput();
      }
    });
  }

  @override
  void dispose() {
    _sudahDispose = true;
    _tokenSoal++;
    _ttsService.berhenti();
    _soundService.berhenti();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (_items.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Mengetik'),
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
        title: Text('Mengetik • ${_indeks + 1}/${_items.length}'),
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
          SafeArea(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  const SizedBox(height: 16),
                  AnimatedSwitcher(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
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
                      child: _buildKartuSoal(context, entry),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    readOnly: _sudahDinilai,
                    showCursor: !_sudahDinilai,
                    autocorrect: false,
                    enableSuggestions: false,
                    textCapitalization: TextCapitalization.none,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: 'Jawaban (${widget.aspekJawaban.label})',
                      hintText: _hintInput(),
                      errorText: _errorInput,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: _saatInputBerubah,
                    onSubmitted: (_) => _cekManual(),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _catatanInput(),
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  AnimatedSize(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: _buildAreaAksi(context, entry, isTerakhir),
                  ),
                ],
              ),
            ),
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

  Widget _buildAreaAksi(
    BuildContext context,
    KotobaEntry entry,
    bool isTerakhir,
  ) {
    if (!_sudahDinilai || _jawabanBenar) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _sudahDinilai ? null : _lewatiSebagaiSalah,
              child: const Text('Lihat Jawaban'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              onPressed: _sudahDinilai ? null : _cekManual,
              icon: const Icon(Icons.check),
              label: const Text('Cek'),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildKartuFeedbackSalah(context, entry),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _lanjutAtauSelesai,
          icon: Icon(
            isTerakhir ? Icons.assessment_outlined : Icons.arrow_forward,
          ),
          label: Text(isTerakhir ? 'Lihat Hasil' : 'Lanjut'),
        ),
      ],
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

  Widget _buildKartuFeedbackSalah(BuildContext context, KotobaEntry entry) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final kotoba = entry.kotoba;
    final warnaTeks = colorScheme.onErrorContainer;

    return Card(
      color: colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.cancel_outlined, color: warnaTeks),
                const SizedBox(width: 8),
                Text(
                  'Belum tepat',
                  style: textTheme.titleMedium?.copyWith(
                    color: warnaTeks,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Jawaban kamu: $_jawabanTerakhirUser',
              style: textTheme.bodyMedium?.copyWith(color: warnaTeks),
            ),
            Text(
              'Jawaban benar: ${_teksKunciJawaban(entry)}',
              style: textTheme.bodyMedium?.copyWith(
                color: warnaTeks,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Divider(color: warnaTeks.withValues(alpha: 0.25)),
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

  String _hintInput() {
    switch (widget.aspekJawaban) {
      case AspekKotoba.romaji:
        return 'Contoh: ano hito / gakkou';
      case AspekKotoba.arti:
        return 'Ketik salah satu arti bahasa Indonesia';
      case AspekKotoba.kana:
        return 'Ketik hiragana atau katakana';
    }
  }

  String _catatanInput() {
    switch (widget.aspekJawaban) {
      case AspekKotoba.romaji:
        return 'Otomatis lanjut begitu ketikan cocok (shi/si, chi/ti, tsu/tu, '
            'fu/hu diterima; ou ≠ oo). Tekan Cek/Enter bila ingin koreksi manual.';
      case AspekKotoba.arti:
        return 'Otomatis lanjut begitu salah satu arti cocok. Tekan Cek/Enter '
            'atau Lihat Jawaban bila belum tepat.';
      case AspekKotoba.kana:
        return 'Otomatis lanjut begitu kana persis selesai di-commit oleh '
            'keyboard Jepang (IME).';
    }
  }

  String _teksKunciJawaban(KotobaEntry entry) {
    switch (widget.aspekJawaban) {
      case AspekKotoba.romaji:
        return entry.kotoba.romaji;
      case AspekKotoba.arti:
        return entry.kotoba.displayArti;
      case AspekKotoba.kana:
        return entry.kotoba.kana;
    }
  }

  void _mintaFokusInput() {
    if (!_sudahDispose && mounted && !_sudahDinilai) {
      _focusNode.requestFocus();
    }
  }

  void _saatInputBerubah(String _) {
    if (_errorInput != null) {
      setState(() => _errorInput = null);
    }
    if (_sudahDinilai || _sudahDispose) {
      return;
    }

    if (widget.aspekJawaban == AspekKotoba.kana) {
      final composing = _controller.value.composing;
      if (composing.isValid && !composing.isCollapsed) {
        return;
      }
    }

    final rawInput = _controller.text.trim();
    if (rawInput.isEmpty) {
      return;
    }

    final benar = AnswerChecker.cekJawaban(
      input: rawInput,
      kotoba: _itemAktif.kotoba,
      aspekJawaban: widget.aspekJawaban,
    );
    if (benar) {
      _prosesJawabanBenar(rawInput);
    }
  }

  Future<void> _cekManual() async {
    if (_sudahDispose) {
      return;
    }

    if (_sudahDinilai) {
      if (_jawabanBenar && _sedangTransisi) {
        await _lewatiJedaDanLanjut();
      } else if (!_jawabanBenar) {
        _lanjutAtauSelesai();
      }
      return;
    }

    final rawInput = _controller.text.trim();
    if (rawInput.isEmpty) {
      setState(
        () => _errorInput = 'Ketik jawaban dulu, atau tekan "Lihat Jawaban".',
      );
      return;
    }

    final benar = AnswerChecker.cekJawaban(
      input: rawInput,
      kotoba: _itemAktif.kotoba,
      aspekJawaban: widget.aspekJawaban,
    );
    if (benar) {
      await _prosesJawabanBenar(rawInput);
      return;
    }

    await _prosesJawabanSalah(rawInput);
  }

  Future<void> _lewatiSebagaiSalah() async {
    if (_sudahDinilai || _sudahDispose) {
      return;
    }
    final rawInput = _controller.text.trim();
    await _prosesJawabanSalah(rawInput.isEmpty ? '(dilewati)' : rawInput);
  }

  Future<void> _prosesJawabanBenar(String rawInput) async {
    if (_sudahDinilai || _sudahDispose) {
      return;
    }

    final token = _tokenSoal;
    final settings = context.read<SettingsController>();
    final entry = _itemAktif;
    final kana = entry.kotoba.kana;

    setState(() {
      _sudahDinilai = true;
      _jawabanBenar = true;
      _sedangTransisi = true;
      _entryTerakhirBenar = entry;
      _terakhirBenarAdalahAkhir = _indeks + 1 >= _items.length;
      _waktuTampilBenar = DateTime.now();
      _jawabanTerakhirUser = rawInput;
      _errorInput = null;
      _jumlahBenar++;
    });

    final hasilTts = await FeedbackAudioHelper.putarFeedbackBenar(
      soundService: _soundService,
      ttsService: _ttsService,
      kana: kana,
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
  }

  Future<void> _prosesJawabanSalah(String tampilanInput) async {
    if (_sudahDinilai || _sudahDispose) {
      return;
    }

    FocusScope.of(context).unfocus();
    final progress = context.read<ProgressRepository>();
    final entry = _itemAktif;

    setState(() {
      _sudahDinilai = true;
      _jawabanBenar = false;
      _sedangTransisi = false;
      _waktuTampilBenar = null;
      _jawabanTerakhirUser = tampilanInput;
      _errorInput = null;
      _jumlahSalah++;
      _daftarSalah.add(entry);
    });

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
      final perluFokusUlang = !_jawabanBenar;
      setState(() {
        _indeks++;
        _sudahDinilai = false;
        _jawabanBenar = false;
        _sedangTransisi = false;
        _jawabanTerakhirUser = '';
        _errorInput = null;
        _controller.clear();
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_sudahDispose && mounted) {
          _putarOtomatisJikaKana();
          if (perluFokusUlang) {
            _mintaFokusInput();
          }
        }
      });
      return;
    }

    FocusScope.of(context).unfocus();

    final judulDasar = widget.judulSesi;
    final judulUlangi = judulDasar.endsWith('(Ulangi)')
        ? judulDasar
        : '$judulDasar (Ulangi)';
    final aspekSoal = widget.aspekSoal;
    final aspekJawaban = widget.aspekJawaban;
    final semuaAwal = List<KotobaEntry>.from(_items);

    final hasil = SessionResult(
      judulSesi: judulDasar,
      mode: ModeLatihan.mengetik,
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
                TypingScreen(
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
                TypingScreen(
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
