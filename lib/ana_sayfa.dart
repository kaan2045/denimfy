import 'package:flutter/material.dart';
import 'pantolon_tasarim_ekrani.dart';
import 'pantolon_atolye_ekrani.dart';
import 'ust_giyim_ekrani.dart';
import 'sepetim_sayfasi.dart';
import 'urun_model.dart';
import 'kullanici_servisi.dart';
import 'giris_ekrani.dart';

class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  static const Color _anaRenk = Color(0xFF041A3B);
  int _secilenIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        child: KeyedSubtree(
          key: ValueKey(_secilenIndex),
          child: [
            const _AnaSayfaIci(),
            const PantolonTasarimEkrani(),
            const UstGiyimEkrani(),
            const PantolonAtolyeEkrani(),
            const SepetimSayfasi(),
          ][_secilenIndex],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _secilenIndex,
        onDestinationSelected: (i) => setState(() => _secilenIndex = i),
        backgroundColor: Colors.white,
        elevation: 4,
        indicatorColor: _anaRenk.withValues(alpha: 0.12),
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: _anaRenk),
            label: 'Ana Sayfa',
          ),
          NavigationDestination(
            icon: Icon(Icons.view_in_ar_outlined),
            selectedIcon: Icon(Icons.view_in_ar, color: _anaRenk),
            label: 'Pantolon',
          ),
          NavigationDestination(
            icon: Icon(Icons.checkroom_outlined),
            selectedIcon: Icon(Icons.checkroom, color: _anaRenk),
            label: 'Üst Giyim',
          ),
          NavigationDestination(
            icon: Icon(Icons.brush_outlined),
            selectedIcon: Icon(Icons.brush, color: _anaRenk),
            label: 'Atölye',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_bag_outlined),
            selectedIcon: Icon(Icons.shopping_bag, color: _anaRenk),
            label: 'Sepet',
          ),
        ],
      ),
    );
  }
}

// ── Ana Sayfa İçeriği ─────────────────────────────────────────
class _AnaSayfaIci extends StatefulWidget {
  const _AnaSayfaIci();

  @override
  State<_AnaSayfaIci> createState() => _AnaSayfaIciState();
}

class _AnaSayfaIciState extends State<_AnaSayfaIci> {
  static const Color _anaRenk = Color(0xFF041A3B);

  static const List<Map<String, dynamic>> _pantolonlar = [
    {
      'ad': 'Kargo Pantolon',
      'renk': 'Kahverengi',
      'fiyat': 849.90,
      'model': 'Kargo Pantolon',
      'renkKodu': 'Kahverengi',
      'etiket': 'ÇOK SATAN',
    },

    {
      'ad': 'Skinny Jeans',
      'renk': 'Mavi',
      'fiyat': 599.90,
      'model': 'Skinny Jeans',
      'renkKodu': 'Mavi',
      'etiket': null,
    },
  ];

  static const List<Map<String, dynamic>> _ustGiyimler = [
    {
      'ad': 'Tişört',
      'renk': 'Beyaz',
      'fiyat': 449.90,
      'resim': 'assets/images/beyaztisort.jpg',
      'renkKodu': Color(0xFFE8E8E8),
    },
    {
      'ad': 'Tişört',
      'renk': 'Siyah',
      'fiyat': 449.90,
      'resim': 'assets/images/siyahtisort.jpg',
      'renkKodu': Color(0xFF1A1A1A),
    },
    {
      'ad': 'Sweatshirt',
      'renk': 'Lacivert',
      'fiyat': 699.90,
      'resim': 'assets/images/lacivertsweatshirt.jpg',
      'renkKodu': Color(0xFF041A3B),
    },
    {
      'ad': 'Kazak',
      'renk': 'Beyaz',
      'fiyat': 849.90,
      'resim': 'assets/images/beyazkazak.jpg',
      'renkKodu': Color(0xFFE8E8E8),
    },
  ];

  void _sepeteEkle(Map<String, dynamic> urun) {
    Sepet().ekle(
      UrunModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        ad: urun['ad'],
        renk: urun['renk'],
        model: urun['ad'],
        fiyat: urun['fiyat'],
        resimYolu: '',
      ),
    );
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${urun['ad']} sepete eklendi!'),
        backgroundColor: _anaRenk,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _girisYap() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const GirisEkrani()),
    ).then((_) => setState(() {}));
  }

  void _cikisYap() {
    KullaniciServisi().cikisYap();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final girisYapildi = KullaniciServisi().girisYapildi;
    final kullaniciAd = KullaniciServisi().aktifAd;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: _anaRenk,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Row(
          children: [
            Icon(Icons.checkroom, color: Colors.white, size: 24),
            SizedBox(width: 8),
            Text(
              'DENİMFY',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.shopping_bag_outlined,
                  color: Colors.white,
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SepetimSayfasi()),
                ).then((_) => setState(() {})),
              ),
              if (Sepet().toplamAdet > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: Colors.amber,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${Sepet().toplamAdet}',
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (!girisYapildi)
            TextButton.icon(
              onPressed: _girisYap,
              icon: const Icon(Icons.login, color: Colors.white, size: 18),
              label: const Text(
                'Giriş Yap',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            )
          else
            PopupMenuButton<String>(
              icon: CircleAvatar(
                radius: 16,
                backgroundColor: Colors.amber,
                child: Text(
                  (kullaniciAd ?? 'K')[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              onSelected: (v) {
                if (v == 'cikis') _cikisYap();
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  enabled: false,
                  child: Text(
                    kullaniciAd ?? '',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'cikis',
                  child: Row(
                    children: [
                      Icon(Icons.logout, color: Colors.red, size: 18),
                      SizedBox(width: 8),
                      Text('Çıkış Yap', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // ── Banner ──
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              decoration: const BoxDecoration(
                color: _anaRenk,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    girisYapildi
                        ? 'Merhaba, ${kullaniciAd?.split(' ').first} 👋'
                        : 'Hoş Geldiniz 👋',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Kendi tarzını yarat!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _BannerKart(
                          ikon: Icons.view_in_ar,
                          baslik: '3D Pantolon',
                          altBaslik: 'Modelini gör',
                          renk: Colors.amber,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PantolonTasarimEkrani(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _BannerKart(
                          ikon: Icons.checkroom,
                          baslik: 'Üst Giyim',
                          altBaslik: 'Tasarla & Yaz',
                          renk: Colors.deepOrange,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const UstGiyimEkrani(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _BannerKart(
                          ikon: Icons.brush,
                          baslik: 'Atölye',
                          altBaslik: 'Çizim yap',
                          renk: Colors.purple,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PantolonAtolyeEkrani(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ── Pantolon Koleksiyonu ──
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Icon(Icons.view_in_ar, color: _anaRenk, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Pantolon Koleksiyonu',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _anaRenk,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 10)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.72,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              delegate: SliverChildBuilderDelegate((ctx, i) {
                final u = _pantolonlar[i];
                return _UrunKarti(
                  ad: u['ad'],
                  renk: u['renk'],
                  fiyat: u['fiyat'],
                  etiket: u['etiket'],
                  ikonRenk: u['renkKodu'] == 'Siyah'
                      ? Colors.black87
                      : u['renkKodu'] == 'Mavi'
                      ? Colors.indigo
                      : const Color(0xFF8B4513),
                  onSepeteEkle: () => _sepeteEkle(u),
                  on3dGor: () => Navigator.push(
                    ctx,
                    MaterialPageRoute(
                      builder: (_) => PantolonTasarimEkrani(
                        baslangicModel: u['model'],
                        baslangicRenk: u['renkKodu'],
                      ),
                    ),
                  ),
                );
              }, childCount: _pantolonlar.length),
            ),
          ),

          // ── Üst Giyim Koleksiyonu ──
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Icon(Icons.checkroom, color: _anaRenk, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Üst Giyim Koleksiyonu',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _anaRenk,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 10)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.72,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              delegate: SliverChildBuilderDelegate((ctx, i) {
                final u = _ustGiyimler[i];
                return _UrunKarti(
                  ad: u['ad'],
                  renk: u['renk'],
                  fiyat: u['fiyat'],
                  etiket: null,
                  ikonRenk: u['renkKodu'],
                  resimYolu: u['resim'],
                  onSepeteEkle: () => _sepeteEkle(u),
                  on3dGor: () => Navigator.push(
                    ctx,
                    MaterialPageRoute(builder: (_) => const UstGiyimEkrani()),
                  ),
                  ust: true,
                );
              }, childCount: _ustGiyimler.length),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

// ── Banner Kart ───────────────────────────────────────────────
class _BannerKart extends StatelessWidget {
  final IconData ikon;
  final String baslik, altBaslik;
  final Color renk;
  final VoidCallback onTap;

  const _BannerKart({
    required this.ikon,
    required this.baslik,
    required this.altBaslik,
    required this.renk,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white24),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: renk,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(ikon, color: Colors.white, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              baslik,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              altBaslik,
              style: const TextStyle(color: Colors.white60, fontSize: 10),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Ürün Kartı ────────────────────────────────────────────────
class _UrunKarti extends StatelessWidget {
  final String ad, renk;
  final double fiyat;
  final String? etiket;
  final Color ikonRenk;
  final String? resimYolu;
  final VoidCallback onSepeteEkle, on3dGor;
  final bool ust;

  const _UrunKarti({
    required this.ad,
    required this.renk,
    required this.fiyat,
    required this.etiket,
    required this.ikonRenk,
    this.resimYolu,
    required this.onSepeteEkle,
    required this.on3dGor,
    this.ust = false,
  });

  static const Color _anaRenk = Color(0xFF041A3B);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                GestureDetector(
                  onTap: on3dGor,
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF0F2F5),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          ust ? Icons.dry_cleaning : Icons.checkroom,
                          size: 62,
                          color: ikonRenk,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              ust ? Icons.edit : Icons.view_in_ar,
                              size: 12,
                              color: Colors.grey.shade500,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              ust ? 'Tasarla' : '3D Görüntüle',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (etiket != null)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: etiket == 'YENİ' ? Colors.green : Colors.orange,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        etiket!,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ad,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: _anaRenk,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  renk,
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '₺${fiyat.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: _anaRenk,
                      ),
                    ),
                    GestureDetector(
                      onTap: onSepeteEkle,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: _anaRenk,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
