import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:wortise/wortise_sdk.dart';
import 'package:wortise/rewarded_ad.dart';
import 'package:wortise/banner_ad.dart';
import 'package:wortise/ad_size.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await WortiseSdk.initialize("YOUR_WORTISE_ASSET_KEY");
  runApp(const SnapTranslateApp());
}

class SnapTranslateApp extends StatelessWidget {
  const SnapTranslateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SnapTranslate AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F46E5),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      ),
      home: const ScannerHomeScreen(),
    );
  }
}

class ScannerHomeScreen extends StatefulWidget {
  const ScannerHomeScreen({super.key});

  @override
  State<ScannerHomeScreen> createState() => _ScannerHomeScreenState();
}

class _ScannerHomeScreenState extends State<ScannerHomeScreen> {
  String _extractedText = "";
  String _translatedText = "";
  bool _isProcessing = false;
  TranslateLanguage _targetLanguage = TranslateLanguage.arabic;

  final FlutterTts _flutterTts = FlutterTts();
  late RewardedAd _rewardedAd;

  final String _rewardedUnitId = "YOUR_REWARDED_AD_UNIT_ID";
  final String _bannerUnitId = "YOUR_BANNER_AD_UNIT_ID";

  final Map<String, TranslateLanguage> _languages = {
    'Arabic (العربية)': TranslateLanguage.arabic,
    'English': TranslateLanguage.english,
    'French (Français)': TranslateLanguage.french,
    'Spanish (Español)': TranslateLanguage.spanish,
    'Turkish (Türkçe)': TranslateLanguage.turkish,
    'German (Deutsch)': TranslateLanguage.german,
  };

  @override
  void initState() {
    super.initState();
    _initRewardedAd();
  }

  void _initRewardedAd() {
    _rewardedAd = RewardedAd(_rewardedUnitId, (event, args) {
      if (event == RewardedAdEvent.COMPLETED || event == RewardedAdEvent.DISMISSED) {
        _performTranslation();
        _rewardedAd.loadAd();
      }
    });
    _rewardedAd.loadAd();
  }

  Future<void> _pickAndScanImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source, imageQuality: 85);
    if (pickedFile == null) return;

    setState(() {
      _isProcessing = true;
      _translatedText = "";
    });

    try {
      final inputImage = InputImage.fromFile(File(pickedFile.path));
      final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);

      setState(() {
        _extractedText = recognizedText.text.trim();
        _isProcessing = false;
      });
      textRecognizer.close();

      if (_extractedText.isEmpty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No text detected. Try a clearer photo.")),
        );
      }
    } catch (e) {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _onTranslatePressed() async {
    if (_extractedText.isEmpty) return;

    if (await _rewardedAd.isAvailable) {
      await _rewardedAd.showAd();
    } else {
      _performTranslation();
      _rewardedAd.loadAd();
    }
  }

  Future<void> _performTranslation() async {
    setState(() => _isProcessing = true);
    try {
      final translator = OnDeviceTranslator(
        sourceLanguage: TranslateLanguage.english,
        targetLanguage: _targetLanguage,
      );
      final result = await translator.translateText(_extractedText);
      setState(() {
        _translatedText = result;
        _isProcessing = false;
      });
      translator.close();
    } catch (e) {
      setState(() => _isProcessing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Downloading AI language model... Please ensure internet is on for first use.")),
        );
      }
    }
  }

  void _copyText(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Copied to clipboard!"), duration: Duration(seconds: 1)),
    );
  }

  Future<void> _speakText(String text) async {
    await _flutterTts.speak(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: Colors.amber),
            SizedBox(width: 8),
            Text("SnapTranslate AI", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          ],
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFEEF2FF), Color(0xFFE0E7FF)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFC7D2FE)),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "Instant AI Document Scanner & Translator",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E1B4B)),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _pickAndScanImage(ImageSource.camera),
                                icon: const Icon(Icons.camera_alt_rounded),
                                label: const Text("Camera"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF4F46E5),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _pickAndScanImage(ImageSource.gallery),
                                icon: const Icon(Icons.photo_library_rounded),
                                label: const Text("Gallery"),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF4F46E5),
                                  side: const BorderSide(color: Color(0xFF4F46E5), width: 1.5),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_isProcessing)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  if (_extractedText.isNotEmpty) ...[
                    _buildResultCard(
                      title: "Extracted Text (OCR)",
                      content: _extractedText,
                      accentColor: const Color(0xFF4F46E5),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text("Select Target Language:", style: TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<TranslateLanguage>(
                            value: _targetLanguage,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            items: _languages.entries.map((entry) {
                              return DropdownMenuItem(
                                value: entry.value,
                                child: Text(entry.key),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _targetLanguage = val);
                            },
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton.icon(
                            onPressed: _onTranslatePressed,
                            icon: const Icon(Icons.auto_awesome),
                            label: const Text("Translate Free with AI ✨"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0D9488),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  if (_translatedText.isNotEmpty)
                    _buildResultCard(
                      title: "AI Translation Result",
                      content: _translatedText,
                      accentColor: const Color(0xFF0D9488),
                    ),
                ],
              ),
            ),
          ),
          Container(
            color: Colors.white,
            child: BannerAd(
              adUnitId: _bannerUnitId,
              adSize: AdSize.HEIGHT_50,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard({required String title, required String content, required Color accentColor}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withOpacity(0.3)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: accentColor, fontSize: 15)),
              Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.volume_up_rounded, color: accentColor, size: 22),
                    onPressed: () => _speakText(content),
                    tooltip: "Listen",
                  ),
                  IconButton(
                    icon: Icon(Icons.copy_rounded, color: accentColor, size: 22),
                    onPressed: () => _copyText(content),
                    tooltip: "Copy",
                  ),
                  IconButton(
                    icon: Icon(Icons.share_rounded, color: accentColor, size: 22),
                    onPressed: () => Share.share(content),
                    tooltip: "Share",
                  ),
                ],
              ),
            ],
          ),
          const Divider(),
          SelectableText(content, style: const TextStyle(fontSize: 15, height: 1.5)),
        ],
      ),
    );
  }
}
