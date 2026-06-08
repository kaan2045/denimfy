import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:image_picker/image_picker.dart';
import 'urun_model.dart';
import 'sepetim_sayfasi.dart';

// ── Katman modeli ─────────────────────────────────────────────
abstract class _Katman {
  Offset konum;
  double olcek;
  _Katman({required this.konum, this.olcek = 1.0});
}

class _YaziKatmani extends _Katman {
  String metin;
  Color renk;
  String font;
  double boyut;
  _YaziKatmani({
    required super.konum,
    required this.metin,
    this.renk = Colors.black,
    this.font = 'Roboto',
    this.boyut = 24,
  });
}

class _FotoKatmani extends _Katman {
  File dosya;
  _FotoKatmani({required super.konum, required this.dosya, super.olcek});
}

// ── Ürün tanımları ────────────────────────────────────────────
class _UrunTanim {
  final String ad;
  final String renk;
  final double fiyat;
  final String resimYolu; // assets/images/...

  const _UrunTanim({
    required this.ad,
    required this.renk,
    required this.fiyat,
    required this.resimYolu,
  });
}

const List<_UrunTanim> _tumUrunler = [
  _UrunTanim(
    ad: 'Tişört',
    renk: 'Beyaz',
    fiyat: 449.90,
    resimYolu: 'assets/images/beyaztisort.jpg',
  ),
  _UrunTanim(
    ad: 'Tişört',
    renk: 'Siyah',
    fiyat: 449.90,
    resimYolu: 'assets/images/siyahtisort.jpg',
  ),
  _UrunTanim(
    ad: 'Tişört',
    renk: 'Lacivert',
    fiyat: 449.90,
    resimYolu: 'assets/images/laciverttisort.jpg',
  ),
  _UrunTanim(
    ad: 'Sweatshirt',
    renk: 'Beyaz',
    fiyat: 699.90,
    resimYolu: 'assets/images/beyazsweatshirt.jpg',
  ),
  _UrunTanim(
    ad: 'Sweatshirt',
    renk: 'Siyah',
    fiyat: 699.90,
    resimYolu: 'assets/images/siyahsweatshirt.jpg',
  ),
  _UrunTanim(
    ad: 'Sweatshirt',
    renk: 'Lacivert',
    fiyat: 699.90,
    resimYolu: 'assets/images/lacivertsweatshirt.jpg',
  ),
  _UrunTanim(
    ad: 'Kazak',
    renk: 'Beyaz',
    fiyat: 849.90,
    resimYolu: 'assets/images/beyazkazak.jpg',
  ),
  _UrunTanim(
    ad: 'Kazak',
    renk: 'Siyah',
    fiyat: 849.90,
    resimYolu: 'assets/images/siyahkazak.jpg',
  ),
  _UrunTanim(
    ad: 'Kazak',
    renk: 'Lacivert',
    fiyat: 849.90,
    resimYolu: 'assets/images/lacivertkazak.jpg',
  ),
];

// ── Ana Ekran ─────────────────────────────────────────────────
class UstGiyimEkrani extends StatefulWidget {
  const UstGiyimEkrani({super.key});

  @override
  State<UstGiyimEkrani> createState() => _UstGiyimEkraniState();
}

class _UstGiyimEkraniState extends State<UstGiyimEkrani> {
  static const Color _anaRenk = Color(0xFF041A3B);

  String _seciliUrun = 'Tişört';
  String _seciliRenk = 'Beyaz';

  final List<String> _urunTipleri = ['Tişört', 'Sweatshirt', 'Kazak'];
  final List<String> _renkler = ['Beyaz', 'Siyah', 'Lacivert'];

  final List<_Katman> _katmanlar = [];
  _Katman? _seciliKatman;

  static const List<String> _fontlar = [
    'Roboto',
    'Serif',
    'Monospace',
    'Cursive',
    'Fantasy',
  ];
  Color _yaziRenk = Colors.black;
  String _yaziFont = 'Roboto';
  double _yaziBoyut = 28;

  final ImagePicker _picker = ImagePicker();

  // Seçili ürün tanımını bul
  _UrunTanim get _seciliTanim => _tumUrunler.firstWhere(
    (u) => u.ad == _seciliUrun && u.renk == _seciliRenk,
    orElse: () => _tumUrunler.first,
  );

  // ── Yazı Ekle ──
  void _yaziEkle() {
    showDialog(
      context: context,
      builder: (_) => _YaziEkleDiyalog(
        baslangicFont: _yaziFont,
        baslangicBoyut: _yaziBoyut,
        baslangicRenk: _yaziRenk,
        fontlar: _fontlar,
        onEkle: (metin, font, boyut, renk) {
          setState(() {
            _yaziFont = font;
            _yaziBoyut = boyut;
            _yaziRenk = renk;
            _katmanlar.add(
              _YaziKatmani(
                konum: const Offset(60, 130),
                metin: metin,
                renk: renk,
                font: font,
                boyut: boyut,
              ),
            );
          });
        },
      ),
    );
  }

  // ── Fotoğraf Ekle ──
  Future<void> _fotografEkle() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null && mounted) {
      setState(() {
        _katmanlar.add(
          _FotoKatmani(
            konum: const Offset(60, 100),
            dosya: File(picked.path),
            olcek: 0.4,
          ),
        );
      });
    }
  }

  // ── Yazı Rengi ──
  void _yaziRengiSec() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(
          'Yazı Rengi',
          style: TextStyle(color: _anaRenk, fontWeight: FontWeight.bold),
        ),
        content: ColorPicker(
          pickerColor: _yaziRenk,
          onColorChanged: (c) => setState(() {
            _yaziRenk = c;
            if (_seciliKatman is _YaziKatmani) {
              (_seciliKatman as _YaziKatmani).renk = c;
            }
          }),
          enableAlpha: false,
          pickerAreaHeightPercent: 0.6,
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: _anaRenk),
            child: const Text('Tamam', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ── Seçiliyi Sil ──
  void _seciliSil() {
    if (_seciliKatman != null) {
      setState(() {
        _katmanlar.remove(_seciliKatman);
        _seciliKatman = null;
      });
    }
  }

  // ── Hepsini Temizle ──
  void _temizle() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tasarımı Temizle'),
        content: const Text(
          'Tüm yazı ve fotoğraflar kaldırılacak. Emin misiniz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _katmanlar.clear();
                _seciliKatman = null;
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Temizle', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ── Sepete Ekle ──
  void _sepeteEkle() {
    final tanim = _seciliTanim;
    Sepet().ekle(
      UrunModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        ad: '${tanim.ad} (Özel Tasarım)',
        renk: tanim.renk,
        model: tanim.ad,
        fiyat: tanim.fiyat,
        resimYolu: tanim.resimYolu,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${tanim.ad} (${tanim.renk}) sepete eklendi!'),
        backgroundColor: _anaRenk,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Sepete Git',
          textColor: Colors.amber,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SepetimSayfasi()),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tanim = _seciliTanim;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: _anaRenk,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
        title: const Text(
          'ÜST GİYİM TASARIM',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        actions: [
          if (_katmanlar.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              tooltip: 'Temizle',
              onPressed: _temizle,
            ),
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined, color: Colors.white),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SepetimSayfasi()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Ürün Seçici ──
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tip seçici (chip)
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: _urunTipleri.map((tip) {
                      final secili = _seciliUrun == tip;
                      return GestureDetector(
                        onTap: () => setState(() => _seciliUrun = tip),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: secili ? _anaRenk : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: secili ? _anaRenk : Colors.grey.shade300,
                            ),
                          ),
                          child: Text(
                            tip,
                            style: TextStyle(
                              color: secili ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 10),
                // Renk seçici (renkli daire)
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: _renkler.map((renk) {
                      final secili = _seciliRenk == renk;
                      final renkKodu = renk == 'Beyaz'
                          ? const Color(0xFFEEEEEE)
                          : renk == 'Siyah'
                          ? const Color(0xFF1A1A1A)
                          : const Color(0xFF041A3B);
                      return GestureDetector(
                        onTap: () => setState(() => _seciliRenk = renk),
                        child: Container(
                          margin: const EdgeInsets.only(right: 10),
                          child: Row(
                            children: [
                              Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: renkKodu,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: secili
                                        ? Colors.blue
                                        : Colors.grey.shade400,
                                    width: secili ? 3 : 1.5,
                                  ),
                                ),
                                child: secili
                                    ? Icon(
                                        Icons.check,
                                        color: renk == 'Beyaz'
                                            ? Colors.black54
                                            : Colors.white,
                                        size: 16,
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                renk,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: secili
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: secili ? _anaRenk : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),

          // ── Araç Çubuğu ──
          Container(
            color: _anaRenk,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                _AracButon(
                  ikon: Icons.text_fields,
                  etiket: 'Yazı Ekle',
                  onTap: _yaziEkle,
                ),
                _AracButon(
                  ikon: Icons.image_outlined,
                  etiket: 'Fotoğraf',
                  onTap: _fotografEkle,
                ),
                if (_seciliKatman is _YaziKatmani) ...[
                  _AracButon(
                    ikon: Icons.color_lens_outlined,
                    etiket: 'Renk',
                    onTap: _yaziRengiSec,
                  ),
                  // Font hızlı değiştirici
                  DropdownButton<String>(
                    value: (_seciliKatman as _YaziKatmani).font,
                    dropdownColor: _anaRenk,
                    iconEnabledColor: Colors.white,
                    underline: const SizedBox(),
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                    items: _fontlar
                        .map(
                          (f) => DropdownMenuItem(
                            value: f,
                            child: Text(
                              f,
                              style: TextStyle(
                                fontFamily: f,
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setState(
                          () => (_seciliKatman as _YaziKatmani).font = v,
                        );
                      }
                    },
                  ),
                ],
                const Spacer(),
                if (_seciliKatman != null)
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                    ),
                    tooltip: 'Katmanı Sil',
                    onPressed: _seciliSil,
                  ),
              ],
            ),
          ),

          // ── Tasarım Tuvali ──
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _seciliKatman = null),
              child: Container(
                margin: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade300),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // ✅ Gerçek ürün fotoğrafı
                      Image.asset(tanim.resimYolu, fit: BoxFit.contain),

                      // Tasarım katmanları
                      ..._katmanlar.map(
                        (k) => _KatmanWidget(
                          katman: k,
                          secili: k == _seciliKatman,
                          onSec: () => setState(() => _seciliKatman = k),
                          onKonumDegis: (p) => setState(() => k.konum = p),
                        ),
                      ),

                      // İpucu
                      if (_katmanlar.isEmpty)
                        Positioned(
                          bottom: 20,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black45,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'Yazı veya fotoğraf ekleyin',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Boyut Kaydırıcı ──
          if (_seciliKatman != null)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Row(
                children: [
                  const Icon(Icons.zoom_out, color: Colors.grey, size: 18),
                  Expanded(
                    child: Slider(
                      value: _seciliKatman!.olcek.clamp(0.1, 4.0),
                      min: 0.1,
                      max: 4.0,
                      activeColor: _anaRenk,
                      onChanged: (v) =>
                          setState(() => _seciliKatman!.olcek = v),
                    ),
                  ),
                  const Icon(Icons.zoom_in, color: _anaRenk, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    '${(_seciliKatman!.olcek * 100).round()}%',
                    style: const TextStyle(
                      color: _anaRenk,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

          // ── Alt Buton ──
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            color: Colors.white,
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${tanim.ad} · ${tanim.renk}',
                      style: const TextStyle(color: Colors.grey, fontSize: 11),
                    ),
                    Text(
                      '₺${tanim.fiyat.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: _anaRenk,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _sepeteEkle,
                    icon: const Icon(
                      Icons.add_shopping_cart,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'SEPETE EKLE',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _anaRenk,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Araç Butonu ───────────────────────────────────────────────
class _AracButon extends StatelessWidget {
  final IconData ikon;
  final String etiket;
  final VoidCallback onTap;
  const _AracButon({
    required this.ikon,
    required this.etiket,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, color: Colors.white, size: 22),
            Text(
              etiket,
              style: const TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Katman Widget ─────────────────────────────────────────────
class _KatmanWidget extends StatefulWidget {
  final _Katman katman;
  final bool secili;
  final VoidCallback onSec;
  final ValueChanged<Offset> onKonumDegis;

  const _KatmanWidget({
    required this.katman,
    required this.secili,
    required this.onSec,
    required this.onKonumDegis,
  });

  @override
  State<_KatmanWidget> createState() => _KatmanWidgetState();
}

class _KatmanWidgetState extends State<_KatmanWidget> {
  Offset _baslangicPos = Offset.zero;
  Offset _baslangicKonum = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final k = widget.katman;
    Widget icerik;

    if (k is _YaziKatmani) {
      icerik = Text(
        k.metin,
        style: TextStyle(
          fontSize: k.boyut,
          color: k.renk,
          fontFamily: k.font,
          fontWeight: FontWeight.bold,
          shadows: const [
            Shadow(color: Colors.black26, blurRadius: 2, offset: Offset(1, 1)),
          ],
        ),
        textAlign: TextAlign.center,
      );
    } else if (k is _FotoKatmani) {
      icerik = Image.file(k.dosya, fit: BoxFit.contain, width: 150);
    } else {
      icerik = const SizedBox();
    }

    return Positioned(
      left: k.konum.dx,
      top: k.konum.dy,
      child: GestureDetector(
        onTap: widget.onSec,
        onPanStart: (d) {
          widget.onSec();
          _baslangicPos = d.globalPosition;
          _baslangicKonum = k.konum;
        },
        onPanUpdate: (d) {
          widget.onKonumDegis(
            _baslangicKonum + (d.globalPosition - _baslangicPos),
          );
        },
        child: Transform.scale(
          scale: k.olcek,
          alignment: Alignment.topLeft,
          child: Container(
            decoration: widget.secili
                ? BoxDecoration(
                    border: Border.all(color: Colors.blue.shade400, width: 2),
                    borderRadius: BorderRadius.circular(6),
                  )
                : null,
            padding: const EdgeInsets.all(4),
            child: icerik,
          ),
        ),
      ),
    );
  }
}

// ── Yazı Ekle Diyalogu (ayrı StatefulWidget) ─────────────────
class _YaziEkleDiyalog extends StatefulWidget {
  final String baslangicFont;
  final double baslangicBoyut;
  final Color baslangicRenk;
  final List<String> fontlar;
  final void Function(String metin, String font, double boyut, Color renk)
  onEkle;

  const _YaziEkleDiyalog({
    required this.baslangicFont,
    required this.baslangicBoyut,
    required this.baslangicRenk,
    required this.fontlar,
    required this.onEkle,
  });

  @override
  State<_YaziEkleDiyalog> createState() => _YaziEkleDiyalogState();
}

class _YaziEkleDiyalogState extends State<_YaziEkleDiyalog> {
  static const Color _anaRenk = Color(0xFF041A3B);

  final TextEditingController _ctrl = TextEditingController();
  late String _font;
  late double _boyut;
  late Color _renk;
  String _onizleme = '';

  @override
  void initState() {
    super.initState();
    _font = widget.baslangicFont;
    _boyut = widget.baslangicBoyut;
    _renk = widget.baslangicRenk;
    _ctrl.addListener(() => setState(() => _onizleme = _ctrl.text));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        'Yazı Ekle',
        style: TextStyle(color: _anaRenk, fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Metin girişi ──
              TextField(
                controller: _ctrl,
                maxLines: 2,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Yazınızı girin...',
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _anaRenk, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Font seçici ──
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Font',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: widget.fontlar.map((f) {
                    final secili = _font == f;
                    return GestureDetector(
                      onTap: () => setState(() => _font = f),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: secili ? _anaRenk : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: secili ? _anaRenk : Colors.grey.shade300,
                          ),
                        ),
                        child: Text(
                          f,
                          style: TextStyle(
                            fontFamily: f,
                            color: secili ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),

              // ── Boyut ──
              Row(
                children: [
                  const Text(
                    'Boyut:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${_boyut.round()}pt',
                    style: const TextStyle(
                      color: _anaRenk,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Slider(
                value: _boyut,
                min: 12,
                max: 72,
                divisions: 60,
                activeColor: _anaRenk,
                onChanged: (v) => setState(() => _boyut = v),
              ),

              // ── Renk seçici (basit renkler) ──
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Renk',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children:
                    [
                      Colors.black,
                      Colors.white,
                      Colors.red,
                      Colors.blue,
                      Colors.yellow,
                      Colors.green,
                      Colors.orange,
                      Colors.purple,
                    ].map((c) {
                      final secili = _renk.toARGB32() == c.toARGB32();
                      return GestureDetector(
                        onTap: () => setState(() => _renk = c),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: secili
                                  ? Colors.blue
                                  : Colors.grey.shade400,
                              width: secili ? 3 : 1,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
              ),
              const SizedBox(height: 14),

              // ── Önizleme ──
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade800,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _onizleme.isEmpty ? 'Önizleme...' : _onizleme,
                  style: TextStyle(
                    fontFamily: _font,
                    fontSize: _boyut.clamp(12, 32),
                    fontWeight: FontWeight.bold,
                    color: _renk,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('İptal', style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton.icon(
          onPressed: () {
            if (_ctrl.text.trim().isNotEmpty) {
              widget.onEkle(_ctrl.text.trim(), _font, _boyut, _renk);
            }
            Navigator.pop(context);
          },
          icon: const Icon(Icons.add, color: Colors.white, size: 18),
          label: const Text('Ekle', style: TextStyle(color: Colors.white)),
          style: ElevatedButton.styleFrom(
            backgroundColor: _anaRenk,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}
