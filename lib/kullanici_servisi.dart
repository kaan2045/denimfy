// Firebase YOK — kullanıcı bilgileri bellekte tutulur (basit local auth)

class KullaniciServisi {
  static final KullaniciServisi _instance = KullaniciServisi._internal();
  factory KullaniciServisi() => _instance;
  KullaniciServisi._internal();

  // Kayıtlı kullanıcılar: email -> {sifre, ad}
  final Map<String, Map<String, String>> _kullanicilar = {};

  // Aktif giriş yapmış kullanıcı
  String? _aktifEmail;
  String? _aktifAd;

  String? get aktifEmail => _aktifEmail;
  String? get aktifAd => _aktifAd;
  bool get girisYapildi => _aktifEmail != null;

  /// Kayıt ol — başarılıysa null, hata varsa hata mesajı döner
  String? kayitOl(String ad, String email, String sifre) {
    final emailTemiz = email.trim().toLowerCase();
    if (_kullanicilar.containsKey(emailTemiz)) {
      return 'Bu e-posta zaten kayıtlı.';
    }
    _kullanicilar[emailTemiz] = {'sifre': sifre, 'ad': ad.trim()};
    _aktifEmail = emailTemiz;
    _aktifAd = ad.trim();
    return null; // başarı
  }

  /// Giriş yap — başarılıysa null, hata varsa hata mesajı döner
  String? girisYap(String email, String sifre) {
    final emailTemiz = email.trim().toLowerCase();
    final kullanici = _kullanicilar[emailTemiz];
    if (kullanici == null) {
      return 'Bu e-posta ile kayıtlı kullanıcı bulunamadı.';
    }
    if (kullanici['sifre'] != sifre) {
      return 'Hatalı şifre girdiniz.';
    }
    _aktifEmail = emailTemiz;
    _aktifAd = kullanici['ad'];
    return null; // başarı
  }

  void cikisYap() {
    _aktifEmail = null;
    _aktifAd = null;
  }
}
