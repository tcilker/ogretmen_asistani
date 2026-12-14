import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const OgretmenAsistaniApp());
}

class OgretmenAsistaniApp extends StatefulWidget {
  const OgretmenAsistaniApp({super.key});

  @override
  State<OgretmenAsistaniApp> createState() => _OgretmenAsistaniAppState();
}

class _OgretmenAsistaniAppState extends State<OgretmenAsistaniApp> {
  bool _koyuTema = true;

  @override
  void initState() {
    super.initState();
    _temaYukle();
  }

  Future<void> _temaYukle() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _koyuTema = prefs.getBool('koyu_tema_v3') ?? true);
    }
  }

  Future<void> _temaDegistir(bool koyu) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('koyu_tema_v3', koyu);
    if (mounted) {
      setState(() => _koyuTema = koyu);
    }
  }

  @override
  Widget build(BuildContext context) {
    final darkTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0F172A),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFFEAB308),
        secondary: Color(0xFF38BDF8),
        surface: Color(0xFF1E293B),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0F172A),
        elevation: 0,
      ),
    );

    final lightTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF1E3A8A),
        secondary: Color(0xFFD97706),
        surface: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0F172A),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
    );

    return MaterialApp(
      title: 'Öğretmen Asistanı',
      debugShowCheckedModeBanner: false,
      theme: _koyuTema ? darkTheme : lightTheme,
      home: AnaKontrolPaneli(
        koyuTema: _koyuTema,
        onTemaDegistir: _temaDegistir,
      ),
    );
  }
}

// ============================================================================
// VERİ MODELLERİ
// ============================================================================

class SaatDilimi {
  final int dersNo;
  String baslangic;
  String bitis;

  SaatDilimi({
    required this.dersNo,
    required this.baslangic,
    required this.bitis,
  });

  String get etiket => '$baslangic - $bitis';

  Map<String, dynamic> toJson() => {
        'dersNo': dersNo,
        'baslangic': baslangic,
        'bitis': bitis,
      };

  factory SaatDilimi.fromJson(Map<String, dynamic> json) => SaatDilimi(
        dersNo: json['dersNo'] as int,
        baslangic: json['baslangic'] as String,
        bitis: json['bitis'] as String,
      );
}

class DersHucre {
  final String gun;
  final int dersNo;
  String dersAdi;
  String sinif;
  String derslik;

  DersHucre({
    required this.gun,
    required this.dersNo,
    this.dersAdi = '',
    this.sinif = '',
    this.derslik = '',
  });

  Map<String, dynamic> toJson() => {
        'gun': gun,
        'dersNo': dersNo,
        'dersAdi': dersAdi,
        'sinif': sinif,
        'derslik': derslik,
      };

  factory DersHucre.fromJson(Map<String, dynamic> json) => DersHucre(
        gun: json['gun'] as String,
        dersNo: json['dersNo'] as int,
        dersAdi: (json['dersAdi'] as String?) ?? '',
        sinif: (json['sinif'] as String?) ?? '',
        derslik: (json['derslik'] as String?) ?? '',
      );
}

class YillikPlanKaydi {
  final String id;
  final int haftaNo;
  final String tarihAraligi;
  final String sinifSeviyesi;
  final String dersAdi;
  final String unite;
  final String kazanim;
  String durum;

  YillikPlanKaydi({
    required this.id,
    required this.haftaNo,
    required this.tarihAraligi,
    required this.sinifSeviyesi,
    required this.dersAdi,
    required this.unite,
    required this.kazanim,
    this.durum = 'İşleniyor',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'haftaNo': haftaNo,
        'tarihAraligi': tarihAraligi,
        'sinifSeviyesi': sinifSeviyesi,
        'dersAdi': dersAdi,
        'unite': unite,
        'kazanim': kazanim,
        'durum': durum,
      };

  factory YillikPlanKaydi.fromJson(Map<String, dynamic> json) => YillikPlanKaydi(
        id: (json['id'] as String?) ?? DateTime.now().microsecondsSinceEpoch.toString(),
        haftaNo: json['haftaNo'] as int,
        tarihAraligi: json['tarihAraligi'] as String,
        sinifSeviyesi: json['sinifSeviyesi'] as String,
        dersAdi: json['dersAdi'] as String,
        unite: json['unite'] as String,
        kazanim: json['kazanim'] as String,
        durum: (json['durum'] as String?) ?? 'İşleniyor',
      );
}

class GunlukDersNotu {
  final String id;
  final String tarih;
  final String sube;
  final String dersAdi;
  String kazanim;
  String etkinlik;
  String materyal;
  String kalinanYer;
  String verilenOdev;

  GunlukDersNotu({
    required this.id,
    required this.tarih,
    required this.sube,
    required this.dersAdi,
    required this.kazanim,
    this.etkinlik = '',
    this.materyal = '',
    this.kalinanYer = '',
    this.verilenOdev = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'tarih': tarih,
        'sube': sube,
        'dersAdi': dersAdi,
        'kazanim': kazanim,
        'etkinlik': etkinlik,
        'materyal': materyal,
        'kalinanYer': kalinanYer,
        'verilenOdev': verilenOdev,
      };

  factory GunlukDersNotu.fromJson(Map<String, dynamic> json) => GunlukDersNotu(
        id: json['id'] as String,
        tarih: json['tarih'] as String,
        sube: json['sube'] as String,
        dersAdi: json['dersAdi'] as String,
        kazanim: (json['kazanim'] as String?) ?? '',
        etkinlik: (json['etkinlik'] as String?) ?? '',
        materyal: (json['materyal'] as String?) ?? '',
        kalinanYer: (json['kalinanYer'] as String?) ?? '',
        verilenOdev: (json['verilenOdev'] as String?) ?? '',
      );
}

class SinifKaydi {
  final String subeAdi;
  final String derslik;
  final List<String> ogrenciler;

  SinifKaydi({
    required this.subeAdi,
    required this.derslik,
    required this.ogrenciler,
  });

  Map<String, dynamic> toJson() => {
        'subeAdi': subeAdi,
        'derslik': derslik,
        'ogrenciler': ogrenciler,
      };

  factory SinifKaydi.fromJson(Map<String, dynamic> json) => SinifKaydi(
        subeAdi: json['subeAdi'] as String,
        derslik: (json['derslik'] as String?) ?? '',
        ogrenciler: List<String>.from((json['ogrenciler'] as List?) ?? const []),
      );
}

class YoklamaKaydi {
  final String id;
  final String tarih;
  final String sube;
  final String dersSaat;
  final Map<String, String> durumlar;

  YoklamaKaydi({
    required this.id,
    required this.tarih,
    required this.sube,
    required this.dersSaat,
    required this.durumlar,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'tarih': tarih,
        'sube': sube,
        'dersSaat': dersSaat,
        'durumlar': durumlar,
      };

  factory YoklamaKaydi.fromJson(Map<String, dynamic> json) => YoklamaKaydi(
        id: json['id'] as String,
        tarih: json['tarih'] as String,
        sube: json['sube'] as String,
        dersSaat: json['dersSaat'] as String,
        durumlar: Map<String, String>.from((json['durumlar'] as Map?) ?? const {}),
      );
}

class NotKaydi {
  final String sube;
  final String ogrenci;
  double? yazili1;
  double? yazili2;
  double? performans;
  double? proje;

  NotKaydi({
    required this.sube,
    required this.ogrenci,
    this.yazili1,
    this.yazili2,
    this.performans,
    this.proje,
  });

  double get ortalama {
    double toplam = 0;
    double agirlik = 0;
    if (yazili1 != null) {
      toplam += yazili1! * 0.30;
      agirlik += 0.30;
    }
    if (yazili2 != null) {
      toplam += yazili2! * 0.30;
      agirlik += 0.30;
    }
    if (performans != null) {
      toplam += performans! * 0.20;
      agirlik += 0.20;
    }
    if (proje != null) {
      toplam += proje! * 0.20;
      agirlik += 0.20;
    }
    if (agirlik == 0) return 0;
    return toplam / agirlik;
  }

  Map<String, dynamic> toJson() => {
        'sube': sube,
        'ogrenci': ogrenci,
        'yazili1': yazili1,
        'yazili2': yazili2,
        'performans': performans,
        'proje': proje,
      };

  factory NotKaydi.fromJson(Map<String, dynamic> json) => NotKaydi(
        sube: json['sube'] as String,
        ogrenci: json['ogrenci'] as String,
        yazili1: (json['yazili1'] as num?)?.toDouble(),
        yazili2: (json['yazili2'] as num?)?.toDouble(),
        performans: (json['performans'] as num?)?.toDouble(),
        proje: (json['proje'] as num?)?.toDouble(),
      );
}

class OdevKaydi {
  final String id;
  final String sube;
  final String baslik;
  final String sonTarih;
  final List<String> teslimEdenler;

  OdevKaydi({
    required this.id,
    required this.sube,
    required this.baslik,
    required this.sonTarih,
    required this.teslimEdenler,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'sube': sube,
        'baslik': baslik,
        'sonTarih': sonTarih,
        'teslimEdenler': teslimEdenler,
      };

  factory OdevKaydi.fromJson(Map<String, dynamic> json) => OdevKaydi(
        id: json['id'] as String,
        sube: json['sube'] as String,
        baslik: json['baslik'] as String,
        sonTarih: json['sonTarih'] as String,
        teslimEdenler: List<String>.from((json['teslimEdenler'] as List?) ?? const []),
      );
}

class RehberlikNotu {
  final String id;
  final String tarih;
  final String sube;
  final String ogrenci;
  final String tur;
  final String icerik;

  RehberlikNotu({
    required this.id,
    required this.tarih,
    required this.sube,
    required this.ogrenci,
    required this.tur,
    required this.icerik,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'tarih': tarih,
        'sube': sube,
        'ogrenci': ogrenci,
        'tur': tur,
        'icerik': icerik,
      };

  factory RehberlikNotu.fromJson(Map<String, dynamic> json) => RehberlikNotu(
        id: json['id'] as String,
        tarih: json['tarih'] as String,
        sube: json['sube'] as String,
        ogrenci: json['ogrenci'] as String,
        tur: json['tur'] as String,
        icerik: json['icerik'] as String,
      );
}

class EtkinlikGorevi {
  final String id;
  final String kategori;
  final String baslik;
  final String sorumlu;
  bool tamamlandi;

  EtkinlikGorevi({
    required this.id,
    required this.kategori,
    required this.baslik,
    required this.sorumlu,
    this.tamamlandi = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'kategori': kategori,
        'baslik': baslik,
        'sorumlu': sorumlu,
        'tamamlandi': tamamlandi,
      };

  factory EtkinlikGorevi.fromJson(Map<String, dynamic> json) => EtkinlikGorevi(
        id: json['id'] as String,
        kategori: json['kategori'] as String,
        baslik: json['baslik'] as String,
        sorumlu: json['sorumlu'] as String,
        tamamlandi: (json['tamamlandi'] as bool?) ?? false,
      );
}

class ToplantiNotu {
  final String id;
  final String tarih;
  final String tur;
  final String gundem;
  final String kararlar;

  ToplantiNotu({
    required this.id,
    required this.tarih,
    required this.tur,
    required this.gundem,
    required this.kararlar,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'tarih': tarih,
        'tur': tur,
        'gundem': gundem,
        'kararlar': kararlar,
      };

  factory ToplantiNotu.fromJson(Map<String, dynamic> json) => ToplantiNotu(
        id: json['id'] as String,
        tarih: json['tarih'] as String,
        tur: json['tur'] as String,
        gundem: json['gundem'] as String,
        kararlar: json['kararlar'] as String,
      );
}

class MateryalKaydi {
  final String id;
  final String ders;
  final String unite;
  final String baslik;
  final String baglantiVeyaNot;

  MateryalKaydi({
    required this.id,
    required this.ders,
    required this.unite,
    required this.baslik,
    required this.baglantiVeyaNot,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'ders': ders,
        'unite': unite,
        'baslik': baslik,
        'baglantiVeyaNot': baglantiVeyaNot,
      };

  factory MateryalKaydi.fromJson(Map<String, dynamic> json) => MateryalKaydi(
        id: json['id'] as String,
        ders: json['ders'] as String,
        unite: json['unite'] as String,
        baslik: json['baslik'] as String,
        baglantiVeyaNot: json['baglantiVeyaNot'] as String,
      );
}

class AjandaGorevi {
  final String id;
  final String baslik;
  final String sonTarih;
  final String oncelik;
  bool tamamlandi;

  AjandaGorevi({
    required this.id,
    required this.baslik,
    required this.sonTarih,
    required this.oncelik,
    this.tamamlandi = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'baslik': baslik,
        'sonTarih': sonTarih,
        'oncelik': oncelik,
        'tamamlandi': tamamlandi,
      };

  factory AjandaGorevi.fromJson(Map<String, dynamic> json) => AjandaGorevi(
        id: json['id'] as String,
        baslik: json['baslik'] as String,
        sonTarih: json['sonTarih'] as String,
        oncelik: json['oncelik'] as String,
        tamamlandi: (json['tamamlandi'] as bool?) ?? false,
      );
}

// ============================================================================
// ANA KONTROL PANELİ (HOME HUB)
// ============================================================================

class AnaKontrolPaneli extends StatefulWidget {
  final bool koyuTema;
  final Future<void> Function(bool) onTemaDegistir;

  const AnaKontrolPaneli({
    super.key,
    required this.koyuTema,
    required this.onTemaDegistir,
  });

  @override
  State<AnaKontrolPaneli> createState() => _AnaKontrolPaneliState();
}

class _AnaKontrolPaneliState extends State<AnaKontrolPaneli> {
  static const String _storageKey = 'ogretmen_asistani_full_state_v3';

  bool _yukleniyor = true;
  String _ogretmenAdi = 'Öğretmen Profili';
  String _okulAdi = 'Ortaöğretim Kurumu';
  String _nobetGunu = 'Cuma';
  String _nobetYeri = '1. Kat Koridor';
  bool _cumartesiAktif = false;
  String _aktifGun = 'Pazartesi';
  String _sonSenkron = 'Yerel Hafıza (Çevrimdışı Hazır)';

  final List<String> _ortaogretimDersleri = [
    'Felsefe',
    'Seçmeli Düşünme Eğitimi',
    'Türk Dili ve Edebiyatı',
    'Matematik',
    'Tarih',
    'Coğrafya',
    'Fizik',
    'Kimya',
    'Biyoloji',
    'İngilizce',
    'Almanca',
    'Din Kültürü ve Ahlak Bilgisi',
    'Beden Eğitimi ve Spor',
    'Görsel Sanatlar',
    'Müzik',
    'Sağlık Bilgisi ve Trafik Kültürü',
    'Bilgi ve İletişim Teknolojisi',
    'Rehberlik ve Yönlendirme',
  ];

  late List<SaatDilimi> _saatDilimleri;
  late List<DersHucre> _programHucreleri;
  late List<YillikPlanKaydi> _yillikPlanlar;
  late List<GunlukDersNotu> _gunlukNotlar;
  late List<SinifKaydi> _sinifListeleri;
  late List<YoklamaKaydi> _yoklamalar;
  late List<NotKaydi> _notlar;
  late List<OdevKaydi> _odevler;
  late List<RehberlikNotu> _rehberlikNotlari;
  late List<EtkinlikGorevi> _etkinlikler;
  late List<ToplantiNotu> _toplantilar;
  late List<MateryalKaydi> _materyaller;
  late List<AjandaGorevi> _ajanda;

  List<String> get _gunler => _cumartesiAktif
      ? ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi']
      : ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma'];

  @override
  void initState() {
    super.initState();
    _varsayilanlariHazirla();
    _verileriYukle();
  }

  void _varsayilanlariHazirla() {
    _saatDilimleri = [
      SaatDilimi(dersNo: 1, baslangic: '08:30', bitis: '09:10'),
      SaatDilimi(dersNo: 2, baslangic: '09:20', bitis: '10:00'),
      SaatDilimi(dersNo: 3, baslangic: '10:10', bitis: '10:50'),
      SaatDilimi(dersNo: 4, baslangic: '11:00', bitis: '11:40'),
      SaatDilimi(dersNo: 5, baslangic: '11:50', bitis: '12:30'),
      SaatDilimi(dersNo: 6, baslangic: '13:15', bitis: '13:55'),
      SaatDilimi(dersNo: 7, baslangic: '14:05', bitis: '14:45'),
      SaatDilimi(dersNo: 8, baslangic: '14:55', bitis: '15:35'),
      SaatDilimi(dersNo: 9, baslangic: '15:45', bitis: '16:25'),
      SaatDilimi(dersNo: 10, baslangic: '16:35', bitis: '17:15'),
    ];

    _programHucreleri = [
      for (final gun in ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi'])
        for (int s = 1; s <= 10; s++) DersHucre(gun: gun, dersNo: s),
    ];

    _yillikPlanlar = [
      YillikPlanKaydi(
        id: 'yp1',
        haftaNo: 14,
        tarihAraligi: '14 - 18 Aralık',
        sinifSeviyesi: '10. Sınıf',
        dersAdi: 'Felsefe',
        unite: '3. Ünite: Felsefenin Temel Konuları ve Problemleri',
        kazanim: 'Din felsefesinin temel kavramlarını ve akıl-inanç ilişkisini sorgular.',
        durum: 'Tamamlandı',
      ),
      YillikPlanKaydi(
        id: 'yp2',
        haftaNo: 15,
        tarihAraligi: '21 - 25 Aralık',
        sinifSeviyesi: '10. Sınıf',
        dersAdi: 'Felsefe',
        unite: '3. Ünite: Felsefenin Temel Konuları ve Problemleri',
        kazanim: 'Tanrının varlığına ilişkin felsefi yaklaşımları karşılaştırır.',
        durum: 'İşleniyor',
      ),
      YillikPlanKaydi(
        id: 'yp3',
        haftaNo: 14,
        tarihAraligi: '14 - 18 Aralık',
        sinifSeviyesi: '9. Sınıf',
        dersAdi: 'Seçmeli Düşünme Eğitimi',
        unite: '2. Ünite: Akıl Yürütme ve Argümantasyon',
        kazanim: 'Tümdengelim, tümevarım ve analoji yöntemlerini ayırt eder.',
        durum: 'İşleniyor',
      ),
    ];

    _gunlukNotlar = [
      GunlukDersNotu(
        id: 'gn1',
        tarih: '14.12.2026',
        sube: '10/G',
        dersAdi: 'Felsefe',
        kazanim: 'Akıl-inanç ilişkisi sorgulaması',
        etkinlik: 'Sokratik tartışma ve kavram haritası',
        materyal: 'MEB Ders Kitabı s. 94-98',
        kalinanYer: 'Sayfa 98 - Teizm ve Deizm karşılaştırmasına geçilecek.',
        verilenOdev: 'Akıl-inanç üzerine 1 paragraflık özgün değerlendirme yazısı.',
      ),
    ];

    _sinifListeleri = [
      SinifKaydi(
        subeAdi: '10/G',
        derslik: 'Z-04',
        ogrenciler: [
          '101 - Arda Kaya',
          '104 - Zeynep Demir',
          '108 - Mert Yılmaz',
          '112 - İrem Aydın',
          '119 - Furkan Çelik',
          '124 - Ece Şahin',
        ],
      ),
      SinifKaydi(
        subeAdi: '11/B',
        derslik: '205',
        ogrenciler: [
          '202 - Elif Şahin',
          '209 - Emirhan Çelik',
          '215 - Selin Aydın',
          '221 - Kerem Arslan',
        ],
      ),
      SinifKaydi(
        subeAdi: '9/A',
        derslik: '102',
        ogrenciler: [
          '301 - Defne Koç',
          '306 - Yiğit Özdemir',
          '311 - Nazlı Korkmaz',
        ],
      ),
    ];

    _yoklamalar = [];
    _notlar = [];
    _odevler = [];
    _rehberlikNotlari = [];

    _etkinlikler = [
      EtkinlikGorevi(
        id: 'et1',
        kategori: 'Tiyatro/Sahne',
        baslik: 'Okul tiyatro kulübü 1. perde okuma provası',
        sorumlu: '10/G Tiyatro Ekibi',
      ),
    ];

    _toplantilar = [
      ToplantiNotu(
        id: 'tp1',
        tarih: '10.12.2026',
        tur: 'Zümre',
        gundem: '1. Dönem ortak yazılı kazanım dağılımı',
        kararlar: 'Soruların %60 yorum ve kavrama, %40 bilgi düzeyinde hazırlanmasına karar verildi.',
      ),
    ];

    _materyaller = [
      MateryalKaydi(
        id: 'mt1',
        ders: 'Felsefe',
        unite: 'Din Felsefesi',
        baslik: 'Kavram Kartları ve Özet Sunum',
        baglantiVeyaNot: 'Teizm, Deizm, Panteizm, Agnostisizm karşılaştırma tablosu',
      ),
    ];

    _ajanda = [
      AjandaGorevi(
        id: 'aj1',
        baslik: 'E-Okul 1. Dönem 1. Yazılı not giriş kontrolü',
        sonTarih: '18.12.2026',
        oncelik: 'Yüksek',
      ),
      AjandaGorevi(
        id: 'aj2',
        baslik: 'Nöbet defteri imza ve kat kontrolü',
        sonTarih: 'Cuma 08:15',
        oncelik: 'Normal',
      ),
    ];
  }

  Future<void> _verileriYukle() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) {
      await _verileriKaydet();
    } else {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        _ogretmenAdi = (map['ogretmenAdi'] as String?) ?? 'Öğretmen Profili';
        _okulAdi = (map['okulAdi'] as String?) ?? 'Ortaöğretim Kurumu';
        _nobetGunu = (map['nobetGunu'] as String?) ?? 'Cuma';
        _nobetYeri = (map['nobetYeri'] as String?) ?? '1. Kat Koridor';
        _cumartesiAktif = (map['cumartesiAktif'] as bool?) ?? false;
        _aktifGun = (map['aktifGun'] as String?) ?? 'Pazartesi';
        _sonSenkron = (map['sonSenkron'] as String?) ?? 'Yerel Hafıza Güncel';

        final saatList = (map['saatDilimleri'] as List?) ?? [];
        if (saatList.length == 10) {
          _saatDilimleri = saatList
              .map((e) => SaatDilimi.fromJson(e as Map<String, dynamic>))
              .toList();
        }

        final hucreList = (map['programHucreleri'] as List?) ?? [];
        if (hucreList.isNotEmpty) {
          _programHucreleri = hucreList
              .map((e) => DersHucre.fromJson(e as Map<String, dynamic>))
              .toList();
        }

        _yillikPlanlar = ((map['yillikPlanlar'] as List?) ?? [])
            .map((e) => YillikPlanKaydi.fromJson(e as Map<String, dynamic>))
            .toList();
        _gunlukNotlar = ((map['gunlukNotlar'] as List?) ?? [])
            .map((e) => GunlukDersNotu.fromJson(e as Map<String, dynamic>))
            .toList();
        _sinifListeleri = ((map['sinifListeleri'] as List?) ?? [])
            .map((e) => SinifKaydi.fromJson(e as Map<String, dynamic>))
            .toList();
        _yoklamalar = ((map['yoklamalar'] as List?) ?? [])
            .map((e) => YoklamaKaydi.fromJson(e as Map<String, dynamic>))
            .toList();
        _notlar = ((map['notlar'] as List?) ?? [])
            .map((e) => NotKaydi.fromJson(e as Map<String, dynamic>))
            .toList();
        _odevler = ((map['odevler'] as List?) ?? [])
            .map((e) => OdevKaydi.fromJson(e as Map<String, dynamic>))
            .toList();
        _rehberlikNotlari = ((map['rehberlikNotlari'] as List?) ?? [])
            .map((e) => RehberlikNotu.fromJson(e as Map<String, dynamic>))
            .toList();
        _etkinlikler = ((map['etkinlikler'] as List?) ?? [])
            .map((e) => EtkinlikGorevi.fromJson(e as Map<String, dynamic>))
            .toList();
        _toplantilar = ((map['toplantilar'] as List?) ?? [])
            .map((e) => ToplantiNotu.fromJson(e as Map<String, dynamic>))
            .toList();
        _materyaller = ((map['materyaller'] as List?) ?? [])
            .map((e) => MateryalKaydi.fromJson(e as Map<String, dynamic>))
            .toList();
        _ajanda = ((map['ajanda'] as List?) ?? [])
            .map((e) => AjandaGorevi.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _varsayilanlariHazirla();
      }
    }

    if (mounted) {
      setState(() => _yukleniyor = false);
    }
  }

  Map<String, dynamic> _tumVeriHaritasi() => {
        'ogretmenAdi': _ogretmenAdi,
        'okulAdi': _okulAdi,
        'nobetGunu': _nobetGunu,
        'nobetYeri': _nobetYeri,
        'cumartesiAktif': _cumartesiAktif,
        'aktifGun': _aktifGun,
        'sonSenkron': _sonSenkron,
        'saatDilimleri': _saatDilimleri.map((e) => e.toJson()).toList(),
        'programHucreleri': _programHucreleri.map((e) => e.toJson()).toList(),
        'yillikPlanlar': _yillikPlanlar.map((e) => e.toJson()).toList(),
        'gunlukNotlar': _gunlukNotlar.map((e) => e.toJson()).toList(),
        'sinifListeleri': _sinifListeleri.map((e) => e.toJson()).toList(),
        'yoklamalar': _yoklamalar.map((e) => e.toJson()).toList(),
        'notlar': _notlar.map((e) => e.toJson()).toList(),
        'odevler': _odevler.map((e) => e.toJson()).toList(),
        'rehberlikNotlari': _rehberlikNotlari.map((e) => e.toJson()).toList(),
        'etkinlikler': _etkinlikler.map((e) => e.toJson()).toList(),
        'toplantilar': _toplantilar.map((e) => e.toJson()).toList(),
        'materyaller': _materyaller.map((e) => e.toJson()).toList(),
        'ajanda': _ajanda.map((e) => e.toJson()).toList(),
      };

  Future<void> _verileriKaydet() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    _sonSenkron =
        'Kaydedildi: ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    await prefs.setString(_storageKey, jsonEncode(_tumVeriHaritasi()));
    if (mounted) setState(() {});
  }

  String _bugunGunAdi() {
    const isimler = [
      'Pazartesi',
      'Salı',
      'Çarşamba',
      'Perşembe',
      'Cuma',
      'Cumartesi',
      'Pazar',
    ];
    return isimler[DateTime.now().weekday - 1];
  }

  String _yarinGunAdi() {
    const isimler = [
      'Pazartesi',
      'Salı',
      'Çarşamba',
      'Perşembe',
      'Cuma',
      'Cumartesi',
      'Pazar',
    ];
    return isimler[DateTime.now().weekday % 7];
  }

  void _nobetSecModal() {
    final yerCtrl = TextEditingController(text: _nobetYeri);
    String geciciGun = _nobetGunu;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nöbet Günü ve Nöbet Yeri Ayarı',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFEAB308)),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: _gunler.map((g) {
                  final secili = g == geciciGun;
                  return ChoiceChip(
                    label: Text(g),
                    selected: secili,
                    selectedColor: const Color(0xFFEAB308),
                    labelStyle: TextStyle(
                      color: secili ? const Color(0xFF0F172A) : null,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) => setModalState(() => geciciGun = g),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: yerCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nöbet Katı / Bölgesi (Örn: 1. Kat Koridor, Bahçe)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEAB308),
                    foregroundColor: const Color(0xFF0F172A),
                  ),
                  onPressed: () async {
                    setState(() {
                      _nobetGunu = geciciGun;
                      _nobetYeri = yerCtrl.text.trim();
                    });
                    await _verileriKaydet();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Kaydet', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _tekTiklaCizelgeOzeti() {
    final buffer = StringBuffer('HAFTALIK DERS PROGRAMI (Nöbet: $_nobetGunu - $_nobetYeri)\n');
    for (final gun in _gunler) {
      final dolu = _programHucreleri.where((h) => h.gun == gun && h.dersAdi.isNotEmpty).toList();
      buffer.writeln('\n[$gun]');
      if (dolu.isEmpty) {
        buffer.writeln('- Boş');
      } else {
        for (final h in dolu) {
          final dilim = _saatDilimleri[h.dersNo - 1];
          buffer.writeln('${h.dersNo}. Saat (${dilim.etiket}): ${h.dersAdi} ${h.sinif} ${h.derslik}');
        }
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.82,
        minChildSize: 0.45,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Haftalık Çizelgem (1-10. Saat)',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFEAB308),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Rapor Olarak Kopyala',
                  icon: const Icon(Icons.copy_all, color: Color(0xFFEAB308)),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: buffer.toString()));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Ders programı raporu panoya kopyalandı.')),
                    );
                  },
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _dersProgramiAc();
                  },
                  child: const Text('Düzenle', style: TextStyle(color: Color(0xFFEAB308))),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ..._gunler.map((gun) {
              final dolu =
                  _programHucreleri.where((h) => h.gun == gun && h.dersAdi.isNotEmpty).toList();
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            gun == _nobetGunu ? '$gun • NÖBET GÜNÜ ($_nobetYeri)' : gun,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: gun == _nobetGunu ? const Color(0xFFEAB308) : null,
                            ),
                          ),
                          Text('${dolu.length} Saat', style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (dolu.isEmpty)
                        const Text('Ders tanımlanmadı.', style: TextStyle(color: Colors.grey))
                      else
                        ...dolu.map((h) {
                          final dilim = _saatDilimleri[h.dersNo - 1];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(
                              '${h.dersNo}. Ders (${dilim.etiket}) • ${h.dersAdi}'
                              '${h.sinif.isNotEmpty ? ' • ${h.sinif}' : ''}'
                              '${h.derslik.isNotEmpty ? ' (${h.derslik})' : ''}',
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _dersProgramiAc() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DersProgramiEkrani(
          gunler: _gunler,
          baslangicGunu: _aktifGun,
          saatDilimleri: _saatDilimleri,
          hucreler: _programHucreleri,
          ortaogretimDersleri: _ortaogretimDersleri,
          nobetGunu: _nobetGunu,
          nobetYeri: _nobetYeri,
          cumartesiAktif: _cumartesiAktif,
          onCumartesiDegisti: (val) async {
            setState(() => _cumartesiAktif = val);
            await _verileriKaydet();
          },
          onKaydet: (yeniGun) async {
            _aktifGun = yeniGun;
            await _verileriKaydet();
          },
        ),
      ),
    );
  }

  void _yillikPlanAc() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => YillikPlanEkrani(
          planlar: _yillikPlanlar,
          onKaydet: _verileriKaydet,
        ),
      ),
    );
  }

  void _sinifListeleriAc() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SinifListeleriEkrani(
          siniflar: _sinifListeleri,
          onKaydet: _verileriKaydet,
        ),
      ),
    );
  }

  void _gunlukPlanAc() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GunlukPlanEkrani(
          notlar: _gunlukNotlar,
          siniflar: _sinifListeleri,
          onKaydet: _verileriKaydet,
        ),
      ),
    );
  }

  void _yoklamaAc() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => YoklamaEkrani(
          siniflar: _sinifListeleri,
          yoklamalar: _yoklamalar,
          onKaydet: _verileriKaydet,
        ),
      ),
    );
  }

  void _notDefteriAc() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NotDefteriEkrani(
          siniflar: _sinifListeleri,
          notlar: _notlar,
          onKaydet: _verileriKaydet,
        ),
      ),
    );
  }

  void _kelebekAc() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => KelebekDuzeniEkrani(siniflar: _sinifListeleri),
      ),
    );
  }

  void _odevTakipAc() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OdevTakipEkrani(
          siniflar: _sinifListeleri,
          odevler: _odevler,
          onKaydet: _verileriKaydet,
        ),
      ),
    );
  }

  void _rehberlikAc() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RehberlikEkrani(
          siniflar: _sinifListeleri,
          notlar: _rehberlikNotlari,
          onKaydet: _verileriKaydet,
        ),
      ),
    );
  }

  void _etkinlikAc() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EtkinlikPanosuEkrani(
          etkinlikler: _etkinlikler,
          onKaydet: _verileriKaydet,
        ),
      ),
    );
  }

  void _toplantiAc() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ToplantiEkrani(
          toplantilar: _toplantilar,
          onKaydet: _verileriKaydet,
        ),
      ),
    );
  }

  void _materyalAc() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MateryalKasasiEkrani(
          materyaller: _materyaller,
          onKaydet: _verileriKaydet,
        ),
      ),
    );
  }

  void _zamanlayiciAc() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ZamanlayiciEkrani()),
    );
  }

  void _ajandaAc() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AjandaEkrani(
          ajanda: _ajanda,
          onKaydet: _verileriKaydet,
        ),
      ),
    );
  }

  void _yedeklemeVeAyarlarAc() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => YedeklemeAyarlarEkrani(
          koyuTema: widget.koyuTema,
          ogretmenAdi: _ogretmenAdi,
          okulAdi: _okulAdi,
          onProfilKaydet: (ad, okul) async {
            setState(() {
              _ogretmenAdi = ad;
              _okulAdi = okul;
            });
            await _verileriKaydet();
          },
          onTemaDegistir: widget.onTemaDegistir,
          jsonDisariAktar: () => const JsonEncoder.withIndent('  ').convert(_tumVeriHaritasi()),
          jsonIceriAktar: (jsonMetni) async {
            final prefs = await SharedPreferences.getInstance();
            final kontrol = jsonDecode(jsonMetni) as Map<String, dynamic>;
            if (!kontrol.containsKey('saatDilimleri')) {
              throw const FormatException('Geçersiz yedek dosyası');
            }
            await prefs.setString(_storageKey, jsonEncode(kontrol));
            await _verileriYukle();
          },
          verileriSifirla: () async {
            final prefs = await SharedPreferences.getInstance();
            await prefs.remove(_storageKey);
            _varsayilanlariHazirla();
            await _verileriKaydet();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_yukleniyor) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Color(0xFFEAB308))),
      );
    }

    final bugun = _bugunGunAdi();
    final yarin = _yarinGunAdi();
    final bugunDoluDersSayisi =
        _programHucreleri.where((h) => h.gun == bugun && h.dersAdi.isNotEmpty).length;
    final bekleyenGorevler = _ajanda.where((g) => !g.tamamlandi).toList();
    final bugunNobetMi = bugun == _nobetGunu;
    final yarinNobetMi = yarin == _nobetGunu;
    final isTablet = MediaQuery.of(context).size.width >= 700;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Öğretmen Asistanı',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18),
            ),
            Text(
              '$_ogretmenAdi • $_okulAdi',
              style: TextStyle(color: Colors.white.withOpacity(0.72), fontSize: 11),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: _nobetSecModal,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAB308).withOpacity(0.18),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFEAB308)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.shield_outlined, color: Color(0xFFEAB308), size: 15),
                    const SizedBox(width: 5),
                    Text(
                      'Nöbet: $_nobetGunu',
                      style: const TextStyle(
                        color: Color(0xFFEAB308),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Bugünün Özeti ve Nöbet Hatırlatması (Özellik 1 & 3)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E3A8A), Color(0xFF0F172A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFEAB308).withOpacity(0.45)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'BUGÜN: ${bugun.toUpperCase()}',
                        style: const TextStyle(
                          color: Color(0xFFEAB308),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        _sonSenkron,
                        style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Bugün $bugunDoluDersSayisi saat dersiniz tanımlı • ${bekleyenGorevler.length} aktif görev',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    bugunNobetMi
                        ? 'DİKKAT: Bugün nöbet gününüz! ($_nobetYeri)'
                        : yarinNobetMi
                            ? 'HATIRLATMA: Yarın nöbet gününüz ($_nobetYeri)'
                            : 'Nöbet Günü: $_nobetGunu ($_nobetYeri)',
                    style: TextStyle(
                      color: (bugunNobetMi || yarinNobetMi)
                          ? const Color(0xFFEAB308)
                          : Colors.white.withOpacity(0.82),
                      fontWeight: (bugunNobetMi || yarinNobetMi)
                          ? FontWeight.bold
                          : FontWeight.normal,
                      fontSize: 13,
                    ),
                  ),
                  if (_gunlukNotlar.isNotEmpty && _gunlukNotlar.first.kalinanYer.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Son Ders Notu (${_gunlukNotlar.first.sube}): ${_gunlukNotlar.first.kalinanYer}',
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3 Ana Buton (Özellik 1: Doğrudan ders tablosuna boğmadan net giriş)
            _anaButonKarti(
              baslik: 'Ders Programım',
              altBaslik: '1-10. ders saatleri, başlangıç-bitiş ve çizelge oluşturma',
              ikon: Icons.calendar_month,
              onTap: _dersProgramiAc,
            ),
            const SizedBox(height: 12),
            _anaButonKarti(
              baslik: 'Yıllık Plan',
              altBaslik: 'Ünite, kazanım, durum ve müfredat ilerleme yüzdesi',
              ikon: Icons.menu_book_outlined,
              onTap: _yillikPlanAc,
            ),
            const SizedBox(height: 12),
            _anaButonKarti(
              baslik: 'Sınıf Listeleri',
              altBaslik: 'Şubeler, toplu öğrenci ekleme ve dışa aktarma',
              ikon: Icons.groups_outlined,
              onTap: _sinifListeleriAc,
            ),
            const SizedBox(height: 14),

            // Tek Tıkla Ders Programı Çizelgesi Görünümü (Özellik 2)
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFEAB308),
                  side: const BorderSide(color: Color(0xFFEAB308)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _tekTiklaCizelgeOzeti,
                icon: const Icon(Icons.visibility_outlined),
                label: const Text(
                  'Tek Tıkla Ders Programı Çizelgesini Gör',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 22),

            const Text(
              'Sınıf, Planlama ve Yönetim Modülleri',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: isTablet ? 4 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: isTablet ? 1.4 : 1.55,
              children: [
                _miniModulKarti('Günlük Plan & Not', Icons.edit_note, _gunlukPlanAc),
                _miniModulKarti('Hızlı Yoklama', Icons.fact_check_outlined, _yoklamaAc),
                _miniModulKarti('Sınav & Not Defteri', Icons.grading, _notDefteriAc),
                _miniModulKarti('Kelebek Oturma', Icons.grid_view_rounded, _kelebekAc),
                _miniModulKarti('Ödev & Proje', Icons.assignment_turned_in_outlined, _odevTakipAc),
                _miniModulKarti('Rehberlik Notları', Icons.psychology_outlined, _rehberlikAc),
                _miniModulKarti('Kulüp & Tiyatro', Icons.theater_comedy_outlined, _etkinlikAc),
                _miniModulKarti('Zümre & Kurul', Icons.forum_outlined, _toplantiAc),
                _miniModulKarti('Materyal Kasası', Icons.folder_special_outlined, _materyalAc),
                _miniModulKarti('Zil & Etüt Sayacı', Icons.timer_outlined, _zamanlayiciAc),
                _miniModulKarti('İdari Ajanda', Icons.notifications_active_outlined, _ajandaAc),
                _miniModulKarti('Bulut Yedek & Ayar', Icons.cloud_sync_outlined, _yedeklemeVeAyarlarAc),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _anaButonKarti({
    required String baslik,
    required String altBaslik,
    required IconData ikon,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: const Color(0xFFEAB308).withOpacity(0.35)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAB308).withOpacity(0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(ikon, color: const Color(0xFFEAB308), size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(baslik, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 3),
                    Text(altBaslik, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Color(0xFFEAB308)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniModulKarti(String baslik, IconData ikon, VoidCallback onTap) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: const Color(0xFFEAB308).withOpacity(0.22)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(ikon, color: const Color(0xFFEAB308), size: 26),
              const SizedBox(height: 8),
              Text(
                baslik,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// MODÜL 2: DERS PROGRAMI (1-10 SAAT + CUMARTESİ + SADE GÖRÜNÜM)
// ============================================================================

class DersProgramiEkrani extends StatefulWidget {
  final List<String> gunler;
  final String baslangicGunu;
  final List<SaatDilimi> saatDilimleri;
  final List<DersHucre> hucreler;
  final List<String> ortaogretimDersleri;
  final String nobetGunu;
  final String nobetYeri;
  final bool cumartesiAktif;
  final Future<void> Function(bool) onCumartesiDegisti;
  final Future<void> Function(String) onKaydet;

  const DersProgramiEkrani({
    super.key,
    required this.gunler,
    required this.baslangicGunu,
    required this.saatDilimleri,
    required this.hucreler,
    required this.ortaogretimDersleri,
    required this.nobetGunu,
    required this.nobetYeri,
    required this.cumartesiAktif,
    required this.onCumartesiDegisti,
    required this.onKaydet,
  });

  @override
  State<DersProgramiEkrani> createState() => _DersProgramiEkraniState();
}

class _DersProgramiEkraniState extends State<DersProgramiEkrani> {
  late String _seciliGun;
  late bool _cumartesi;
  bool _sadeMod = false;

  @override
  void initState() {
    super.initState();
    _cumartesi = widget.cumartesiAktif;
    _seciliGun = widget.baslangicGunu;
  }

  List<String> get _aktifGunListesi => _cumartesi
      ? ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi']
      : ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma'];

  void _saatDuzenle(SaatDilimi dilim) {
    final basCtrl = TextEditingController(text: dilim.baslangic);
    final bitCtrl = TextEditingController(text: dilim.bitis);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${dilim.dersNo}. Ders Saat Aralığı'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: basCtrl,
              decoration: const InputDecoration(
                labelText: 'Başlangıç (Örn: 08:30)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: bitCtrl,
              decoration: const InputDecoration(
                labelText: 'Bitiş (Örn: 09:10)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEAB308),
              foregroundColor: const Color(0xFF0F172A),
            ),
            onPressed: () async {
              setState(() {
                if (basCtrl.text.trim().isNotEmpty) dilim.baslangic = basCtrl.text.trim();
                if (bitCtrl.text.trim().isNotEmpty) dilim.bitis = bitCtrl.text.trim();
              });
              await widget.onKaydet(_seciliGun);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  void _hucreDuzenle(DersHucre hucre, SaatDilimi dilim) {
    String seciliDers = widget.ortaogretimDersleri.contains(hucre.dersAdi)
        ? hucre.dersAdi
        : widget.ortaogretimDersleri.first;
    final manuelCtrl = TextEditingController(
      text: widget.ortaogretimDersleri.contains(hucre.dersAdi) ? '' : hucre.dersAdi,
    );
    final sinifCtrl = TextEditingController(text: hucre.sinif);
    final derslikCtrl = TextEditingController(text: hucre.derslik);
    bool manuelKullan =
        hucre.dersAdi.isNotEmpty && !widget.ortaogretimDersleri.contains(hucre.dersAdi);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${hucre.gun} • ${hucre.dersNo}. Ders (${dilim.etiket})',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFEAB308),
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: seciliDers,
                  decoration: const InputDecoration(
                    labelText: 'Ortaöğretim Dersleri',
                    border: OutlineInputBorder(),
                  ),
                  items: widget.ortaogretimDersleri
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setModalState(() {
                        seciliDers = val;
                        manuelKullan = false;
                      });
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: manuelCtrl,
                  onChanged: (v) => setModalState(() => manuelKullan = v.trim().isNotEmpty),
                  decoration: const InputDecoration(
                    labelText: 'Veya Özel Ders Adı Yazın',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: sinifCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Sınıf/Şube (10/G)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: derslikCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Derslik',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          setState(() {
                            hucre.dersAdi = '';
                            hucre.sinif = '';
                            hucre.derslik = '';
                          });
                          await widget.onKaydet(_seciliGun);
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        child: const Text('Boşalt'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEAB308),
                          foregroundColor: const Color(0xFF0F172A),
                        ),
                        onPressed: () async {
                          final ozel = manuelCtrl.text.trim();
                          setState(() {
                            hucre.dersAdi =
                                manuelKullan && ozel.isNotEmpty ? ozel : seciliDers;
                            hucre.sinif = sinifCtrl.text.trim();
                            hucre.derslik = derslikCtrl.text.trim();
                          });
                          await widget.onKaydet(_seciliGun);
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        child: const Text('Kaydet', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tumGunHucreleri = widget.hucreler.where((h) => h.gun == _seciliGun).toList();
    final gorunenHucreler = _sadeMod
        ? tumGunHucreleri.where((h) => h.dersAdi.isNotEmpty).toList()
        : tumGunHucreleri;

    return Scaffold(
      appBar: AppBar(
        title: Text(_sadeMod ? 'Sade Ders Görünümü' : 'Ders Programım (1-10)'),
        actions: [
          IconButton(
            tooltip: _sadeMod ? 'Tam Düzenleme Görünümü' : 'Sade Ders Görünümü',
            icon: Icon(
              _sadeMod ? Icons.fullscreen_exit : Icons.fullscreen,
              color: const Color(0xFFEAB308),
            ),
            onPressed: () => setState(() => _sadeMod = !_sadeMod),
          ),
          IconButton(
            tooltip: 'Cumartesi Ekle/Kaldır',
            icon: Icon(
              _cumartesi ? Icons.event_available : Icons.event_busy,
              color: const Color(0xFFEAB308),
            ),
            onPressed: () async {
              setState(() {
                _cumartesi = !_cumartesi;
                if (!_cumartesi && _seciliGun == 'Cumartesi') {
                  _seciliGun = 'Pazartesi';
                }
              });
              await widget.onCumartesiDegisti(_cumartesi);
            },
          ),
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFEAB308).withOpacity(0.18),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFEAB308)),
            ),
            child: Center(
              child: Text(
                'Nöbet: ${widget.nobetGunu}',
                style: const TextStyle(
                  color: Color(0xFFEAB308),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _aktifGunListesi.length,
              itemBuilder: (_, i) {
                final g = _aktifGunListesi[i];
                final secili = g == _seciliGun;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(g),
                    selected: secili,
                    selectedColor: const Color(0xFFEAB308),
                    labelStyle: TextStyle(
                      color: secili ? const Color(0xFF0F172A) : null,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) async {
                      setState(() => _seciliGun = g);
                      await widget.onKaydet(g);
                    },
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: gorunenHucreler.isEmpty
                ? const Center(
                    child: Text('Sade görünümde gösterilecek dolu ders bulunmuyor.'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: gorunenHucreler.length,
                    itemBuilder: (_, idx) {
                      final h = gorunenHucreler[idx];
                      final dilim = widget.saatDilimleri[h.dersNo - 1];
                      final dolu = h.dersAdi.isNotEmpty;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          onTap: () => _hucreDuzenle(h, dilim),
                          leading: CircleAvatar(
                            backgroundColor:
                                dolu ? const Color(0xFFEAB308) : const Color(0xFF0F172A),
                            foregroundColor:
                                dolu ? const Color(0xFF0F172A) : const Color(0xFFEAB308),
                            child: Text(
                              '${h.dersNo}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Text(
                            dolu ? h.dersAdi : 'Ders Eklemek İçin Dokunun',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: dolu ? null : Colors.grey,
                            ),
                          ),
                          subtitle: Text(
                            'Saat: ${dilim.etiket}'
                            '${h.sinif.isNotEmpty ? ' • Şube: ${h.sinif}' : ''}'
                            '${h.derslik.isNotEmpty ? ' • Derslik: ${h.derslik}' : ''}',
                          ),
                          trailing: IconButton(
                            tooltip: 'Başlangıç/Bitiş Saatini Ayarla',
                            icon: const Icon(Icons.schedule, color: Color(0xFFEAB308)),
                            onPressed: () => _saatDuzenle(dilim),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// MODÜL 4: YILLIK PLAN YÖNETİMİ
// ============================================================================

class YillikPlanEkrani extends StatefulWidget {
  final List<YillikPlanKaydi> planlar;
  final Future<void> Function() onKaydet;

  const YillikPlanEkrani({
    super.key,
    required this.planlar,
    required this.onKaydet,
  });

  @override
  State<YillikPlanEkrani> createState() => _YillikPlanEkraniState();
}

class _YillikPlanEkraniState extends State<YillikPlanEkrani> {
  String _filtre = 'Tümü';

  void _ekleModal() {
    final haftaCtrl = TextEditingController();
    final tarihCtrl = TextEditingController();
    final sinifCtrl = TextEditingController(text: '10. Sınıf');
    final dersCtrl = TextEditingController(text: 'Felsefe');
    final uniteCtrl = TextEditingController();
    final kazanimCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Yıllık Plan Kazanımı Ekle',
                style: TextStyle(color: Color(0xFFEAB308), fontWeight: FontWeight.bold, fontSize: 17),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: haftaCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Hafta', border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: tarihCtrl,
                      decoration: const InputDecoration(labelText: 'Tarih Aralığı', border: OutlineInputBorder()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: sinifCtrl,
                      decoration: const InputDecoration(labelText: 'Sınıf', border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: dersCtrl,
                      decoration: const InputDecoration(labelText: 'Ders', border: OutlineInputBorder()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: uniteCtrl,
                decoration: const InputDecoration(labelText: 'Ünite', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: kazanimCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Kazanım', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEAB308),
                    foregroundColor: const Color(0xFF0F172A),
                  ),
                  onPressed: () async {
                    if (kazanimCtrl.text.trim().isEmpty) return;
                    setState(() {
                      widget.planlar.add(
                        YillikPlanKaydi(
                          id: DateTime.now().microsecondsSinceEpoch.toString(),
                          haftaNo: int.tryParse(haftaCtrl.text.trim()) ?? 1,
                          tarihAraligi:
                              tarihCtrl.text.trim().isEmpty ? 'Belirtilmedi' : tarihCtrl.text.trim(),
                          sinifSeviyesi: sinifCtrl.text.trim(),
                          dersAdi: dersCtrl.text.trim(),
                          unite: uniteCtrl.text.trim().isEmpty ? 'Genel Ünite' : uniteCtrl.text.trim(),
                          kazanim: kazanimCtrl.text.trim(),
                        ),
                      );
                    });
                    await widget.onKaydet();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Kaydet', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final siniflar = ['Tümü', ...{for (final p in widget.planlar) p.sinifSeviyesi}];
    final liste = _filtre == 'Tümü'
        ? widget.planlar
        : widget.planlar.where((p) => p.sinifSeviyesi == _filtre).toList();
    final tamamlanan = liste.where((p) => p.durum == 'Tamamlandı').length;
    final yuzde = liste.isEmpty ? 0 : ((tamamlanan / liste.length) * 100).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Yıllık Plan')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFEAB308),
        foregroundColor: const Color(0xFF0F172A),
        onPressed: _ekleModal,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: siniflar.length,
              itemBuilder: (_, i) {
                final s = siniflar[i];
                final secili = s == _filtre;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(s),
                    selected: secili,
                    selectedColor: const Color(0xFFEAB308),
                    labelStyle: TextStyle(
                      color: secili ? const Color(0xFF0F172A) : null,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) => setState(() => _filtre = s),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Müfredat İlerlemesi: $tamamlanan / ${liste.length} (%$yuzde)',
                      style: const TextStyle(color: Color(0xFFEAB308), fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: liste.isEmpty ? 0 : tamamlanan / liste.length,
                      color: const Color(0xFFEAB308),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: liste.length,
              itemBuilder: (_, i) {
                final p = liste[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${p.sinifSeviyesi} ${p.dersAdi} • ${p.haftaNo}. Hafta',
                                style: const TextStyle(
                                  color: Color(0xFFEAB308),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            DropdownButton<String>(
                              value: p.durum,
                              underline: const SizedBox(),
                              items: ['Tamamlandı', 'İşleniyor', 'Ertelendi']
                                  .map((d) => DropdownMenuItem(
                                      value: d, child: Text(d, style: const TextStyle(fontSize: 12))))
                                  .toList(),
                              onChanged: (v) async {
                                if (v != null) {
                                  setState(() => p.durum = v);
                                  await widget.onKaydet();
                                }
                              },
                            ),
                          ],
                        ),
                        Text(p.tarihAraligi, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        const SizedBox(height: 6),
                        Text(p.unite, style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(p.kazanim),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// MODÜL 5: GÜNLÜK PLAN VE DERS İÇİ NOTLAR
// ============================================================================

class GunlukPlanEkrani extends StatefulWidget {
  final List<GunlukDersNotu> notlar;
  final List<SinifKaydi> siniflar;
  final Future<void> Function() onKaydet;

  const GunlukPlanEkrani({
    super.key,
    required this.notlar,
    required this.siniflar,
    required this.onKaydet,
  });

  @override
  State<GunlukPlanEkrani> createState() => _GunlukPlanEkraniState();
}

class _GunlukPlanEkraniState extends State<GunlukPlanEkrani> {
  void _yeniNotEkle() {
    final subeCtrl = TextEditingController(
      text: widget.siniflar.isNotEmpty ? widget.siniflar.first.subeAdi : '10/G',
    );
    final dersCtrl = TextEditingController(text: 'Felsefe');
    final kazanimCtrl = TextEditingController();
    final etkinlikCtrl = TextEditingController();
    final materyalCtrl = TextEditingController();
    final kalinanCtrl = TextEditingController();
    final odevCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Günlük Ders Planı & Ders Sonu Notu',
                style: TextStyle(color: Color(0xFFEAB308), fontWeight: FontWeight.bold, fontSize: 17),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: subeCtrl,
                      decoration: const InputDecoration(labelText: 'Şube', border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: dersCtrl,
                      decoration: const InputDecoration(labelText: 'Ders', border: OutlineInputBorder()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: kazanimCtrl,
                decoration: const InputDecoration(labelText: 'Kazanım / Konu', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: etkinlikCtrl,
                decoration: const InputDecoration(labelText: 'Etkinlik / Yöntem', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: materyalCtrl,
                decoration: const InputDecoration(labelText: 'Materyal', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: kalinanCtrl,
                decoration: const InputDecoration(
                  labelText: 'Kalınan Yer (Sonraki derse otomatik taşınır)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: odevCtrl,
                decoration: const InputDecoration(labelText: 'Verilen Ödev', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEAB308),
                    foregroundColor: const Color(0xFF0F172A),
                  ),
                  onPressed: () async {
                    final now = DateTime.now();
                    final tarih =
                        '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}';
                    setState(() {
                      widget.notlar.insert(
                        0,
                        GunlukDersNotu(
                          id: DateTime.now().microsecondsSinceEpoch.toString(),
                          tarih: tarih,
                          sube: subeCtrl.text.trim(),
                          dersAdi: dersCtrl.text.trim(),
                          kazanim: kazanimCtrl.text.trim(),
                          etkinlik: etkinlikCtrl.text.trim(),
                          materyal: materyalCtrl.text.trim(),
                          kalinanYer: kalinanCtrl.text.trim(),
                          verilenOdev: odevCtrl.text.trim(),
                        ),
                      );
                    });
                    await widget.onKaydet();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Kaydet', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Günlük Plan & Ders Notları')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFEAB308),
        foregroundColor: const Color(0xFF0F172A),
        onPressed: _yeniNotEkle,
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: widget.notlar.length,
        itemBuilder: (_, i) {
          final n = widget.notlar[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${n.sube} • ${n.dersAdi} (${n.tarih})',
                        style: const TextStyle(color: Color(0xFFEAB308), fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 18),
                        onPressed: () async {
                          setState(() => widget.notlar.remove(n));
                          await widget.onKaydet();
                        },
                      ),
                    ],
                  ),
                  if (n.kazanim.isNotEmpty) Text('Kazanım: ${n.kazanim}'),
                  if (n.etkinlik.isNotEmpty) Text('Etkinlik: ${n.etkinlik}'),
                  if (n.materyal.isNotEmpty) Text('Materyal: ${n.materyal}'),
                  if (n.kalinanYer.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'Sonraki Ders Hatırlatması: ${n.kalinanYer}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  if (n.verilenOdev.isNotEmpty) Text('Verilen Ödev: ${n.verilenOdev}'),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ============================================================================
// MODÜL 6: SINIF VE ŞUBE LİSTELERİ
// ============================================================================

class SinifListeleriEkrani extends StatefulWidget {
  final List<SinifKaydi> siniflar;
  final Future<void> Function() onKaydet;

  const SinifListeleriEkrani({
    super.key,
    required this.siniflar,
    required this.onKaydet,
  });

  @override
  State<SinifListeleriEkrani> createState() => _SinifListeleriEkraniState();
}

class _SinifListeleriEkraniState extends State<SinifListeleriEkrani> {
  void _sinifEkle() {
    final subeCtrl = TextEditingController();
    final derslikCtrl = TextEditingController();
    final ogrenciCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Yeni Şube Ekle / Toplu Öğrenci Yapıştır',
              style: TextStyle(color: Color(0xFFEAB308), fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: subeCtrl,
              decoration: const InputDecoration(labelText: 'Şube (Örn: 10/G)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: derslikCtrl,
              decoration: const InputDecoration(labelText: 'Derslik (Örn: Z-04)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: ogrenciCtrl,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Öğrenci Listesi (Excel/CSV/metin yapıştır - satır satır)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEAB308),
                  foregroundColor: const Color(0xFF0F172A),
                ),
                onPressed: () async {
                  if (subeCtrl.text.trim().isEmpty) return;
                  final liste = ogrenciCtrl.text
                      .split('\n')
                      .map((e) => e.trim())
                      .where((e) => e.isNotEmpty)
                      .toList();
                  setState(() {
                    widget.siniflar.add(
                      SinifKaydi(
                        subeAdi: subeCtrl.text.trim(),
                        derslik: derslikCtrl.text.trim(),
                        ogrenciler: liste,
                      ),
                    );
                  });
                  await widget.onKaydet();
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Kaydet', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _ogrenciEkle(SinifKaydi sinif) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${sinif.subeAdi} • Öğrenci Ekle'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'No - Ad Soyad', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEAB308),
              foregroundColor: const Color(0xFF0F172A),
            ),
            onPressed: () async {
              if (ctrl.text.trim().isNotEmpty) {
                setState(() => sinif.ogrenciler.add(ctrl.text.trim()));
                await widget.onKaydet();
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sınıf Listeleri')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFEAB308),
        foregroundColor: const Color(0xFF0F172A),
        onPressed: _sinifEkle,
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: widget.siniflar.length,
        itemBuilder: (_, i) {
          final s = widget.siniflar[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ExpansionTile(
              title: Text(
                '${s.subeAdi} (${s.ogrenciler.length} Öğrenci)',
                style: const TextStyle(color: Color(0xFFEAB308), fontWeight: FontWeight.bold),
              ),
              subtitle: Text('Derslik: ${s.derslik.isEmpty ? '-' : s.derslik}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Listeyi CSV/Metin Kopyala',
                    icon: const Icon(Icons.copy, size: 19),
                    onPressed: () {
                      final metin = '${s.subeAdi} Sınıf Listesi\n${s.ogrenciler.join('\n')}';
                      Clipboard.setData(ClipboardData(text: metin));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${s.subeAdi} listesi panoya kopyalandı.')),
                      );
                    },
                  ),
                  IconButton(
                    tooltip: 'Öğrenci Ekle',
                    icon: const Icon(Icons.person_add_alt_1, color: Color(0xFFEAB308)),
                    onPressed: () => _ogrenciEkle(s),
                  ),
                  IconButton(
                    tooltip: 'Sınıfı Sil',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      setState(() => widget.siniflar.remove(s));
                      await widget.onKaydet();
                    },
                  ),
                ],
              ),
              children: s.ogrenciler
                  .map(
                    (ogr) => ListTile(
                      dense: true,
                      leading: const Icon(Icons.person_outline, size: 18),
                      title: Text(ogr),
                      trailing: IconButton(
                        icon: const Icon(Icons.close, size: 16),
                        onPressed: () async {
                          setState(() => s.ogrenciler.remove(ogr));
                          await widget.onKaydet();
                        },
                      ),
                    ),
                  )
                  .toList(),
            ),
          );
        },
      ),
    );
  }
}

// ============================================================================
// MODÜL 7: HIZLI YOKLAMA VE DEVAMSIZLIK TAKİBİ
// ============================================================================

class YoklamaEkrani extends StatefulWidget {
  final List<SinifKaydi> siniflar;
  final List<YoklamaKaydi> yoklamalar;
  final Future<void> Function() onKaydet;

  const YoklamaEkrani({
    super.key,
    required this.siniflar,
    required this.yoklamalar,
    required this.onKaydet,
  });

  @override
  State<YoklamaEkrani> createState() => _YoklamaEkraniState();
}

class _YoklamaEkraniState extends State<YoklamaEkrani> {
  String _seciliSube = '';
  String _seciliSaat = '1. Ders';
  final Map<String, String> _anlikDurumlar = {};

  @override
  void initState() {
    super.initState();
    if (widget.siniflar.isNotEmpty) {
      _subeSec(widget.siniflar.first.subeAdi);
    }
  }

  void _subeSec(String sube) {
    _seciliSube = sube;
    _anlikDurumlar.clear();
    final sinif = widget.siniflar.firstWhere(
      (s) => s.subeAdi == sube,
      orElse: () => SinifKaydi(subeAdi: sube, derslik: '', ogrenciler: []),
    );
    for (final ogr in sinif.ogrenciler) {
      _anlikDurumlar[ogr] = 'Var';
    }
  }

  String _raporMetni() {
    final now = DateTime.now();
    final tarih =
        '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}';
    final yoklar = _anlikDurumlar.entries.where((e) => e.value == 'Yok').map((e) => e.key).toList();
    final gecler = _anlikDurumlar.entries.where((e) => e.value == 'Geç').map((e) => e.key).toList();
    final izinliler =
        _anlikDurumlar.entries.where((e) => e.value == 'İzinli').map((e) => e.key).toList();

    return 'YOKLAMA ÖZETİ ($tarih • $_seciliSube • $_seciliSaat)\n'
        'Yok (${yoklar.length}): ${yoklar.isEmpty ? 'Tam katılım' : yoklar.join(', ')}\n'
        'Geç (${gecler.length}): ${gecler.isEmpty ? '-' : gecler.join(', ')}\n'
        'İzinli (${izinliler.length}): ${izinliler.isEmpty ? '-' : izinliler.join(', ')}';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.siniflar.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Hızlı Yoklama')),
        body: const Center(child: Text('Önce Sınıf Listeleri bölümünden şube ekleyin.')),
      );
    }

    final sinif = widget.siniflar.firstWhere((s) => s.subeAdi == _seciliSube);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hızlı Yoklama'),
        actions: [
          DropdownButton<String>(
            value: _seciliSaat,
            dropdownColor: const Color(0xFF1E293B),
            underline: const SizedBox(),
            items: List.generate(10, (i) => '${i + 1}. Ders')
                .map((s) => DropdownMenuItem(
                      value: s,
                      child: Text(s, style: const TextStyle(color: Color(0xFFEAB308), fontSize: 12)),
                    ))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _seciliSaat = v);
            },
          ),
          IconButton(
            tooltip: 'Veli/İdare Özetini Kopyala',
            icon: const Icon(Icons.copy_all, color: Color(0xFFEAB308)),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: _raporMetni()));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Yoklama özeti panoya kopyalandı.')),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: widget.siniflar.length,
              itemBuilder: (_, i) {
                final s = widget.siniflar[i].subeAdi;
                final secili = s == _seciliSube;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(s),
                    selected: secili,
                    selectedColor: const Color(0xFFEAB308),
                    labelStyle: TextStyle(
                      color: secili ? const Color(0xFF0F172A) : null,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) => setState(() => _subeSec(s)),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: sinif.ogrenciler.length,
              itemBuilder: (_, i) {
                final ogr = sinif.ogrenciler[i];
                final durum = _anlikDurumlar[ogr] ?? 'Var';
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ogr, style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          children: ['Var', 'Yok', 'Geç', 'İzinli'].map((d) {
                            final secili = durum == d;
                            return ChoiceChip(
                              label: Text(d, style: const TextStyle(fontSize: 12)),
                              selected: secili,
                              selectedColor: d == 'Yok'
                                  ? Colors.redAccent
                                  : d == 'Var'
                                      ? const Color(0xFFEAB308)
                                      : Colors.amber,
                              labelStyle: TextStyle(
                                color: secili ? const Color(0xFF0F172A) : null,
                                fontWeight: FontWeight.bold,
                              ),
                              onSelected: (_) => setState(() => _anlikDurumlar[ogr] = d),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEAB308),
                  foregroundColor: const Color(0xFF0F172A),
                ),
                onPressed: () async {
                  final now = DateTime.now();
                  final tarih =
                      '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}';
                  widget.yoklamalar.insert(
                    0,
                    YoklamaKaydi(
                      id: DateTime.now().microsecondsSinceEpoch.toString(),
                      tarih: tarih,
                      sube: _seciliSube,
                      dersSaat: _seciliSaat,
                      durumlar: Map<String, String>.from(_anlikDurumlar),
                    ),
                  );
                  await widget.onKaydet();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Yoklama yerel hafızaya kaydedildi.')),
                    );
                  }
                },
                icon: const Icon(Icons.save),
                label: const Text('Yoklamayı Kaydet', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// MODÜL 8: SINAV, YAZILI VE PERFORMANS NOTU DEFTERİ (AĞIRLIKLI ORTALAMA)
// ============================================================================

class NotDefteriEkrani extends StatefulWidget {
  final List<SinifKaydi> siniflar;
  final List<NotKaydi> notlar;
  final Future<void> Function() onKaydet;

  const NotDefteriEkrani({
    super.key,
    required this.siniflar,
    required this.notlar,
    required this.onKaydet,
  });

  @override
  State<NotDefteriEkrani> createState() => _NotDefteriEkraniState();
}

class _NotDefteriEkraniState extends State<NotDefteriEkrani> {
  String _seciliSube = '';

  @override
  void initState() {
    super.initState();
    if (widget.siniflar.isNotEmpty) {
      _seciliSube = widget.siniflar.first.subeAdi;
    }
  }

  NotKaydi _kayitGetir(String sube, String ogrenci) {
    final mevcut = widget.notlar.where((n) => n.sube == sube && n.ogrenci == ogrenci).toList();
    if (mevcut.isNotEmpty) return mevcut.first;
    final yeni = NotKaydi(sube: sube, ogrenci: ogrenci);
    widget.notlar.add(yeni);
    return yeni;
  }

  void _puanGirModal(NotKaydi kayit) {
    final y1 = TextEditingController(text: kayit.yazili1?.toString() ?? '');
    final y2 = TextEditingController(text: kayit.yazili2?.toString() ?? '');
    final perf = TextEditingController(text: kayit.performans?.toString() ?? '');
    final proj = TextEditingController(text: kayit.proje?.toString() ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(kayit.ogrenci, style: const TextStyle(fontSize: 15)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: y1,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: '1. Yazılı (%30)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: y2,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: '2. Yazılı (%30)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: perf,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Performans / Sözlü (%20)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: proj,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Proje (%20)', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEAB308),
              foregroundColor: const Color(0xFF0F172A),
            ),
            onPressed: () async {
              setState(() {
                kayit.yazili1 = double.tryParse(y1.text.trim());
                kayit.yazili2 = double.tryParse(y2.text.trim());
                kayit.performans = double.tryParse(perf.text.trim());
                kayit.proje = double.tryParse(proj.text.trim());
              });
              await widget.onKaydet();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.siniflar.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Not Defteri')),
        body: const Center(child: Text('Önce Sınıf Listeleri bölümünden şube ekleyin.')),
      );
    }

    final sinif = widget.siniflar.firstWhere((s) => s.subeAdi == _seciliSube);
    final kayitlar = sinif.ogrenciler.map((o) => _kayitGetir(_seciliSube, o)).toList();
    final sinifOrt = kayitlar.isEmpty
        ? 0.0
        : kayitlar.map((k) => k.ortalama).reduce((a, b) => a + b) / kayitlar.length;
    final takdirAdayi = kayitlar.where((k) => k.ortalama >= 85).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sınav & Performans Notları'),
        actions: [
          IconButton(
            tooltip: 'Not Çizelgesini Kopyala',
            icon: const Icon(Icons.copy_all, color: Color(0xFFEAB308)),
            onPressed: () {
              final metin = kayitlar
                  .map((k) =>
                      '${k.ogrenci}: Y1=${k.yazili1 ?? '-'}, Y2=${k.yazili2 ?? '-'}, P=${k.performans ?? '-'}, Prj=${k.proje ?? '-'} => Ort: ${k.ortalama.toStringAsFixed(1)}')
                  .join('\n');
              Clipboard.setData(ClipboardData(text: '$_seciliSube NOT ÇİZELGESİ\n$metin'));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Not çizelgesi panoya kopyalandı.')),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: widget.siniflar.length,
              itemBuilder: (_, i) {
                final s = widget.siniflar[i].subeAdi;
                final secili = s == _seciliSube;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(s),
                    selected: secili,
                    selectedColor: const Color(0xFFEAB308),
                    labelStyle: TextStyle(
                      color: secili ? const Color(0xFF0F172A) : null,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) => setState(() => _seciliSube = s),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$_seciliSube Ortalaması: ${sinifOrt.toStringAsFixed(1)}',
                      style: const TextStyle(color: Color(0xFFEAB308), fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '85+ Başarılı: $takdirAdayi öğrenci',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: kayitlar.length,
              itemBuilder: (_, i) {
                final k = kayitlar[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    onTap: () => _puanGirModal(k),
                    title: Text(k.ogrenci, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                      'Y1: ${k.yazili1 ?? '-'} • Y2: ${k.yazili2 ?? '-'} • Perf: ${k.performans ?? '-'} • Proje: ${k.proje ?? '-'}',
                    ),
                    trailing: CircleAvatar(
                      backgroundColor: const Color(0xFFEAB308),
                      foregroundColor: const Color(0xFF0F172A),
                      child: Text(
                        k.ortalama.toStringAsFixed(0),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// MODÜL 9: KELEBEK SINAV VE OTURMA DÜZENİ YARDIMCISI
// ============================================================================

class KelebekDuzeniEkrani extends StatefulWidget {
  final List<SinifKaydi> siniflar;

  const KelebekDuzeniEkrani({super.key, required this.siniflar});

  @override
  State<KelebekDuzeniEkrani> createState() => _KelebekDuzeniEkraniState();
}

class _KelebekDuzeniEkraniState extends State<KelebekDuzeniEkrani> {
  final Set<String> _seciliSubeler = {};
  List<String> _oturmaPlani = [];

  @override
  void initState() {
    super.initState();
    for (final s in widget.siniflar.take(2)) {
      _seciliSubeler.add(s.subeAdi);
    }
    _dagit();
  }

  void _dagit() {
    final havuzlar = <String, List<String>>{};
    for (final sube in _seciliSubeler) {
      final s = widget.siniflar.firstWhere((e) => e.subeAdi == sube);
      final kopya = List<String>.from(s.ogrenciler)..shuffle();
      havuzlar[sube] = kopya.map((o) => '[$sube] $o').toList();
    }

    final sonuc = <String>[];
    String? sonSube;
    while (havuzlar.values.any((l) => l.isNotEmpty)) {
      final uygunSubeler = havuzlar.keys
          .where((k) => havuzlar[k]!.isNotEmpty && k != sonSube)
          .toList()
        ..sort((a, b) => havuzlar[b]!.length.compareTo(havuzlar[a]!.length));

      final secilen = uygunSubeler.isNotEmpty
          ? uygunSubeler.first
          : havuzlar.keys.firstWhere((k) => havuzlar[k]!.isNotEmpty);

      sonuc.add(havuzlar[secilen]!.removeAt(0));
      sonSube = secilen;
    }

    setState(() => _oturmaPlani = sonuc);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelebek Oturma Düzeni'),
        actions: [
          IconButton(
            tooltip: 'Düzeni Kopyala',
            icon: const Icon(Icons.copy_all, color: Color(0xFFEAB308)),
            onPressed: () {
              final metin = List.generate(
                _oturmaPlani.length,
                (i) => 'Sıra ${i + 1}: ${_oturmaPlani[i]}',
              ).join('\n');
              Clipboard.setData(ClipboardData(text: 'KELEBEK SINAV OTURMA DÜZENİ\n$metin'));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Kelebek oturma düzeni panoya kopyalandı.')),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              children: widget.siniflar.map((s) {
                final secili = _seciliSubeler.contains(s.subeAdi);
                return FilterChip(
                  label: Text(s.subeAdi),
                  selected: secili,
                  selectedColor: const Color(0xFFEAB308),
                  labelStyle: TextStyle(
                    color: secili ? const Color(0xFF0F172A) : null,
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (v) {
                    setState(() {
                      if (v) {
                        _seciliSubeler.add(s.subeAdi);
                      } else {
                        _seciliSubeler.remove(s.subeAdi);
                      }
                    });
                    _dagit();
                  },
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEAB308),
                  foregroundColor: const Color(0xFF0F172A),
                ),
                onPressed: _dagit,
                icon: const Icon(Icons.shuffle),
                label: const Text('Çakışmasız Yeniden Dağıt', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: (_oturmaPlani.length / 2).ceil(),
              itemBuilder: (_, siraIdx) {
                final sol = _oturmaPlani[siraIdx * 2];
                final sag = (siraIdx * 2 + 1) < _oturmaPlani.length
                    ? _oturmaPlani[siraIdx * 2 + 1]
                    : 'BOŞ SIRA';
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${siraIdx + 1}. Sıra',
                          style: const TextStyle(color: Color(0xFFEAB308), fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(child: Text('Sol: $sol', style: const TextStyle(fontSize: 12))),
                            const SizedBox(width: 8),
                            Expanded(child: Text('Sağ: $sag', style: const TextStyle(fontSize: 12))),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// MODÜL 10: ÖDEV VE PROJE TAKİP MODÜLÜ (EKSİK ÖDEV RAPORU DAHİL)
// ============================================================================

class OdevTakipEkrani extends StatefulWidget {
  final List<SinifKaydi> siniflar;
  final List<OdevKaydi> odevler;
  final Future<void> Function() onKaydet;

  const OdevTakipEkrani({
    super.key,
    required this.siniflar,
    required this.odevler,
    required this.onKaydet,
  });

  @override
  State<OdevTakipEkrani> createState() => _OdevTakipEkraniState();
}

class _OdevTakipEkraniState extends State<OdevTakipEkrani> {
  void _odevEkle() {
    String sube = widget.siniflar.isNotEmpty ? widget.siniflar.first.subeAdi : '10/G';
    final baslikCtrl = TextEditingController();
    final tarihCtrl = TextEditingController(text: '25.12.2026');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Yeni Ödev / Proje Tanımla'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: sube,
              items: widget.siniflar
                  .map((s) => DropdownMenuItem(value: s.subeAdi, child: Text(s.subeAdi)))
                  .toList(),
              onChanged: (v) {
                if (v != null) sube = v;
              },
              decoration: const InputDecoration(labelText: 'Şube', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: baslikCtrl,
              decoration: const InputDecoration(labelText: 'Ödev Konusu', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: tarihCtrl,
              decoration: const InputDecoration(labelText: 'Teslim Tarihi', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEAB308),
              foregroundColor: const Color(0xFF0F172A),
            ),
            onPressed: () async {
              if (baslikCtrl.text.trim().isEmpty) return;
              setState(() {
                widget.odevler.insert(
                  0,
                  OdevKaydi(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    sube: sube,
                    baslik: baslikCtrl.text.trim(),
                    sonTarih: tarihCtrl.text.trim(),
                    teslimEdenler: [],
                  ),
                );
              });
              await widget.onKaydet();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ödev & Proje Takibi')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFEAB308),
        foregroundColor: const Color(0xFF0F172A),
        onPressed: _odevEkle,
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: widget.odevler.length,
        itemBuilder: (_, i) {
          final odev = widget.odevler[i];
          final sinif = widget.siniflar.firstWhere(
            (s) => s.subeAdi == odev.sube,
            orElse: () => SinifKaydi(subeAdi: odev.sube, derslik: '', ogrenciler: []),
          );
          final eksikOlanlar =
              sinif.ogrenciler.where((o) => !odev.teslimEdenler.contains(o)).toList();

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ExpansionTile(
              title: Text(
                '${odev.sube} • ${odev.baslik}',
                style: const TextStyle(color: Color(0xFFEAB308), fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'Teslim: ${odev.sonTarih} • Tamamlayan: ${odev.teslimEdenler.length}/${sinif.ogrenciler.length} (Eksik: ${eksikOlanlar.length})',
              ),
              trailing: IconButton(
                tooltip: 'Eksik Ödev Raporunu Kopyala',
                icon: const Icon(Icons.copy, size: 18, color: Color(0xFFEAB308)),
                onPressed: () {
                  final rapor =
                      'EKSİK ÖDEV RAPORU (${odev.sube} • ${odev.baslik})\nTeslim Etmeyenler (${eksikOlanlar.length}):\n${eksikOlanlar.isEmpty ? 'Eksik öğrenci yok' : eksikOlanlar.join('\n')}';
                  Clipboard.setData(ClipboardData(text: rapor));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Eksik ödev raporu panoya kopyalandı.')),
                  );
                },
              ),
              children: sinif.ogrenciler.map((ogr) {
                final teslim = odev.teslimEdenler.contains(ogr);
                return CheckboxListTile(
                  dense: true,
                  title: Text(ogr),
                  value: teslim,
                  activeColor: const Color(0xFFEAB308),
                  checkColor: const Color(0xFF0F172A),
                  onChanged: (v) async {
                    setState(() {
                      if (v == true) {
                        odev.teslimEdenler.add(ogr);
                      } else {
                        odev.teslimEdenler.remove(ogr);
                      }
                    });
                    await widget.onKaydet();
                  },
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }
}

// ============================================================================
// MODÜL 11: REHBERLİK, GÖRÜŞME VE DAVRANIŞ NOTLARI
// ============================================================================

class RehberlikEkrani extends StatefulWidget {
  final List<SinifKaydi> siniflar;
  final List<RehberlikNotu> notlar;
  final Future<void> Function() onKaydet;

  const RehberlikEkrani({
    super.key,
    required this.siniflar,
    required this.notlar,
    required this.onKaydet,
  });

  @override
  State<RehberlikEkrani> createState() => _RehberlikEkraniState();
}

class _RehberlikEkraniState extends State<RehberlikEkrani> {
  void _ekle() {
    final subeCtrl = TextEditingController(text: '10/G');
    final ogrCtrl = TextEditingController();
    final icerikCtrl = TextEditingController();
    String tur = 'Veli Görüşmesi';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rehberlik / Görüşme Notu'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: subeCtrl,
                decoration: const InputDecoration(labelText: 'Şube', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: ogrCtrl,
                decoration: const InputDecoration(labelText: 'Öğrenci Adı', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: tur,
                items: ['Olumlu', 'Dikkat', 'Veli Görüşmesi']
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) tur = v;
                },
                decoration: const InputDecoration(labelText: 'Not Türü', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: icerikCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Görüşme / Gözlem Notu', border: OutlineInputBorder()),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEAB308),
              foregroundColor: const Color(0xFF0F172A),
            ),
            onPressed: () async {
              if (ogrCtrl.text.trim().isEmpty || icerikCtrl.text.trim().isEmpty) return;
              final now = DateTime.now();
              final tarih =
                  '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}';
              setState(() {
                widget.notlar.insert(
                  0,
                  RehberlikNotu(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    tarih: tarih,
                    sube: subeCtrl.text.trim(),
                    ogrenci: ogrCtrl.text.trim(),
                    tur: tur,
                    icerik: icerikCtrl.text.trim(),
                  ),
                );
              });
              await widget.onKaydet();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rehberlik & Veli Görüşmeleri')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFEAB308),
        foregroundColor: const Color(0xFF0F172A),
        onPressed: _ekle,
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: widget.notlar.length,
        itemBuilder: (_, i) {
          final n = widget.notlar[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(
                '${n.sube} • ${n.ogrenci} [${n.tur}]',
                style: const TextStyle(color: Color(0xFFEAB308), fontWeight: FontWeight.bold),
              ),
              subtitle: Text('${n.tarih}\n${n.icerik}'),
              isThreeLine: true,
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  setState(() => widget.notlar.remove(n));
                  await widget.onKaydet();
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

// ============================================================================
// MODÜL 12: KULÜP, SOSYAL ETKİNLİK VE TİYATRO/PROJE PANOSU
// ============================================================================

class EtkinlikPanosuEkrani extends StatefulWidget {
  final List<EtkinlikGorevi> etkinlikler;
  final Future<void> Function() onKaydet;

  const EtkinlikPanosuEkrani({
    super.key,
    required this.etkinlikler,
    required this.onKaydet,
  });

  @override
  State<EtkinlikPanosuEkrani> createState() => _EtkinlikPanosuEkraniState();
}

class _EtkinlikPanosuEkraniState extends State<EtkinlikPanosuEkrani> {
  void _ekle() {
    String kategori = 'Tiyatro/Sahne';
    final baslikCtrl = TextEditingController();
    final sorumluCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kulüp / Tiyatro / Etkinlik Görevi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: kategori,
              items: ['Kulüp', 'Tiyatro/Sahne', 'Gezi/Tören']
                  .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                  .toList(),
              onChanged: (v) {
                if (v != null) kategori = v;
              },
              decoration: const InputDecoration(labelText: 'Kategori', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: baslikCtrl,
              decoration: const InputDecoration(labelText: 'Görev / Prova / Etkinlik', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: sorumluCtrl,
              decoration: const InputDecoration(labelText: 'Sorumlu Öğrenci / Ekip', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEAB308),
              foregroundColor: const Color(0xFF0F172A),
            ),
            onPressed: () async {
              if (baslikCtrl.text.trim().isEmpty) return;
              setState(() {
                widget.etkinlikler.insert(
                  0,
                  EtkinlikGorevi(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    kategori: kategori,
                    baslik: baslikCtrl.text.trim(),
                    sorumlu: sorumluCtrl.text.trim(),
                  ),
                );
              });
              await widget.onKaydet();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kulüp, Etkinlik & Tiyatro')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFEAB308),
        foregroundColor: const Color(0xFF0F172A),
        onPressed: _ekle,
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: widget.etkinlikler.length,
        itemBuilder: (_, i) {
          final e = widget.etkinlikler[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: CheckboxListTile(
              value: e.tamamlandi,
              activeColor: const Color(0xFFEAB308),
              checkColor: const Color(0xFF0F172A),
              title: Text(
                '[${e.kategori}] ${e.baslik}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  decoration: e.tamamlandi ? TextDecoration.lineThrough : null,
                ),
              ),
              subtitle: Text('Sorumlu: ${e.sorumlu.isEmpty ? '-' : e.sorumlu}'),
              onChanged: (v) async {
                setState(() => e.tamamlandi = v ?? false);
                await widget.onKaydet();
              },
            ),
          );
        },
      ),
    );
  }
}

// ============================================================================
// MODÜL 13: ZÜMRE, KURUL VE TOPLANTI GÜNDEM NOTLARI
// ============================================================================

class ToplantiEkrani extends StatefulWidget {
  final List<ToplantiNotu> toplantilar;
  final Future<void> Function() onKaydet;

  const ToplantiEkrani({
    super.key,
    required this.toplantilar,
    required this.onKaydet,
  });

  @override
  State<ToplantiEkrani> createState() => _ToplantiEkraniState();
}

class _ToplantiEkraniState extends State<ToplantiEkrani> {
  void _ekle() {
    String tur = 'Zümre';
    final gundemCtrl = TextEditingController();
    final kararCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Toplantı / Zümre Kaydı'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: tur,
                items: ['Zümre', 'ŞÖK', 'İdare Kurulu']
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) tur = v;
                },
                decoration: const InputDecoration(labelText: 'Kurul Türü', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: gundemCtrl,
                decoration: const InputDecoration(labelText: 'Gündem Maddesi', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: kararCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Alınan Kararlar', border: OutlineInputBorder()),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEAB308),
              foregroundColor: const Color(0xFF0F172A),
            ),
            onPressed: () async {
              if (gundemCtrl.text.trim().isEmpty) return;
              final now = DateTime.now();
              final tarih =
                  '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}';
              setState(() {
                widget.toplantilar.insert(
                  0,
                  ToplantiNotu(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    tarih: tarih,
                    tur: tur,
                    gundem: gundemCtrl.text.trim(),
                    kararlar: kararCtrl.text.trim(),
                  ),
                );
              });
              await widget.onKaydet();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Zümre & Kurul Notları')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFEAB308),
        foregroundColor: const Color(0xFF0F172A),
        onPressed: _ekle,
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: widget.toplantilar.length,
        itemBuilder: (_, i) {
          final t = widget.toplantilar[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${t.tur} • ${t.tarih}',
                    style: const TextStyle(color: Color(0xFFEAB308), fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text('Gündem: ${t.gundem}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Kararlar: ${t.kararlar}'),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ============================================================================
// MODÜL 14: DERS MATERYALİ, SORU HAVUZU VE BAĞLANTI KASASI
// ============================================================================

class MateryalKasasiEkrani extends StatefulWidget {
  final List<MateryalKaydi> materyaller;
  final Future<void> Function() onKaydet;

  const MateryalKasasiEkrani({
    super.key,
    required this.materyaller,
    required this.onKaydet,
  });

  @override
  State<MateryalKasasiEkrani> createState() => _MateryalKasasiEkraniState();
}

class _MateryalKasasiEkraniState extends State<MateryalKasasiEkrani> {
  String _arama = '';

  void _ekle() {
    final dersCtrl = TextEditingController(text: 'Felsefe');
    final uniteCtrl = TextEditingController();
    final baslikCtrl = TextEditingController();
    final icerikCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Materyal / Bağlantı Ekle'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: dersCtrl,
                decoration: const InputDecoration(labelText: 'Ders', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: uniteCtrl,
                decoration: const InputDecoration(labelText: 'Ünite / Etiket', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: baslikCtrl,
                decoration: const InputDecoration(labelText: 'Başlık (PDF, Sunum, Link)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: icerikCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Bağlantı veya Özet Not', border: OutlineInputBorder()),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEAB308),
              foregroundColor: const Color(0xFF0F172A),
            ),
            onPressed: () async {
              if (baslikCtrl.text.trim().isEmpty) return;
              setState(() {
                widget.materyaller.insert(
                  0,
                  MateryalKaydi(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    ders: dersCtrl.text.trim(),
                    unite: uniteCtrl.text.trim(),
                    baslik: baslikCtrl.text.trim(),
                    baglantiVeyaNot: icerikCtrl.text.trim(),
                  ),
                );
              });
              await widget.onKaydet();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtreli = widget.materyaller
        .where((m) =>
            m.baslik.toLowerCase().contains(_arama.toLowerCase()) ||
            m.unite.toLowerCase().contains(_arama.toLowerCase()) ||
            m.ders.toLowerCase().contains(_arama.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Ders Materyali & Bağlantı Kasası')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFEAB308),
        foregroundColor: const Color(0xFF0F172A),
        onPressed: _ekle,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (v) => setState(() => _arama = v),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Ders, ünite veya başlık ara...',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              itemCount: filtreli.length,
              itemBuilder: (_, i) {
                final m = filtreli[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(
                      '${m.ders} • ${m.baslik}',
                      style: const TextStyle(color: Color(0xFFEAB308), fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('${m.unite}\n${m.baglantiVeyaNot}'),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: const Icon(Icons.copy, size: 18),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: m.baglantiVeyaNot));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('İçerik/bağlantı kopyalandı.')),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// MODÜL 15: AKILLI DERS ZİLİ VE ZAMANLAYICI (40 DK DERS / ETÜT / POMODORO)
// ============================================================================

class ZamanlayiciEkrani extends StatefulWidget {
  const ZamanlayiciEkrani({super.key});

  @override
  State<ZamanlayiciEkrani> createState() => _ZamanlayiciEkraniState();
}

class _ZamanlayiciEkraniState extends State<ZamanlayiciEkrani> {
  int _kalanSaniye = 40 * 60;
  int _seciliDakika = 40;
  Timer? _timer;
  bool _calisiyor = false;

  void _modSec(int dakika) {
    _timer?.cancel();
    setState(() {
      _calisiyor = false;
      _seciliDakika = dakika;
      _kalanSaniye = dakika * 60;
    });
  }

  void _baslatDurdur() {
    if (_calisiyor) {
      _timer?.cancel();
      setState(() => _calisiyor = false);
      return;
    }

    setState(() => _calisiyor = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_kalanSaniye <= 1) {
        t.cancel();
        HapticFeedback.heavyImpact();
        setState(() {
          _calisiyor = false;
          _kalanSaniye = 0;
        });
      } else {
        setState(() => _kalanSaniye--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dk = (_kalanSaniye ~/ 60).toString().padLeft(2, '0');
    final sn = (_kalanSaniye % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(title: const Text('Ders Zili & Etüt Zamanlayıcı')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Wrap(
              spacing: 10,
              children: [
                ChoiceChip(
                  label: const Text('40 Dk Ders'),
                  selected: _seciliDakika == 40,
                  selectedColor: const Color(0xFFEAB308),
                  labelStyle:
                      TextStyle(color: _seciliDakika == 40 ? const Color(0xFF0F172A) : null),
                  onSelected: (_) => _modSec(40),
                ),
                ChoiceChip(
                  label: const Text('25 Dk Pomodoro'),
                  selected: _seciliDakika == 25,
                  selectedColor: const Color(0xFFEAB308),
                  labelStyle:
                      TextStyle(color: _seciliDakika == 25 ? const Color(0xFF0F172A) : null),
                  onSelected: (_) => _modSec(25),
                ),
                ChoiceChip(
                  label: const Text('10 Dk Teneffüs'),
                  selected: _seciliDakika == 10,
                  selectedColor: const Color(0xFFEAB308),
                  labelStyle:
                      TextStyle(color: _seciliDakika == 10 ? const Color(0xFF0F172A) : null),
                  onSelected: (_) => _modSec(10),
                ),
              ],
            ),
            const SizedBox(height: 36),
            Text(
              '$dk:$sn',
              style: const TextStyle(
                fontSize: 68,
                fontWeight: FontWeight.bold,
                color: Color(0xFFEAB308),
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEAB308),
                    foregroundColor: const Color(0xFF0F172A),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  ),
                  onPressed: _baslatDurdur,
                  icon: Icon(_calisiyor ? Icons.pause : Icons.play_arrow),
                  label: Text(
                    _calisiyor ? 'Duraklat' : 'Başlat',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () => _modSec(_seciliDakika),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Sıfırla'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// MODÜL 16: KİŞİSEL AJANDA VE İDARİ İŞLER HATIRLATICISI
// ============================================================================

class AjandaEkrani extends StatefulWidget {
  final List<AjandaGorevi> ajanda;
  final Future<void> Function() onKaydet;

  const AjandaEkrani({
    super.key,
    required this.ajanda,
    required this.onKaydet,
  });

  @override
  State<AjandaEkrani> createState() => _AjandaEkraniState();
}

class _AjandaEkraniState extends State<AjandaEkrani> {
  void _ekle() {
    final baslikCtrl = TextEditingController();
    final tarihCtrl = TextEditingController();
    String oncelik = 'Yüksek';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('İdari İş / Hatırlatıcı Ekle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: baslikCtrl,
              decoration:
                  const InputDecoration(labelText: 'Görev (E-Okul, MEBBİS, Evrak)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: tarihCtrl,
              decoration: const InputDecoration(labelText: 'Son Tarih / Saat', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: oncelik,
              items: ['Yüksek', 'Normal']
                  .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                  .toList(),
              onChanged: (v) {
                if (v != null) oncelik = v;
              },
              decoration: const InputDecoration(labelText: 'Öncelik', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEAB308),
              foregroundColor: const Color(0xFF0F172A),
            ),
            onPressed: () async {
              if (baslikCtrl.text.trim().isEmpty) return;
              setState(() {
                widget.ajanda.insert(
                  0,
                  AjandaGorevi(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    baslik: baslikCtrl.text.trim(),
                    sonTarih: tarihCtrl.text.trim(),
                    oncelik: oncelik,
                  ),
                );
              });
              await widget.onKaydet();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('İdari Ajanda & Hatırlatıcı')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFEAB308),
        foregroundColor: const Color(0xFF0F172A),
        onPressed: _ekle,
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: widget.ajanda.length,
        itemBuilder: (_, i) {
          final g = widget.ajanda[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: CheckboxListTile(
              value: g.tamamlandi,
              activeColor: const Color(0xFFEAB308),
              checkColor: const Color(0xFF0F172A),
              title: Text(
                g.baslik,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  decoration: g.tamamlandi ? TextDecoration.lineThrough : null,
                ),
              ),
              subtitle: Text('Son Tarih: ${g.sonTarih} • Öncelik: ${g.oncelik}'),
              onChanged: (v) async {
                setState(() => g.tamamlandi = v ?? false);
                await widget.onKaydet();
              },
            ),
          );
        },
      ),
    );
  }
}

// ============================================================================
// MODÜL 18 & 20: BULUT YEDEKLEME, PROFİL, TEMA VE GİZLİLİK AYARLARI
// ============================================================================

class YedeklemeAyarlarEkrani extends StatefulWidget {
  final bool koyuTema;
  final String ogretmenAdi;
  final String okulAdi;
  final Future<void> Function(String, String) onProfilKaydet;
  final Future<void> Function(bool) onTemaDegistir;
  final String Function() jsonDisariAktar;
  final Future<void> Function(String) jsonIceriAktar;
  final Future<void> Function() verileriSifirla;

  const YedeklemeAyarlarEkrani({
    super.key,
    required this.koyuTema,
    required this.ogretmenAdi,
    required this.okulAdi,
    required this.onProfilKaydet,
    required this.onTemaDegistir,
    required this.jsonDisariAktar,
    required this.jsonIceriAktar,
    required this.verileriSifirla,
  });

  @override
  State<YedeklemeAyarlarEkrani> createState() => _YedeklemeAyarlarEkraniState();
}

class _YedeklemeAyarlarEkraniState extends State<YedeklemeAyarlarEkrani> {
  late bool _koyu;
  late TextEditingController _adCtrl;
  late TextEditingController _okulCtrl;

  @override
  void initState() {
    super.initState();
    _koyu = widget.koyuTema;
    _adCtrl = TextEditingController(text: widget.ogretmenAdi);
    _okulCtrl = TextEditingController(text: widget.okulAdi);
  }

  @override
  void dispose() {
    _adCtrl.dispose();
    _okulCtrl.dispose();
    super.dispose();
  }

  void _geriYukleModal() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('JSON Yedekten Geri Yükle'),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'Daha önce dışa aktardığınız JSON yedek metnini buraya yapıştırın...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEAB308),
              foregroundColor: const Color(0xFF0F172A),
            ),
            onPressed: () async {
              try {
                await widget.jsonIceriAktar(ctrl.text.trim());
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Yedek başarıyla geri yüklendi.')),
                  );
                }
              } catch (_) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Hata: Geçerli bir JSON yedek verisi girin.')),
                  );
                }
              }
            },
            child: const Text('Geri Yükle'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bulut Yedekleme & Mağaza Ayarları')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Öğretmen ve Kurum Profili',
                    style: TextStyle(color: Color(0xFFEAB308), fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _adCtrl,
                    decoration: const InputDecoration(labelText: 'Ad Soyad', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _okulCtrl,
                    decoration: const InputDecoration(labelText: 'Okul / Kurum Adı', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEAB308),
                        foregroundColor: const Color(0xFF0F172A),
                      ),
                      onPressed: () async {
                        await widget.onProfilKaydet(_adCtrl.text.trim(), _okulCtrl.text.trim());
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Profil bilgileri kaydedildi.')),
                          );
                        }
                      },
                      child: const Text('Profili Kaydet', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: SwitchListTile(
              title: const Text('Koyu Tema (Lacivert & Altın Sarısı)'),
              subtitle: const Text('Göz yormayan yüksek kontrastlı sınıf görünümü'),
              value: _koyu,
              activeColor: const Color(0xFFEAB308),
              onChanged: (val) async {
                setState(() => _koyu = val);
                await widget.onTemaDegistir(val);
              },
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Cihazlar Arası Bulut / JSON Yedekleme',
                    style: TextStyle(color: Color(0xFFEAB308), fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tüm ders programı, yıllık plan, sınıf listesi, yoklama ve notlarınızı tek parça JSON yedeği olarak alıp Google Drive, iCloud veya e-posta üzerinden yeni telefonunuza aktarabilirsiniz.',
                    style: TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEAB308),
                        foregroundColor: const Color(0xFF0F172A),
                      ),
                      onPressed: () {
                        final veri = widget.jsonDisariAktar();
                        Clipboard.setData(ClipboardData(text: veri));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Tüm uygulama yedeği (JSON) panoya kopyalandı.')),
                        );
                      },
                      icon: const Icon(Icons.cloud_upload_outlined),
                      label: const Text('Yedeği Dışa Aktar (JSON Kopyala)'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _geriYukleModal,
                      icon: const Icon(Icons.cloud_download_outlined),
                      label: const Text('Yedekten Geri Yükle (JSON Yapıştır)'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Gizlilik ve Veri Yönetimi (App Store & Google Play)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    '• Uygulama çevrimdışı önceliklidir; verileriniz yalnızca cihazınızda saklanır.\n'
                    '• Mağaza kurallarına uygun olarak tüm verileri kalıcı biçimde silebilirsiniz.',
                    style: TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                      onPressed: () async {
                        await widget.verileriSifirla();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Tüm veriler sıfırlandı.')),
                          );
                        }
                      },
                      icon: const Icon(Icons.delete_forever),
                      label: const Text('Tüm Yerel Verileri Kalıcı Olarak Sil'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
