import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'urun_model.dart';
import 'sepetim_sayfasi.dart';

// ── Fırça & Yırtık tipleri ────────────────────────────────────
enum _FircaTipi { normal, kalin, spray, nokta, silgi, yirtik }

enum _YirtikTipi { ince, orta, kalin, uclu, hasarli, diagonal, uzun, kisa }

// ── Çizim verisi ──────────────────────────────────────────────
class _Nokta {
  final Offset konum;
  final Color renk;
  final double kalinlik;
  final _FircaTipi tip;
  final _YirtikTipi yirtikTip;
  const _Nokta({
    required this.konum,
    required this.renk,
    required this.kalinlik,
    required this.tip,
    this.yirtikTip = _YirtikTipi.orta,
  });
}

class _Satir {
  final List<_Nokta> noktalar;
  _Satir(this.noktalar);
}

// ── ValueNotifier ile çizim state'i ──────────────────────────
class _CizimState extends ChangeNotifier {
  final List<_Satir> satirlar = [];
  _Satir? aktif;

  void basla(Offset p, Color r, double k, _FircaTipi f, _YirtikTipi y) {
    aktif = _Satir([
      _Nokta(konum: p, renk: r, kalinlik: k, tip: f, yirtikTip: y),
    ]);
    notifyListeners();
  }

  void devam(Offset p, Color r, double k, _FircaTipi f, _YirtikTipi y) {
    aktif?.noktalar.add(
      _Nokta(konum: p, renk: r, kalinlik: k, tip: f, yirtikTip: y),
    );
    notifyListeners();
  }

  void bitir() {
    if (aktif != null) {
      satirlar.add(aktif!);
      aktif = null;
    }
    notifyListeners();
  }

  void geriAl() {
    if (satirlar.isNotEmpty) {
      satirlar.removeLast();
      notifyListeners();
    }
  }

  void temizle() {
    satirlar.clear();
    aktif = null;
    notifyListeners();
  }
}

// ── Painter ───────────────────────────────────────────────────
class _CizimPainter extends CustomPainter {
  final List<_Satir> satirlar;
  final _Satir? aktif;
  _CizimPainter(this.satirlar, this.aktif) : super();

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in [...satirlar, if (aktif != null) aktif!]) {
      _ciz(canvas, s);
    }
  }

  void _ciz(Canvas canvas, _Satir satir) {
    if (satir.noktalar.isEmpty) return;
    if (satir.noktalar.length == 1) {
      final n = satir.noktalar.first;
      if (n.tip == _FircaTipi.silgi) return;
      canvas.drawCircle(
        n.konum,
        n.kalinlik / 2,
        Paint()
          ..color = n.renk
          ..style = PaintingStyle.fill,
      );
      return;
    }
    for (int i = 0; i < satir.noktalar.length - 1; i++) {
      final n1 = satir.noktalar[i];
      final n2 = satir.noktalar[i + 1];
      _segment(canvas, n1, n2, i);
    }
  }

  void _segment(Canvas canvas, _Nokta n1, _Nokta n2, int i) {
    switch (n1.tip) {
      case _FircaTipi.normal:
        canvas.drawLine(
          n1.konum,
          n2.konum,
          Paint()
            ..color = n1.renk
            ..strokeWidth = n1.kalinlik
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke,
        );
      case _FircaTipi.kalin:
        canvas.drawLine(
          n1.konum,
          n2.konum,
          Paint()
            ..color = n1.renk
            ..strokeWidth = n1.kalinlik * 2
            ..strokeCap = StrokeCap.square
            ..style = PaintingStyle.stroke,
        );
      case _FircaTipi.spray:
        if (i % 2 == 0) {
          final r = n1.kalinlik * 1.5;
          for (int j = 0; j < 8; j++) {
            final dx = (j * 37 % 20) - 10.0;
            final dy = (j * 53 % 20) - 10.0;
            if (dx * dx + dy * dy < r * r) {
              canvas.drawCircle(
                Offset(n1.konum.dx + dx, n1.konum.dy + dy),
                1.2,
                Paint()
                  ..color = n1.renk
                  ..style = PaintingStyle.fill,
              );
            }
          }
        }
      case _FircaTipi.nokta:
        if (i % 4 == 0) {
          canvas.drawCircle(
            n1.konum,
            n1.kalinlik * 0.7,
            Paint()
              ..color = n1.renk
              ..style = PaintingStyle.fill,
          );
        }
      case _FircaTipi.silgi:
        canvas.drawLine(
          n1.konum,
          n2.konum,
          Paint()
            ..color = Colors.transparent
            ..blendMode = BlendMode.clear
            ..strokeWidth = n1.kalinlik * 2.5
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke,
        );
      case _FircaTipi.yirtik:
        _yirtik(canvas, n1, n2, i);
    }
  }

  void _yirtik(Canvas canvas, _Nokta n1, _Nokta n2, int i) {
    switch (n1.yirtikTip) {
      case _YirtikTipi.ince:
        if (i % 2 == 0) {
          canvas.drawLine(
            n1.konum,
            n2.konum,
            Paint()
              ..color = const Color(0xFF222222)
              ..strokeWidth = 1.2
              ..strokeCap = StrokeCap.butt
              ..style = PaintingStyle.stroke,
          );
        }
      case _YirtikTipi.orta:
        final ox = (i % 2 == 0) ? 2.0 : -2.0;
        final oy = (i % 3 == 0) ? 1.5 : -1.0;
        canvas.drawLine(
          Offset(n1.konum.dx + ox, n1.konum.dy + oy),
          Offset(n2.konum.dx - ox, n2.konum.dy - oy),
          Paint()
            ..color = const Color(0xFF111111)
            ..strokeWidth = 3.0
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke,
        );
      case _YirtikTipi.kalin:
        canvas.drawLine(
          n1.konum,
          n2.konum,
          Paint()
            ..color = Colors.black
            ..strokeWidth = 9
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke,
        );
        if (i % 3 == 0) {
          canvas.drawLine(
            Offset(n1.konum.dx + 1, n1.konum.dy),
            Offset(n2.konum.dx + 1, n2.konum.dy),
            Paint()
              ..color = const Color(0xFFCCCCCC)
              ..strokeWidth = 1.5
              ..strokeCap = StrokeCap.butt
              ..style = PaintingStyle.stroke,
          );
        }
      case _YirtikTipi.uclu:
        for (final off in [-5.0, 0.0, 5.0]) {
          canvas.drawLine(
            Offset(n1.konum.dx + off, n1.konum.dy),
            Offset(n2.konum.dx + off, n2.konum.dy),
            Paint()
              ..color = const Color(0xFF1A1A1A)
              ..strokeWidth = off == 0 ? 2.5 : 0.8
              ..strokeCap = StrokeCap.butt
              ..style = PaintingStyle.stroke,
          );
        }
      case _YirtikTipi.hasarli:
        canvas.drawLine(
          n1.konum,
          n2.konum,
          Paint()
            ..color = const Color(0xFF1A1A1A)
            ..strokeWidth = 5
            ..strokeCap = StrokeCap.square
            ..style = PaintingStyle.stroke,
        );
        if (i % 3 == 0) {
          canvas.drawLine(
            Offset(n1.konum.dx - 4, n1.konum.dy - 6),
            Offset(n1.konum.dx + 4, n1.konum.dy + 6),
            Paint()
              ..color = const Color(0xFF555555)
              ..strokeWidth = 1.2
              ..strokeCap = StrokeCap.butt
              ..style = PaintingStyle.stroke,
          );
        }
      case _YirtikTipi.diagonal:
        canvas.drawLine(
          n1.konum,
          n2.konum,
          Paint()
            ..color = const Color(0xFF1A1A1A)
            ..strokeWidth = 2.5
            ..strokeCap = StrokeCap.butt
            ..style = PaintingStyle.stroke,
        );
        if (i % 4 == 0) {
          final p = Paint()
            ..color = const Color(0xFF8B6914)
            ..strokeWidth = 1.0
            ..style = PaintingStyle.stroke;
          canvas.drawLine(
            Offset(n1.konum.dx - 3, n1.konum.dy - 3),
            Offset(n1.konum.dx + 3, n1.konum.dy + 3),
            p,
          );
          canvas.drawLine(
            Offset(n1.konum.dx + 3, n1.konum.dy - 3),
            Offset(n1.konum.dx - 3, n1.konum.dy + 3),
            p,
          );
        }
      case _YirtikTipi.uzun:
        for (final off in [-1.5, 1.5]) {
          canvas.drawLine(
            Offset(n1.konum.dx + off, n1.konum.dy),
            Offset(n2.konum.dx + off, n2.konum.dy),
            Paint()
              ..color = off == -1.5
                  ? const Color(0xFF111111)
                  : const Color(0xFF555555)
              ..strokeWidth = off == -1.5 ? 1.5 : 1.0
              ..strokeCap = StrokeCap.butt
              ..style = PaintingStyle.stroke,
          );
        }
      case _YirtikTipi.kisa:
        if (i % 3 != 2) {
          canvas.drawLine(
            n1.konum,
            n2.konum,
            Paint()
              ..color = const Color(0xFF1A1A1A)
              ..strokeWidth = 4.5
              ..strokeCap = StrokeCap.butt
              ..style = PaintingStyle.stroke,
          );
        }
    }
  }

  @override
  bool shouldRepaint(_CizimPainter o) => true;
}

// ── Sadece Canvas — ModelViewer'dan bağımsız rebuild ─────────
class _CizimKatmani extends StatefulWidget {
  final _CizimState state;
  final _FircaTipi firca;
  final _YirtikTipi yirtikTip;
  final Color renk;
  final double kalinlik;

  const _CizimKatmani({
    required this.state,
    required this.firca,
    required this.yirtikTip,
    required this.renk,
    required this.kalinlik,
  });

  @override
  State<_CizimKatmani> createState() => _CizimKatmaniState();
}

class _CizimKatmaniState extends State<_CizimKatmani> {
  @override
  void initState() {
    super.initState();
    widget.state.addListener(_guncelle);
  }

  @override
  void dispose() {
    widget.state.removeListener(_guncelle);
    super.dispose();
  }

  void _guncelle() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (d) => widget.state.basla(
        d.localPosition,
        widget.renk,
        widget.kalinlik,
        widget.firca,
        widget.yirtikTip,
      ),
      onPanUpdate: (d) => widget.state.devam(
        d.localPosition,
        widget.renk,
        widget.kalinlik,
        widget.firca,
        widget.yirtikTip,
      ),
      onPanEnd: (_) => widget.state.bitir(),
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _CizimPainter(widget.state.satirlar, widget.state.aktif),
          child: Container(color: Colors.transparent),
        ),
      ),
    );
  }
}

// ── Model Viewer — hiç rebuild edilmez ───────────────────────
class _ModelKatmani extends StatelessWidget {
  final String model;
  const _ModelKatmani({required this.model});

  String get _path => model == 'Kargo Pantolon'
      ? 'assets/models/kahverengikargo.glb'
      : 'assets/models/pantolon_model.glb';

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ModelViewer(
        key: ValueKey(model),
        src: _path,
        alt: '3D $model',
        autoRotate: false,
        cameraControls: false,
        backgroundColor: const Color(0xFF2A2D3E),
      ),
    );
  }
}

// ── Yırtık Model Verisi ───────────────────────────────────────
class _YirtikModel {
  final _YirtikTipi tip;
  final String ad;
  final String aciklama;
  final IconData ikon;
  const _YirtikModel({
    required this.tip,
    required this.ad,
    required this.aciklama,
    required this.ikon,
  });
}

const List<_YirtikModel> _yirtikModeller = [
  _YirtikModel(
    tip: _YirtikTipi.ince,
    ad: 'İnce',
    aciklama: 'Kesik çizgi',
    ikon: Icons.remove,
  ),
  _YirtikModel(
    tip: _YirtikTipi.orta,
    ad: 'Orta',
    aciklama: 'Klasik yırtık',
    ikon: Icons.horizontal_rule,
  ),
  _YirtikModel(
    tip: _YirtikTipi.kalin,
    ad: 'Kalın',
    aciklama: 'Derin + şerit',
    ikon: Icons.maximize,
  ),
  _YirtikModel(
    tip: _YirtikTipi.uclu,
    ad: '3\'lü',
    aciklama: 'Üç paralel',
    ikon: Icons.format_align_justify,
  ),
  _YirtikModel(
    tip: _YirtikTipi.hasarli,
    ad: 'Hasar',
    aciklama: 'Çapraz izler',
    ikon: Icons.auto_fix_off,
  ),
  _YirtikModel(
    tip: _YirtikTipi.diagonal,
    ad: 'Çapraz',
    aciklama: 'Altın çarpı',
    ikon: Icons.trending_up,
  ),
  _YirtikModel(
    tip: _YirtikTipi.uzun,
    ad: 'Uzun',
    aciklama: 'Çift paralel',
    ikon: Icons.drag_handle,
  ),
  _YirtikModel(
    tip: _YirtikTipi.kisa,
    ad: 'Kesik',
    aciklama: 'Aralıklı bantlar',
    ikon: Icons.short_text,
  ),
];

// ── Ana Ekran ─────────────────────────────────────────────────
class PantolonAtolyeEkrani extends StatefulWidget {
  const PantolonAtolyeEkrani({super.key});
  @override
  State<PantolonAtolyeEkrani> createState() => _PantolonAtolyeEkraniState();
}

class _PantolonAtolyeEkraniState extends State<PantolonAtolyeEkrani>
    with SingleTickerProviderStateMixin {
  static const Color _anaRenk = Color(0xFF041A3B);

  // Model — değişince ModelKatmani yeniden oluşturulur ama canvas korunur
  String _seciliModel = 'Kargo Pantolon';
  final _modelTipleri = ['Kargo Pantolon', 'Skinny Jeans'];

  // Çizim state — ModelViewer'dan bağımsız
  final _cizimState = _CizimState();

  // Araç ayarları
  _FircaTipi _firca = _FircaTipi.normal;
  _YirtikTipi _yirtikTip = _YirtikTipi.orta;
  Color _renk = const Color(0xFF1565C0);
  double _kalinlik = 8;

  late final TabController _tabController;

  static const _fircaListesi = [
    {'tip': _FircaTipi.normal, 'ikon': Icons.brush, 'ad': 'Fırça'},
    {'tip': _FircaTipi.kalin, 'ikon': Icons.edit, 'ad': 'Marker'},
    {'tip': _FircaTipi.spray, 'ikon': Icons.grain, 'ad': 'Sprey'},
    {'tip': _FircaTipi.nokta, 'ikon': Icons.circle, 'ad': 'Leke'},
    {'tip': _FircaTipi.silgi, 'ikon': Icons.auto_fix_normal, 'ad': 'Silgi'},
  ];

  static const _renkPaleti = [
    Color(0xFF1565C0),
    Color(0xFF1A1A1A),
    Color(0xFF9E9E9E),
    Colors.white,
    Color(0xFF8B4513),
    Color(0xFF8B0000),
    Color(0xFF006400),
    Colors.orange,
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _cizimState.dispose();
    super.dispose();
  }

  void _renkSec() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(
          'Renk Seç',
          style: TextStyle(color: _anaRenk, fontWeight: FontWeight.bold),
        ),
        content: ColorPicker(
          pickerColor: _renk,
          onColorChanged: (c) => setState(() => _renk = c),
          enableAlpha: false,
          pickerAreaHeightPercent: 0.5,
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

  void _temizle() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Çizimi Temizle'),
        content: const Text('Tüm çizimler silinecek. Emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              _cizimState.temizle();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Temizle', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _sepeteEkle() {
    Sepet().ekle(
      UrunModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        ad: '$_seciliModel (Atölye Tasarım)',
        renk: 'Özel',
        model: _seciliModel,
        fiyat: _seciliModel == 'Kargo Pantolon' ? 849.90 : 599.90,
        resimYolu: '',
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$_seciliModel özel tasarım sepete eklendi!'),
        backgroundColor: _anaRenk,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C2E),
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
          'PANTOLON ATÖLYESİ',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.undo, color: Colors.white),
            onPressed: _cizimState.geriAl,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.white),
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
          // ── Model seçici ──
          Container(
            color: _anaRenk.withValues(alpha: 0.85),
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(
              children: [
                ..._modelTipleri.map((m) {
                  final sec = _seciliModel == m;
                  return GestureDetector(
                    onTap: () => setState(() => _seciliModel = m),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8, bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: sec ? Colors.amber : Colors.white12,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: sec ? Colors.amber : Colors.white24,
                        ),
                      ),
                      child: Text(
                        m,
                        style: TextStyle(
                          color: sec ? Colors.black : Colors.white70,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

          // ── Tab Bar ──
          Container(
            color: _anaRenk.withValues(alpha: 0.85),
            child: TabBar(
              controller: _tabController,
              indicatorColor: Colors.amber,
              indicatorWeight: 3,
              labelColor: Colors.amber,
              unselectedLabelColor: Colors.white54,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
              tabs: const [
                Tab(icon: Icon(Icons.brush, size: 18), text: 'Fırça & Boya'),
                Tab(
                  icon: Icon(Icons.content_cut, size: 18),
                  text: 'Yırtık Modeller',
                ),
              ],
            ),
          ),

          // ── 3D Model + Canvas (izole edilmiş) ──
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(10, 10, 10, 0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.blue.shade800, width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // ✅ ModelViewer — kendi RepaintBoundary'si var, rebuild edilmez
                    _ModelKatmani(model: _seciliModel),

                    // ✅ Canvas — ModelViewer'dan tamamen bağımsız setState
                    _CizimKatmani(
                      state: _cizimState,
                      firca: _firca,
                      yirtikTip: _yirtikTip,
                      renk: _renk,
                      kalinlik: _kalinlik,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Araç Paneli ──
          SizedBox(
            height: 155,
            child: TabBarView(
              controller: _tabController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                // Fırça Paneli
                Container(
                  color: const Color(0xFF1C1C2E),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 62,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: _fircaListesi.map((f) {
                            final tip = f['tip'] as _FircaTipi;
                            final sec = _firca == tip;
                            const renkMap = {
                              _FircaTipi.normal: Colors.blue,
                              _FircaTipi.kalin: Colors.purple,
                              _FircaTipi.spray: Colors.teal,
                              _FircaTipi.nokta: Colors.orange,
                              _FircaTipi.silgi: Colors.red,
                              _FircaTipi.yirtik: Colors.brown,
                            };
                            final c = renkMap[tip] ?? Colors.blue;
                            return GestureDetector(
                              onTap: () => setState(() => _firca = tip),
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: sec
                                      ? c.withValues(alpha: 0.25)
                                      : Colors.white10,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: sec ? c : Colors.white12,
                                    width: sec ? 1.5 : 1,
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      f['ikon'] as IconData,
                                      color: sec ? c : Colors.white54,
                                      size: 22,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      f['ad'] as String,
                                      style: TextStyle(
                                        color: sec ? c : Colors.white38,
                                        fontSize: 10,
                                        fontWeight: sec
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      Row(
                        children: [
                          if (_firca != _FircaTipi.silgi) ...[
                            SizedBox(
                              height: 30,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                shrinkWrap: true,
                                children: [
                                  ..._renkPaleti.map(
                                    (c) => GestureDetector(
                                      onTap: () => setState(() => _renk = c),
                                      child: Container(
                                        margin: const EdgeInsets.only(right: 5),
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          color: c,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color:
                                                _renk.toARGB32() == c.toARGB32()
                                                ? Colors.blue
                                                : Colors.white30,
                                            width:
                                                _renk.toARGB32() == c.toARGB32()
                                                ? 3
                                                : 1,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: _renkSec,
                                    child: Container(
                                      margin: const EdgeInsets.only(right: 4),
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        gradient: const SweepGradient(
                                          colors: [
                                            Colors.red,
                                            Colors.yellow,
                                            Colors.green,
                                            Colors.cyan,
                                            Colors.blue,
                                            Colors.purple,
                                            Colors.red,
                                          ],
                                        ),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white30,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.add,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ] else
                            const Text(
                              'Silgi aktif',
                              style: TextStyle(
                                color: Colors.orange,
                                fontSize: 12,
                              ),
                            ),
                          const Spacer(),
                          const Icon(
                            Icons.line_weight,
                            color: Colors.white38,
                            size: 14,
                          ),
                          SizedBox(
                            width: 80,
                            child: Slider(
                              value: _kalinlik,
                              min: 2,
                              max: 35,
                              activeColor: Colors.white70,
                              inactiveColor: Colors.white12,
                              onChanged: (v) => setState(() => _kalinlik = v),
                            ),
                          ),
                          Text(
                            '${_kalinlik.round()}px',
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Yırtık Paneli
                Container(
                  color: const Color(0xFF1C1C2E),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '  Stil seç → 3D model üzerine çiz',
                        style: TextStyle(color: Colors.white38, fontSize: 11),
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: _yirtikModeller.map((m) {
                            final sec = _yirtikTip == m.tip;
                            return GestureDetector(
                              onTap: () => setState(() {
                                _yirtikTip = m.tip;
                                _firca = _FircaTipi.yirtik;
                                _tabController.animateTo(0);
                              }),
                              child: Container(
                                margin: const EdgeInsets.only(right: 10),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: sec
                                      ? Colors.brown.withValues(alpha: 0.35)
                                      : Colors.white.withValues(alpha: 0.06),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: sec
                                        ? Colors.brown.shade300
                                        : Colors.white12,
                                    width: sec ? 2 : 1,
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      m.ikon,
                                      color: sec
                                          ? Colors.brown.shade200
                                          : Colors.white38,
                                      size: 24,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      m.ad,
                                      style: TextStyle(
                                        color: sec
                                            ? Colors.brown.shade100
                                            : Colors.white60,
                                        fontWeight: sec
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      m.aciklama,
                                      style: TextStyle(
                                        color: sec
                                            ? Colors.brown.shade200
                                            : Colors.white30,
                                        fontSize: 9,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Sepete Ekle ──
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: ElevatedButton.icon(
              onPressed: _sepeteEkle,
              icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
              label: const Text(
                'TASARIMI KAYDET VE SEPETE EKLE',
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
    );
  }
}
