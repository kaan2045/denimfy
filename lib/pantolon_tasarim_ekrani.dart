import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'urun_model.dart';
import 'sepetim_sayfasi.dart';

class PantolonTasarimEkrani extends StatefulWidget {
  final String? baslangicModel;
  final String? baslangicRenk;

  const PantolonTasarimEkrani({
    super.key,
    this.baslangicModel,
    this.baslangicRenk,
  });

  @override
  State<PantolonTasarimEkrani> createState() => _PantolonTasarimEkraniState();
}

class _PantolonTasarimEkraniState extends State<PantolonTasarimEkrani> {
  static const Color _anaRenk = Color(0xFF041A3B);

  late String _seciliModel;
  late String _seciliRenk;
  bool _modelYuklensinMi = false;

  final List<String> _modelTipleri = ['Kargo Pantolon', 'Skinny Jeans'];
  final Map<String, List<String>> _renkSecenekleri = {
    'Kargo Pantolon': ['Kahverengi'],
    'Skinny Jeans': ['Mavi'],
  };

  @override
  void initState() {
    super.initState();
    _seciliModel = widget.baslangicModel ?? 'Kargo Pantolon';
    final renkler = _renkSecenekleri[_seciliModel] ?? ['Kahverengi'];
    _seciliRenk = renkler.contains(widget.baslangicRenk)
        ? widget.baslangicRenk!
        : renkler.first;
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) setState(() => _modelYuklensinMi = true);
    });
  }

  String _getModelPath() {
    if (_seciliModel == 'Kargo Pantolon') {
      return 'assets/models/kahverengikargo.glb';
    }
    return 'assets/models/pantolon_model.glb';
  }

  double _getFiyat() => _seciliModel == 'Kargo Pantolon' ? 849.90 : 599.90;

  void _modelDegistir(String? v) {
    if (v == null) return;
    setState(() {
      _modelYuklensinMi = false;
      _seciliModel = v;
      _seciliRenk = _renkSecenekleri[v]!.first;
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _modelYuklensinMi = true);
    });
  }

  void _sepeteEkle() {
    Sepet().ekle(
      UrunModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        ad: _seciliModel,
        renk: _seciliRenk,
        model: _seciliModel,
        fiyat: _getFiyat(),
        resimYolu: '',
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$_seciliModel ($_seciliRenk) sepete eklendi!'),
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
    final renkler = _renkSecenekleri[_seciliModel] ?? ['Kahverengi'];

    return Scaffold(
      backgroundColor: Colors.white,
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
          '3D MODEL GÖRÜNTÜLEYİCİ',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        actions: [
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
          // 3D Model — döndür, yakınlaştır, pan et
          Expanded(
            flex: 3,
            child: Container(
              margin: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: _modelYuklensinMi
                    ? ModelViewer(
                        key: ValueKey('${_seciliModel}_$_seciliRenk'),
                        src: _getModelPath(),
                        alt: '3D $_seciliModel',
                        autoRotate: true,
                        cameraControls: true,
                        backgroundColor: const Color(0xFFF5F5F5),
                      )
                    : const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              color: _anaRenk,
                              strokeWidth: 3,
                            ),
                            SizedBox(height: 12),
                            Icon(
                              Icons.view_in_ar,
                              size: 40,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 8),
                            Text(
                              '3D Model Yükleniyor...',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              'Lütfen bekleyin',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),

          // Kontroller
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                children: [
                  const SizedBox(height: 4),
                  DropdownButtonFormField<String>(
                    initialValue: _seciliModel,
                    decoration: InputDecoration(
                      labelText: 'Pantolon Tipi',
                      prefixIcon: const Icon(Icons.checkroom, color: _anaRenk),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _anaRenk, width: 2),
                      ),
                    ),
                    items: _modelTipleri
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: _modelDegistir,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: renkler.contains(_seciliRenk)
                        ? _seciliRenk
                        : renkler.first,
                    decoration: InputDecoration(
                      labelText: 'Renk',
                      prefixIcon: const Icon(Icons.palette, color: _anaRenk),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _anaRenk, width: 2),
                      ),
                    ),
                    items: renkler
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _seciliRenk = v);
                    },
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Fiyat',
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                          Text(
                            '₺${_getFiyat().toStringAsFixed(2)}',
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
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
