import 'package:flutter/material.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const renk = Color(0xFF14605A);
    return MaterialApp(
      title: 'Çeviri',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: renk),
      darkTheme: ThemeData(colorSchemeSeed: renk, brightness: Brightness.dark),
      home: const CeviriSayfasi(),
    );
  }
}

class CeviriSayfasi extends StatefulWidget {
  const CeviriSayfasi({super.key});

  @override
  State<CeviriSayfasi> createState() => _CeviriSayfasiState();
}

class _CeviriSayfasiState extends State<CeviriSayfasi> {
  final _metin = TextEditingController();
  final _modeller = OnDeviceTranslatorModelManager();
  final _cevirmen = OnDeviceTranslator(
    sourceLanguage: TranslateLanguage.english,
    targetLanguage: TranslateLanguage.turkish,
  );

  String _sonuc = '';
  String? _hata;
  bool _hazir = false;
  bool _mesgul = false;

  @override
  void initState() {
    super.initState();
    _modelleriKontrolEt();
  }

  Future<void> _modelleriKontrolEt() async {
    final en = await _modeller.isModelDownloaded(TranslateLanguage.english.bcpCode);
    final tr = await _modeller.isModelDownloaded(TranslateLanguage.turkish.bcpCode);
    if (mounted) setState(() => _hazir = en && tr);
  }

  // Yalnızca ilk kullanımda internet gerekir.
  Future<void> _modelleriIndir() async {
    setState(() {
      _mesgul = true;
      _hata = null;
    });
    try {
      for (final dil in [TranslateLanguage.english, TranslateLanguage.turkish]) {
        await _modeller.downloadModel(dil.bcpCode, isWifiRequired: false);
      }
      await _modelleriKontrolEt();
    } catch (e) {
      _hata = 'İndirilemedi. İnternet bağlantını kontrol edip tekrar dene.';
    }
    if (mounted) setState(() => _mesgul = false);
  }

  Future<void> _cevir() async {
    final girdi = _metin.text.trim();
    if (girdi.isEmpty) return;
    setState(() {
      _mesgul = true;
      _hata = null;
    });
    try {
      _sonuc = await _cevirmen.translateText(girdi);
    } catch (e) {
      _hata = 'Çeviri yapılamadı. Tekrar dene.';
    }
    if (mounted) setState(() => _mesgul = false);
  }

  @override
  void dispose() {
    _metin.dispose();
    _cevirmen.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('İngilizceden Türkçeye')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _metin,
              minLines: 4,
              maxLines: 8,
              decoration: const InputDecoration(
                hintText: 'İngilizce metni yaz',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _mesgul ? null : (_hazir ? _cevir : _modelleriIndir),
              child: Text(_hazir ? 'Çevir' : 'Dil paketini indir'),
            ),
            if (_mesgul) const LinearProgressIndicator(),
            if (_hata != null)
              Text(_hata!, style: TextStyle(color: tema.colorScheme.error)),
            if (_sonuc.isNotEmpty) ...[
              const SizedBox(height: 24),
              SelectableText(_sonuc, style: tema.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text('Google Çeviri ile çevrildi', style: tema.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}
