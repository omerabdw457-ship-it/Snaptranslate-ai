import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:wortise/wortise.dart';

const _background = Color(0xFF090D16);
const _surface = Color(0xFF141B29);
const _surfaceRaised = Color(0xFF1B2435);
const _accent = Color(0xFFB5A1FF);
const _mint = Color(0xFF70E1D2);
const _wortiseAppKey = '059a3611-7883-4699-b06e-20d3bfd1472e';
const _rewardedAdUnitId = '28d06ad3-7e17-48f7-a4a9-287ff15ad9bc';
const _bannerAdUnitId = 'f063e059-5352-4b97-ace8-d690a2af4f07';

class SnapTranslateApp extends StatefulWidget {
  const SnapTranslateApp({super.key});

  @override
  State<SnapTranslateApp> createState() => _SnapTranslateAppState();
}

class _SnapTranslateAppState extends State<SnapTranslateApp> {
  bool _adsEnabled = false;

  @override
  void initState() {
    super.initState();
    unawaited(_initializeWortise());
  }

  Future<void> _initializeWortise() async {
    try {
      await WortiseSdk.initialize(_wortiseAppKey).timeout(
        const Duration(seconds: 5),
      );
      if (mounted) setState(() => _adsEnabled = true);
    } catch (error, stackTrace) {
      debugPrint('Wortise initialization failed; continuing without ads: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _accent,
      brightness: Brightness.dark,
      surface: _surface,
    );
    return MaterialApp(
      title: 'SnapTranslate AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: _background,
        cardColor: _surface,
        dividerColor: Colors.white.withValues(alpha: 0.09),
        appBarTheme: const AppBarTheme(
          backgroundColor: _background,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: _surfaceRaised,
          contentTextStyle: const TextStyle(color: Colors.white),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: _background.withValues(alpha: 0.72),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: _accent, width: 1.4),
          ),
        ),
      ),
      home: _SplashTransition(adsEnabled: _adsEnabled),
    );
  }
}

class _SplashTransition extends StatefulWidget {
  const _SplashTransition({required this.adsEnabled});

  final bool adsEnabled;

  @override
  State<_SplashTransition> createState() => _SplashTransitionState();
}

class _SplashTransitionState extends State<_SplashTransition> {
  Timer? _timer;
  bool _showHome = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1450), () {
      if (mounted) setState(() => _showHome = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 550),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.98, end: 1).animate(animation),
          child: child,
        ),
      ),
      child: _showHome
          ? ScannerHomeScreen(
              key: const ValueKey('home'),
              adsEnabled: widget.adsEnabled,
            )
          : const _SplashScreen(key: ValueKey('splash')),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_accent, Color(0xFF795BDF)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: _accent.withValues(alpha: 0.24),
                    blurRadius: 40,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(
                Icons.document_scanner_rounded,
                size: 46,
                color: Color(0xFF111021),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'SnapTranslate AI',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Read it. Understand it. Keep moving.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.58),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ScannerHomeScreen extends StatefulWidget {
  const ScannerHomeScreen({required this.adsEnabled, super.key});

  final bool adsEnabled;

  @override
  State<ScannerHomeScreen> createState() => _ScannerHomeScreenState();
}

class _ScannerHomeScreenState extends State<ScannerHomeScreen> {
  final FlutterTts _tts = FlutterTts();
  final ImagePicker _imagePicker = ImagePicker();
  RewardedAd? _rewardedAd;
  Future<void> Function()? _pendingRewardedAction;
  Timer? _pendingRewardedTimer;

  String _sourceText = '';
  String _summaryText = '';
  String _translationText = '';
  TranslateLanguage _sourceLanguage = TranslateLanguage.english;
  TranslateLanguage _targetLanguage = TranslateLanguage.arabic;
  double _speechRate = 0.48;
  DateTime? _lastBackPress;
  bool _isWorking = false;
  bool _isCheckingAd = false;

  static const Map<String, TranslateLanguage> _languages = {
    'English': TranslateLanguage.english,
    'العربية': TranslateLanguage.arabic,
  };

  @override
  void initState() {
    super.initState();
    _initializeAds();
  }

  @override
  void didUpdateWidget(covariant ScannerHomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.adsEnabled && widget.adsEnabled) _initializeAds();
  }

  void _initializeAds() {
    if (!widget.adsEnabled || _rewardedAd != null) return;
    _rewardedAd = RewardedAd(
      _rewardedAdUnitId,
      listener: _onRewardedAdEvent,
      reloadOnDismissed: true,
    );
    unawaited(_loadRewardedAd());
  }

  @override
  void dispose() {
    unawaited(_tts.stop());
    _pendingRewardedTimer?.cancel();
    final ad = _rewardedAd;
    if (ad != null) unawaited(ad.destroy());
    super.dispose();
  }

  Future<void> _loadRewardedAd() async {
    final ad = _rewardedAd;
    if (ad == null) return;
    try {
      await ad.loadAd().timeout(const Duration(seconds: 8));
    } catch (error, stackTrace) {
      debugPrint('Wortise rewarded ad load failed: $error\n$stackTrace');
    }
  }

  void _onRewardedAdEvent(RewardedAdEvent event, dynamic _) {
    if (event == RewardedAdEvent.COMPLETED ||
        event == RewardedAdEvent.DISMISSED ||
        event == RewardedAdEvent.FAILED_TO_LOAD ||
        event == RewardedAdEvent.FAILED_TO_SHOW) {
      _continuePendingRewardedAction();
    }
  }

  void _continuePendingRewardedAction() {
    final action = _pendingRewardedAction;
    if (action == null) return;
    _pendingRewardedTimer?.cancel();
    _pendingRewardedTimer = null;
    if (mounted) {
      setState(() => _pendingRewardedAction = null);
    } else {
      _pendingRewardedAction = null;
      return;
    }
    unawaited(action());
  }

  Future<void> _runFeature(Future<void> Function() action) async {
    if (_isWorking || _isCheckingAd || _pendingRewardedAction != null) return;
    final ad = _rewardedAd;
    if (ad == null) {
      await action();
      return;
    }

    var available = false;
    setState(() => _isCheckingAd = true);
    try {
      available = await ad.isAvailable.timeout(const Duration(seconds: 1));
    } catch (error, stackTrace) {
      debugPrint('Wortise rewarded ad availability check failed: $error\n$stackTrace');
    }

    if (!mounted) return;
    if (!available) {
      setState(() => _isCheckingAd = false);
      await action();
      unawaited(_loadRewardedAd());
      return;
    }

    setState(() => _isCheckingAd = false);
    _pendingRewardedAction = action;
    _pendingRewardedTimer = Timer(
      const Duration(seconds: 60),
      _continuePendingRewardedAction,
    );
    try {
      final shown = await ad.showAd().timeout(const Duration(seconds: 5));
      if (!shown) _continuePendingRewardedAction();
    } catch (error, stackTrace) {
      debugPrint('Wortise rewarded ad could not be shown: $error\n$stackTrace');
      _continuePendingRewardedAction();
    }
  }

  Future<void> _pickAndRecognize(ImageSource source) async {
    try {
      final image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 88,
      );
      if (image == null || !mounted) return;

      setState(() {
        _isWorking = true;
        _summaryText = '';
        _translationText = '';
      });

      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      String recognized;
      try {
        final result = await recognizer.processImage(
          InputImage.fromFile(File(image.path)),
        );
        recognized = result.text.trim();
      } finally {
        await recognizer.close();
      }

      if (!mounted) return;
      setState(() {
        _sourceText = recognized;
        _isWorking = false;
      });
      if (recognized.isEmpty) {
        _showMessage(
          'No text detected. Try a sharper image or paste the text manually.',
        );
      }
    } catch (error, stackTrace) {
      debugPrint('On-device text recognition failed: $error\n$stackTrace');
      if (!mounted) return;
      setState(() => _isWorking = false);
      _showMessage('Could not read that image. Please try another one.');
    }
  }

  Future<void> _openTextEditor() async {
    final editedText = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => _TextEditorScreen(initialText: _sourceText),
      ),
    );
    if (editedText == null || !mounted) return;
    setState(() {
      _sourceText = editedText.trim();
      _summaryText = '';
      _translationText = '';
    });
  }

  Future<void> _summarize() async {
    final text = _sourceText.trim();
    if (text.isEmpty) return;
    setState(() {
      _isWorking = true;
      _summaryText = '';
    });
    await Future<void>.delayed(const Duration(milliseconds: 40));
    final result = _buildExtractiveSummary(text);
    if (!mounted) return;
    setState(() {
      _summaryText = result;
      _isWorking = false;
    });
  }

  Future<void> _translate() async {
    final text = _sourceText.trim();
    if (text.isEmpty) return;
    if (_sourceLanguage == _targetLanguage) {
      _showMessage('Choose different source and target languages.');
      return;
    }

    Future<void> _requestTranslation() async {
      if (_sourceLanguage == _targetLanguage) {
        _showMessage('Choose different source and target languages.');
        return;
      }
      await _runFeature(_translate);
    }

    setState(() {
      _isWorking = true;
      _translationText = '';
    });
    OnDeviceTranslator? translator;
    try {
      translator = OnDeviceTranslator(
        sourceLanguage: _sourceLanguage,
        targetLanguage: _targetLanguage,
      );
      final translated = await translator
          .translateText(text)
          .timeout(const Duration(seconds: 30));
      if (!mounted) return;
      setState(() {
        _translationText = translated;
        _isWorking = false;
      });
    } catch (error, stackTrace) {
      debugPrint('On-device translation failed: $error\n$stackTrace');
      if (!mounted) return;
      setState(() => _isWorking = false);
      _showMessage(
        'Translation runs on-device. Download this language model once while online, then try again.',
      );
    } finally {
      await translator?.close();
    }
  }

  Future<void> _speak(String text) async {
    if (text.trim().isEmpty) return;
    try {
      await _tts.setSpeechRate(_speechRate);
      await _tts.speak(text);
    } catch (error, stackTrace) {
      debugPrint('Text-to-speech failed: $error\n$stackTrace');
      _showMessage('Speech playback is unavailable on this device.');
    }
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    _showMessage('Copied to clipboard.');
  }

  Future<void> _share(String text) async {
    try {
      await SharePlus.instance.share(ShareParams(text: text));
    } catch (error, stackTrace) {
      debugPrint('Text sharing failed: $error\n$stackTrace');
      _showMessage('Could not open the share sheet.');
    }
  }

  void _showPrivacyPolicy() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Row(
          children: [
            Icon(Icons.shield_outlined, color: _mint),
            SizedBox(width: 10),
            Expanded(child: Text('Privacy Policy')),
          ],
        ),
        content: const SingleChildScrollView(
          child: Text(
            'SnapTranslate processes selected images and text on your device with Google ML Kit. '
            'Translation language models may need to be downloaded once while you are online; '
            'after download, translation and summaries run locally. '
            'Camera and gallery access are used only when you choose an image. '
            'Sharing sends text only to the app you select. '
            'Wortise may process advertising data under its own privacy policy when ads are enabled. '
            'This app does not send your scanned text to a SnapTranslate server.',
            style: TextStyle(height: 1.55),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _handleBack(bool didPop) {
    if (didPop) return;
    final now = DateTime.now();
    final previous = _lastBackPress;
    if (previous != null &&
        now.difference(previous) <= const Duration(seconds: 2)) {
      SystemNavigator.pop();
      return;
    }
    _lastBackPress = now;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Press back again to exit'),
          duration: Duration(seconds: 2),
        ),
      );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final hasText = _sourceText.trim().isNotEmpty;
    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => _handleBack(didPop),
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 20,
          title: const Row(
            children: [
              Icon(Icons.document_scanner_rounded, color: _accent, size: 24),
              SizedBox(width: 10),
              Text(
                'SnapTranslate',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Privacy Policy',
              onPressed: _showPrivacyPolicy,
              icon: const Icon(Icons.info_outline_rounded),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          top: false,
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildWelcomeCard(),
                    const SizedBox(height: 22),
                    _buildInputActions(),
                    const SizedBox(height: 20),
                    _buildSourceTextCard(hasText),
                    if (hasText) ...[
                      const SizedBox(height: 18),
                      _buildLanguageSelector(),
                      const SizedBox(height: 14),
                      _buildFeatureActions(),
                      const SizedBox(height: 16),
                      _buildSpeechControls(),
                    ],
                    if (_isWorking || _isCheckingAd) ...[
                      const SizedBox(height: 18),
                      const LinearProgressIndicator(
                        minHeight: 3,
                        color: _accent,
                        backgroundColor: _surfaceRaised,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isCheckingAd
                            ? 'Checking ad availability…'
                            : 'Working on your device…',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 12,
                        ),
                      ),
                    ],
                    if (_summaryText.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      _buildOutputCard(
                        title: 'AI Summary',
                        subtitle: 'Smart extractive summary · On device',
                        text: _summaryText,
                        icon: Icons.auto_awesome_rounded,
                        color: _accent,
                      ),
                    ],
                    if (_translationText.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _buildOutputCard(
                        title: 'Pro Translate',
                        subtitle:
                            '${_languageLabel(_sourceLanguage)} → ${_languageLabel(_targetLanguage)} · On device',
                        text: _translationText,
                        icon: Icons.translate_rounded,
                        color: _mint,
                      ),
                    ],
                  ]),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: widget.adsEnabled
            ? SafeArea(
                top: false,
                child: Container(
                  height: 58,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _surface,
                    border: Border(
                      top: BorderSide(
                        color: Colors.white.withValues(alpha: 0.07),
                      ),
                    ),
                  ),
                  child: const BannerAd(
                    adUnitId: _bannerAdUnitId,
                    adSize: AdSize.HEIGHT_50,
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF282144), Color(0xFF172F38)],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Text(
              'YOUR POCKET READER',
              style: TextStyle(
                color: _mint,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'Make every word\nwork for you.',
            style: TextStyle(
              fontSize: 27,
              height: 1.12,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.7,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Scan, listen, summarize or translate — privately on your device.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              height: 1.4,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 62,
          child: FilledButton.icon(
            onPressed: _isWorking ||
                    _isCheckingAd ||
                    _pendingRewardedAction != null
                ? null
                : () => _pickAndRecognize(ImageSource.camera),
            icon: const Icon(Icons.camera_alt_rounded, size: 23),
            label: const Text(
              'Scan with camera',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: _accent,
              foregroundColor: const Color(0xFF17132A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
        ),
        const SizedBox(height: 11),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _isWorking ||
                        _isCheckingAd ||
                        _pendingRewardedAction != null
                    ? null
                    : () => _pickAndRecognize(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Gallery'),
                style: _secondaryButtonStyle(),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _isWorking ||
                        _isCheckingAd ||
                        _pendingRewardedAction != null
                    ? null
                    : _openTextEditor,
                icon: const Icon(Icons.edit_note_rounded),
                label: const Text('Paste / Edit'),
                style: _secondaryButtonStyle(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Offline OCR reads Latin text. Paste or edit Arabic text to translate it.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.48),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  ButtonStyle _secondaryButtonStyle() {
    return OutlinedButton.styleFrom(
      foregroundColor: Colors.white,
      side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
      backgroundColor: _surface,
      minimumSize: const Size.fromHeight(52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  Widget _buildSourceTextCard(bool hasText) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: hasText
              ? _accent.withValues(alpha: 0.35)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'YOUR TEXT',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
              if (hasText)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Edit text',
                  onPressed: _openTextEditor,
                  icon: const Icon(Icons.edit_outlined, size: 19),
                ),
            ],
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: hasText
                ? SelectableText(
                    _sourceText,
                    key: ValueKey(_sourceText),
                    maxLines: 8,
                    style: const TextStyle(height: 1.55, fontSize: 14),
                  )
                : Padding(
                    key: const ValueKey('empty'),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    child: Row(
                      children: [
                        Icon(
                          Icons.text_snippet_outlined,
                          color: Colors.white.withValues(alpha: 0.45),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Your scanned or pasted text will appear here.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.55),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          if (hasText) ...[
            const SizedBox(height: 13),
            Row(
              children: [
                _TextAction(
                  label: 'Listen',
                  icon: Icons.volume_up_outlined,
                  onPressed: () => _speak(_sourceText),
                ),
                const SizedBox(width: 8),
                _TextAction(
                  label: 'Copy',
                  icon: Icons.copy_rounded,
                  onPressed: () => _copy(_sourceText),
                ),
                const SizedBox(width: 8),
                _TextAction(
                  label: 'Share',
                  icon: Icons.ios_share_rounded,
                  onPressed: () => _share(_sourceText),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLanguageSelector() {
    return Row(
      children: [
        Expanded(
          child: _languageDropdown(
            label: 'FROM',
            value: _sourceLanguage,
            onChanged: (value) {
              if (value != null) setState(() => _sourceLanguage = value);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 19, left: 7, right: 7),
          child: Icon(
            Icons.arrow_forward_rounded,
            size: 18,
            color: Colors.white.withValues(alpha: 0.55),
          ),
        ),
        Expanded(
          child: _languageDropdown(
            label: 'TO',
            value: _targetLanguage,
            onChanged: (value) {
              if (value != null) setState(() => _targetLanguage = value);
            },
          ),
        ),
      ],
    );
  }

  Widget _languageDropdown({
    required String label,
    required TranslateLanguage value,
    required ValueChanged<TranslateLanguage?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 5, bottom: 7),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
        ),
        DropdownButtonFormField<TranslateLanguage>(
          value: value,
          isExpanded: true,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          ),
          dropdownColor: _surfaceRaised,
          items: _languages.entries
              .map(
                (entry) => DropdownMenuItem(
                  value: entry.value,
                  child: Text(entry.key, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildFeatureActions() {
    return Row(
      children: [
        Expanded(
          child: _FeatureButton(
            label: 'AI Summary',
            icon: Icons.auto_awesome_rounded,
            color: _accent,
            onPressed: _isWorking ||
                    _isCheckingAd ||
                    _pendingRewardedAction != null ||
                    _sourceText.trim().isEmpty
                ? null
                : () => _runFeature(_summarize),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: _FeatureButton(
            label: 'Pro Translate',
            icon: Icons.translate_rounded,
            color: _mint,
            onPressed: _isWorking ||
                    _isCheckingAd ||
                    _pendingRewardedAction != null ||
                    _sourceText.trim().isEmpty
                ? null
                : _requestTranslation,
          ),
        ),
      ],
    );
  }

  Widget _buildSpeechControls() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 8),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.graphic_eq_rounded, color: _mint, size: 19),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'Speech speed',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '${(_speechRate / 0.48).toStringAsFixed(1)}×',
                style: const TextStyle(color: _mint, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          Slider(
            value: _speechRate,
            min: 0.25,
            max: 0.85,
            divisions: 12,
            activeColor: _mint,
            onChanged: (value) => setState(() => _speechRate = value),
          ),
        ],
      ),
    );
  }

  Widget _buildOutputCard({
    required String title,
    required String subtitle,
    required String text,
    required IconData icon,
    required Color color,
  }) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.52),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SelectableText(text, style: const TextStyle(height: 1.55)),
            const SizedBox(height: 12),
            Row(
              children: [
                _TextAction(
                  label: 'Listen',
                  icon: Icons.volume_up_outlined,
                  onPressed: () => _speak(text),
                  color: color,
                ),
                const SizedBox(width: 8),
                _TextAction(
                  label: 'Copy',
                  icon: Icons.copy_rounded,
                  onPressed: () => _copy(text),
                  color: color,
                ),
                const SizedBox(width: 8),
                _TextAction(
                  label: 'Share',
                  icon: Icons.ios_share_rounded,
                  onPressed: () => _share(text),
                  color: color,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TextEditorScreen extends StatefulWidget {
  const _TextEditorScreen({required this.initialText});

  final String initialText;

  @override
  State<_TextEditorScreen> createState() => _TextEditorScreenState();
}

class _TextEditorScreenState extends State<_TextEditorScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
    if (clipboard?.text == null) return;
    _controller
      ..text = clipboard!.text!
      ..selection = TextSelection.collapsed(offset: _controller.text.length);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paste / Edit Text'),
        actions: [
          TextButton.icon(
            onPressed: _pasteFromClipboard,
            icon: const Icon(Icons.content_paste_rounded),
            label: const Text('Paste'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add text to read, summarize or translate.',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.62)),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  expands: true,
                  minLines: null,
                  maxLines: null,
                  textAlignVertical: TextAlignVertical.top,
                  keyboardType: TextInputType.multiline,
                  decoration: const InputDecoration(
                    hintText: 'Paste or type your text here…',
                    contentPadding: EdgeInsets.all(16),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).pop(_controller.text),
                icon: const Icon(Icons.check_rounded),
                label: const Text('Use this text'),
                style: FilledButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: const Color(0xFF17132A),
                  minimumSize: const Size.fromHeight(54),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TextAction extends StatelessWidget {
  const _TextAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color = _accent,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 15, color: color),
      label: Text(label, style: TextStyle(color: color, fontSize: 12)),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

class _FeatureButton extends StatelessWidget {
  const _FeatureButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
      style: FilledButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.14),
        foregroundColor: color,
        disabledBackgroundColor: _surface,
        disabledForegroundColor: Colors.white38,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

String _buildExtractiveSummary(String text) {
  var sentences = text
      .split(RegExp(r'(?<=[.!?؟])\s+|[\r\n]+'))
      .map((sentence) => sentence.trim())
      .where((sentence) => sentence.isNotEmpty)
      .toList();

  if (sentences.length == 1) {
    final words = sentences.single.split(RegExp(r'\s+'));
    if (words.length <= 45) return text;
    sentences = [
      for (var start = 0; start < words.length; start += 32)
        words.skip(start).take(32).join(' '),
    ];
  }
  if (sentences.length <= 1) return text;

  const stopWords = {
    'about',
    'after',
    'also',
    'and',
    'are',
    'because',
    'been',
    'before',
    'being',
    'but',
    'from',
    'have',
    'into',
    'more',
    'most',
    'that',
    'their',
    'there',
    'these',
    'they',
    'this',
    'those',
    'very',
    'were',
    'with',
    'والذي',
    'التي',
    'على',
    'إلى',
    'من',
    'هذا',
    'هذه',
    'هناك',
    'كان',
    'كانت',
    'في',
    'عن',
    'كما',
  };
  final termPattern = RegExp(r'[A-Za-z0-9\u0600-\u06FF]{3,}');
  final frequencies = <String, int>{};
  final sentenceTerms = <List<String>>[];
  for (final sentence in sentences) {
    final terms = termPattern
        .allMatches(sentence.toLowerCase())
        .map((match) => match.group(0)!)
        .where((term) => !stopWords.contains(term))
        .toList();
    sentenceTerms.add(terms);
    for (final term in terms) {
      frequencies.update(term, (count) => count + 1, ifAbsent: () => 1);
    }
  }

  final scores = <int, double>{};
  for (var i = 0; i < sentences.length; i++) {
    final terms = sentenceTerms[i];
    final frequencyScore = terms.fold<int>(
      0,
      (score, term) => score + (frequencies[term] ?? 0),
    );
    final lengthPenalty = terms.isEmpty ? 1 : terms.length;
    final positionBonus = i == 0 ? 1.25 : 1.0;
    scores[i] = (frequencyScore / lengthPenalty) * positionBonus;
  }

  final summaryCount =
      (sentences.length * 0.32).ceil().clamp(1, 4).toInt();
  final chosen = scores.keys.toList()
    ..sort((left, right) => scores[right]!.compareTo(scores[left]!));
  final selected = chosen.take(summaryCount).toList()..sort();
  return selected.map((index) => sentences[index]).join(' ');
}

String _languageLabel(TranslateLanguage language) {
  return language == TranslateLanguage.arabic ? 'Arabic' : 'English';
}
