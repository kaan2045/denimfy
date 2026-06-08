import 'package:flutter/material.dart';
import 'urun_model.dart';

class SepetimSayfasi extends StatefulWidget {
  const SepetimSayfasi({super.key});

  @override
  State<SepetimSayfasi> createState() => _SepetimSayfasiState();
}

class _SepetimSayfasiState extends State<SepetimSayfasi> {
  static const Color _anaRenk = Color(0xFF041A3B);
  final Sepet _sepet = Sepet();

  void _urunCikar(UrunModel urun) {
    setState(() => _sepet.cikar(urun));
  }

  void _adetArtir(UrunModel urun) {
    setState(() => urun.adet++);
  }

  void _adetAzalt(UrunModel urun) {
    if (urun.adet > 1) {
      setState(() => urun.adet--);
    } else {
      _urunCikar(urun);
    }
  }

  void _siparisVer() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Column(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 60),
            SizedBox(height: 8),
            Text(
              'Siparişiniz Alındı!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF041A3B),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Text(
          'Toplam ₺${_sepet.toplamFiyat.toStringAsFixed(2)} tutarındaki siparişiniz başarıyla alındı.\n\nEn kısa sürede hazırlanacaktır.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.grey),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            onPressed: () {
              setState(() => _sepet.temizle());
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _anaRenk,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
            ),
            child: const Text('Tamam', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: _anaRenk,
        title: Text(
          'SEPETİM (${_sepet.toplamAdet})',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (_sepet.urunler.isNotEmpty)
            TextButton(
              onPressed: () {
                setState(() => _sepet.temizle());
              },
              child: const Text('Temizle', style: TextStyle(color: Colors.red)),
            ),
        ],
      ),
      body: _sepet.urunler.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 90,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Sepetiniz Boş',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Koleksiyondan ürün ekleyerek başlayın',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _anaRenk,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 14,
                      ),
                    ),
                    child: const Text(
                      'Alışverişe Devam Et',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _sepet.urunler.length,
                    itemBuilder: (context, index) {
                      final urun = _sepet.urunler[index];
                      return _SepetKarti(
                        urun: urun,
                        onArtir: () => _adetArtir(urun),
                        onAzalt: () => _adetAzalt(urun),
                        onSil: () => _urunCikar(urun),
                      );
                    },
                  ),
                ),

                // Sipariş Özeti
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 15,
                        offset: const Offset(0, -4),
                      ),
                    ],
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Ara Toplam',
                            style: TextStyle(color: Colors.grey),
                          ),
                          Text('₺${_sepet.toplamFiyat.toStringAsFixed(2)}'),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Kargo', style: TextStyle(color: Colors.grey)),
                          Text(
                            'Ücretsiz',
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Toplam',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF041A3B),
                            ),
                          ),
                          Text(
                            '₺${_sepet.toplamFiyat.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF041A3B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton.icon(
                          onPressed: _siparisVer,
                          icon: const Icon(Icons.payment, color: Colors.white),
                          label: const Text(
                            'SİPARİŞ VER',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _anaRenk,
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

class _SepetKarti extends StatelessWidget {
  final UrunModel urun;
  final VoidCallback onArtir;
  final VoidCallback onAzalt;
  final VoidCallback onSil;

  const _SepetKarti({
    required this.urun,
    required this.onArtir,
    required this.onAzalt,
    required this.onSil,
  });

  static const Color _anaRenk = Color(0xFF041A3B);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Ürün ikonu
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F2F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.checkroom, size: 36, color: _anaRenk),
          ),
          const SizedBox(width: 14),

          // Ürün bilgisi
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  urun.ad,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: _anaRenk,
                  ),
                ),
                Text(
                  urun.renk,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '₺${(urun.fiyat * urun.adet).toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: _anaRenk,
                      ),
                    ),
                    // Adet kontrol
                    Row(
                      children: [
                        GestureDetector(
                          onTap: onAzalt,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.remove,
                              size: 16,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            '${urun.adet}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: onArtir,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: _anaRenk,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.add,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          
          IconButton(
            onPressed: onSil,
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            tooltip: 'Ürünü Kaldır',
          ),
        ],
      ),
    );
  }
}
