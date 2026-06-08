class UrunModel {
  final String id;
  final String ad;
  final String renk;
  final String model;
  final double fiyat;
  final String resimYolu;
  int adet;

  UrunModel({
    required this.id,
    required this.ad,
    required this.renk,
    required this.model,
    required this.fiyat,
    required this.resimYolu,
    this.adet = 1,
  });

  String get tamAd => '$ad - $renk';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ad': ad,
      'renk': renk,
      'model': model,
      'fiyat': fiyat,
      'resimYolu': resimYolu,
      'adet': adet,
    };
  }
}

// Sepeti global olarak yönetmek için basit singleton
class Sepet {
  static final Sepet _instance = Sepet._internal();
  factory Sepet() => _instance;
  Sepet._internal();

  final List<UrunModel> urunler = [];

  void ekle(UrunModel urun) {
    final mevcutIndex = urunler.indexWhere(
      (u) => u.ad == urun.ad && u.renk == urun.renk,
    );
    if (mevcutIndex != -1) {
      urunler[mevcutIndex].adet++;
    } else {
      urunler.add(urun);
    }
  }

  void cikar(UrunModel urun) {
    urunler.remove(urun);
  }

  double get toplamFiyat {
    return urunler.fold(0, (toplam, u) => toplam + (u.fiyat * u.adet));
  }

  int get toplamAdet {
    return urunler.fold(0, (toplam, u) => toplam + u.adet);
  }

  void temizle() {
    urunler.clear();
  }
}
