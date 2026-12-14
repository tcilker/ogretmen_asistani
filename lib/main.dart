import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const OgretmenAsistaniApp());
}

class OgretmenAsistaniApp extends StatelessWidget {
  const OgretmenAsistaniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Öğretmen Asistanı',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFEAB308),
          surface: Color(0xFF1E293B),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F172A),
          elevation: 0,
        ),
      ),
      home: const AnaSayfaKabugu(),
    );
  }
}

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
  final int haftaNo;
  final String tarihAraligi;
  final String sinifSeviyesi;
  final String dersAdi;
  final String unite;
  final String kazanim;
  bool tamamlandi;

  YillikPlanKaydi({
    required this.haftaNo,
    required this.tarihAraligi,
    required this.sinifSeviyesi,
    required this.dersAdi,
    required this.unite,
    required this.kazanim,
    this.tamamlandi = false,
  });

  Map<String, dynamic> toJson() => {
        'haftaNo': haftaNo,
        'tarihAraligi': tarihAraligi,
        'sinifSeviyesi': sinifSeviyesi,
        'dersAdi': dersAdi,
        'unite': unite,
        'kazanim': kazanim,
        'tamamlandi': tamamlandi,
      };

  factory YillikPlanKaydi.fromJson(Map<String, dynamic> json) => YillikPlanKaydi(
        haftaNo: json['haftaNo'] as int,
        tarihAraligi: json['tarihAraligi'] as String,
        sinifSeviyesi: json['sinifSeviyesi'] as String,
        dersAdi: json['dersAdi'] as String,
        unite: json['unite'] as String,
        kazanim: json['kazanim'] as String,
        tamamlandi: (json['tamamlandi'] as bool?) ?? false,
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

class AnaSayfaKabugu extends StatefulWidget {
  const AnaSayfaKabugu({super.key});

  @override
  State<AnaSayfaKabugu> createState() => _AnaSayfaKabuguState();
}

class _AnaSayfaKabuguState extends State<AnaSayfaKabugu> {
  static const String _kNobetGunu = 'nobet_gunu_v1';
  static const String _kAktifGun = 'aktif_gun_v1';
  static const String _kSaatDilimleri = 'saat_dilimleri_v1';
  static const String _kProgramHucreleri = 'program_hucreleri_v1';
  static const String _kYillikPlanlar = 'yillik_planlar_v1';
  static const String _kSinifListeleri = 'sinif_listeleri_v1';

  String _nobetGunu = 'Cuma';
  String _aktifGun = 'Pazartesi';
  bool _yukleniyor = true;

  final List<String> _gunler = [
    'Pazartesi',
    'Salı',
    'Çarşamba',
    'Perşembe',
    'Cuma',
  ];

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

  List<SaatDilimi> _saatDilimleri = [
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

  late List<DersHucre> _programHucreleri = _varsayilanHucreler();
 late List<YillikPlanKaydi> _yillikPlanlar;
late List<SinifKaydi> _sinifListeleri;

  List<DersHucre> _varsayilanHucreler() => [
        for (final gun in _gunler)
          for (int s = 1; s <= 10; s++) DersHucre(gun: gun, dersNo: s),
      ];

  List<YillikPlanKaydi> _varsayilanYillikPlanlar() => [
        YillikPlanKaydi(
          haftaNo: 14,
          tarihAraligi: '14 - 18 Aralık',
          sinifSeviyesi: '10. Sınıf',
          dersAdi: 'Felsefe',
          unite: '3. Ünite: Felsefenin Temel Konuları ve Problemleri',
          kazanim: 'Din felsefesinin temel kavramlarını ve akıl-inanç ilişkisini sorgular.',
          tamamlandi: true,
        ),
        YillikPlanKaydi(
          haftaNo: 15,
          tarihAraligi: '21 - 25 Aralık',
          sinifSeviyesi: '10. Sınıf',
          dersAdi: 'Felsefe',
          unite: '3. Ünite: Felsefenin Temel Konuları ve Problemleri',
          kazanim: 'Tanrının varlığına ilişkin felsefi yaklaşımları karşılaştırır.',
        ),
        YillikPlanKaydi(
          haftaNo: 14,
          tarihAraligi: '14 - 18 Aralık',
          sinifSeviyesi: '9. Sınıf',
          dersAdi: 'Seçmeli Düşünme Eğitimi',
          unite: '2. Ünite: Akıl Yürütme ve Argümantasyon',
          kazanim: 'Tümdengelim, tümevarım ve analoji yöntemlerini ayırt eder.',
        ),
      ];

  List<SinifKaydi> _varsayilanSiniflar() => [
        SinifKaydi(
          subeAdi: '10/G',
          derslik: 'Z-04',
          ogrenciler: ['101 - Arda Kaya', '104 - Zeynep Demir', '108 - Mert Yılmaz'],
        ),
        SinifKaydi(
          subeAdi: '11/B',
          derslik: '205',
          ogrenciler: ['202 - Elif Şahin', '209 - Emirhan Çelik', '215 - Selin Aydın'],
        ),
      ];

  @override
  void initState() {
    super.initState();
    _verileriYukle();
  }

  Future<void> _verileriYukle() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nobetGunu = prefs.getString(_kNobetGunu) ?? 'Cuma';
      _aktifGun = prefs.getString(_kAktifGun) ?? 'Pazartesi';

      final saatJson = prefs.getString(_kSaatDilimleri);
      if (saatJson != null) {
        final list = jsonDecode(saatJson) as List;
        if (list.length == 10) {
          _saatDilimleri = list
              .map((e) => SaatDilimi.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }

      final hucreJson = prefs.getString(_kProgramHucreleri);
      if (hucreJson != null) {
        final list = jsonDecode(hucreJson) as List;
        if (list.isNotEmpty) {
          _programHucreleri = list
              .map((e) => DersHucre.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }

      final planJson = prefs.getString(_kYillikPlanlar);
      if (planJson != null) {
        final list = jsonDecode(planJson) as List;
        _yillikPlanlar = list
            .map((e) => YillikPlanKaydi.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      final sinifJson = prefs.getString(_kSinifListeleri);
      if (sinifJson != null) {
        final list = jsonDecode(sinifJson) as List;
        _sinifListeleri = list
            .map((e) => SinifKaydi.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      _yukleniyor = false;
    });
  }

  Future<void> _verileriKaydet() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kNobetGunu, _nobetGunu);
    await prefs.setString(_kAktifGun, _aktifGun);
    await prefs.setString(
      _kSaatDilimleri,
      jsonEncode(_saatDilimleri.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _kProgramHucreleri,
      jsonEncode(_programHucreleri.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _kYillikPlanlar,
      jsonEncode(_yillikPlanlar.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _kSinifListeleri,
      jsonEncode(_sinifListeleri.map((e) => e.toJson()).toList()),
    );
  }

  void _nobetGunuSecModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Nöbet Gününü Seçin',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFFEAB308),
              ),
            ),
            const SizedBox(height: 12),
            ..._gunler.map(
              (gun) => RadioListTile<String>(
                title: Text(gun),
                value: gun,
                groupValue: _nobetGunu,
                activeColor: const Color(0xFFEAB308),
                onChanged: (val) async {
                  if (val != null) {
                    setState(() => _nobetGunu = val);
                    await _verileriKaydet();
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _programOzetiPenceresi() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.80,
        minChildSize: 0.45,
        maxChildSize: 0.94,
        expand: false,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Haftalık Çizelgem (1-10. Saat)',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFEAB308),
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _dersProgramiSayfasiniAc();
                  },
                  icon: const Icon(Icons.edit, color: Color(0xFFEAB308), size: 18),
                  label: const Text('Düzenle', style: TextStyle(color: Color(0xFFEAB308))),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ..._gunler.map((gun) {
              final doluSaatler = _programHucreleri
                  .where((h) => h.gun == gun && h.dersAdi.isNotEmpty)
                  .toList();
              return Card(
                color: const Color(0xFF0F172A),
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
                            gun == _nobetGunu ? '$gun • NÖBET GÜNÜ' : gun,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: gun == _nobetGunu
                                  ? const Color(0xFFEAB308)
                                  : Colors.white,
                            ),
                          ),
                          Text(
                            '${doluSaatler.length} Ders',
                            style: const TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (doluSaatler.isEmpty)
                        const Text(
                          'Bu gün için ders kaydı girilmedi.',
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        )
                      else
                        ...doluSaatler.map((h) {
                          final dilim = _saatDilimleri[h.dersNo - 1];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(
                              '${h.dersNo}. Saat (${dilim.etiket}) • ${h.dersAdi}'
                              '${h.sinif.isNotEmpty ? ' • ${h.sinif}' : ''}'
                              '${h.derslik.isNotEmpty ? ' (${h.derslik})' : ''}',
                              style: const TextStyle(fontSize: 13),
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

  void _dersProgramiSayfasiniAc() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DersProgramiDuzenlemeEkrani(
          gunler: _gunler,
          baslangicGunu: _aktifGun,
          saatDilimleri: _saatDilimleri,
          hucreler: _programHucreleri,
          ortaogretimDersleri: _ortaogretimDersleri,
          nobetGunu: _nobetGunu,
          onKaydet: (yeniGun) async {
            _aktifGun = yeniGun;
            await _verileriKaydet();
            if (mounted) setState(() {});
          },
        ),
      ),
    );
  }

  void _yillikPlanSayfasiniAc() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => YillikPlanEkrani(
          planlar: _yillikPlanlar,
          onKaydet: () async {
            await _verileriKaydet();
            if (mounted) setState(() {});
          },
        ),
      ),
    );
  }

  void _sinifListeleriSayfasiniAc() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SinifListeleriEkrani(
          siniflar: _sinifListeleri,
          onKaydet: () async {
            await _verileriKaydet();
            if (mounted) setState(() {});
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

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Öğretmen Asistanı',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: _nobetGunuSecModal,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAB308).withOpacity(0.16),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFEAB308)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Nöbet: $_nobetGunu',
                      style: const TextStyle(
                        color: Color(0xFFEAB308),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.keyboard_arrow_down, color: Color(0xFFEAB308), size: 16),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            _anaMenuButonu(
              baslik: 'Ders Programım',
              altBaslik: '1-10. ders saatleri, başlangıç-bitiş ve çizelge oluşturma',
              ikon: Icons.calendar_month,
              onTap: _dersProgramiSayfasiniAc,
            ),
            const SizedBox(height: 14),
            _anaMenuButonu(
              baslik: 'Yıllık Plan',
              altBaslik: 'Haftalık ünite, kazanım ve tamamlanma takibi',
              ikon: Icons.menu_book_outlined,
              onTap: _yillikPlanSayfasiniAc,
            ),
            const SizedBox(height: 14),
            _anaMenuButonu(
              baslik: 'Sınıf Listeleri',
              altBaslik: 'Şube, derslik ve öğrenci listeleri',
              ikon: Icons.groups_outlined,
              onTap: _sinifListeleriSayfasiniAc,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFEAB308),
                  side: const BorderSide(color: Color(0xFFEAB308)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _programOzetiPenceresi,
                icon: const Icon(Icons.visibility_outlined),
                label: const Text(
                  'Tek Tıkla Ders Programı Çizelgesini Gör',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _anaMenuButonu({
    required String baslik,
    required String altBaslik,
    required IconData ikon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: const Color(0xFF1E293B),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFEAB308).withOpacity(0.35)),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAB308).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(ikon, color: const Color(0xFFEAB308), size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      baslik,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      altBaslik,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.72),
                      ),
                    ),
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
}

class DersProgramiDuzenlemeEkrani extends StatefulWidget {
  final List<String> gunler;
  final String baslangicGunu;
  final List<SaatDilimi> saatDilimleri;
  final List<DersHucre> hucreler;
  final List<String> ortaogretimDersleri;
  final String nobetGunu;
  final Future<void> Function(String yeniGun) onKaydet;

  const DersProgramiDuzenlemeEkrani({
    super.key,
    required this.gunler,
    required this.baslangicGunu,
    required this.saatDilimleri,
    required this.hucreler,
    required this.ortaogretimDersleri,
    required this.nobetGunu,
    required this.onKaydet,
  });

  @override
  State<DersProgramiDuzenlemeEkrani> createState() => _DersProgramiDuzenlemeEkraniState();
}

class _DersProgramiDuzenlemeEkraniState extends State<DersProgramiDuzenlemeEkrani> {
  late String _seciliGun;

  @override
  void initState() {
    super.initState();
    _yillikPlanlar = _varsayilanYillikPlanlar();
    _sinifListeleri = _varsayilanSiniflar();
    _verileriYukle();
    _seciliGun = widget.baslangicGunu;
  }

  void _saatAraligiDuzenle(SaatDilimi dilim) {
    final basCtrl = TextEditingController(text: dilim.baslangic);
    final bitCtrl = TextEditingController(text: dilim.bitis);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: Text(
          '${dilim.dersNo}. Ders Saat Aralığı',
          style: const TextStyle(color: Color(0xFFEAB308), fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: basCtrl,
              decoration: const InputDecoration(
                labelText: 'Başlangıç Saati (Örn: 08:30)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: bitCtrl,
              decoration: const InputDecoration(
                labelText: 'Bitiş Saati (Örn: 09:10)',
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
                dilim.baslangic =
                    basCtrl.text.trim().isEmpty ? dilim.baslangic : basCtrl.text.trim();
                dilim.bitis = bitCtrl.text.trim().isEmpty ? dilim.bitis : bitCtrl.text.trim();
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

  void _dersHucreDuzenle(DersHucre hucre, SaatDilimi dilim) {
    String seciliDers = widget.ortaogretimDersleri.contains(hucre.dersAdi)
        ? hucre.dersAdi
        : widget.ortaogretimDersleri.first;
    final ozelDersCtrl = TextEditingController(
      text: widget.ortaogretimDersleri.contains(hucre.dersAdi) ? '' : hucre.dersAdi,
    );
    final sinifCtrl = TextEditingController(text: hucre.sinif);
    final derslikCtrl = TextEditingController(text: hucre.derslik);
    bool ozelDersKullan =
        hucre.dersAdi.isNotEmpty && !widget.ortaogretimDersleri.contains(hucre.dersAdi);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E293B),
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
                  dropdownColor: const Color(0xFF0F172A),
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
                        ozelDersKullan = false;
                      });
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: ozelDersCtrl,
                  onChanged: (val) =>
                      setModalState(() => ozelDersKullan = val.trim().isNotEmpty),
                  decoration: const InputDecoration(
                    labelText: 'Listede Yoksa Manuel Ders Adı',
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
                          labelText: 'Sınıf/Şube (Örn: 10/G)',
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
                          final yazilanDers = ozelDersCtrl.text.trim();
                          setState(() {
                            hucre.dersAdi = ozelDersKullan && yazilanDers.isNotEmpty
                                ? yazilanDers
                                : seciliDers;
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

  Future<void> _gunuTemizle() async {
    setState(() {
      for (final h in widget.hucreler) {
        if (h.gun == _seciliGun) {
          h.dersAdi = '';
          h.sinif = '';
          h.derslik = '';
        }
      }
    });
    await widget.onKaydet(_seciliGun);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$_seciliGun ders programı temizlendi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final gunHucreleri = widget.hucreler.where((h) => h.gun == _seciliGun).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ders Programım (1-10. Saat)'),
        actions: [
          IconButton(
            tooltip: 'Seçili Günü Temizle',
            icon: const Icon(Icons.delete_sweep_outlined, color: Color(0xFFEAB308)),
            onPressed: _gunuTemizle,
          ),
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFEAB308).withOpacity(0.16),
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
            height: 54,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: widget.gunler.length,
              itemBuilder: (_, i) {
                final gun = widget.gunler[i];
                final secili = gun == _seciliGun;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(gun),
                    selected: secili,
                    selectedColor: const Color(0xFFEAB308),
                    labelStyle: TextStyle(
                      color: secili ? const Color(0xFF0F172A) : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) async {
                      setState(() => _seciliGun = gun);
                      await widget.onKaydet(gun);
                    },
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: gunHucreleri.length,
              itemBuilder: (_, index) {
                final hucre = gunHucreleri[index];
                final dilim = widget.saatDilimleri[index];
                final dolu = hucre.dersAdi.isNotEmpty;

                return Card(
                  color: const Color(0xFF1E293B),
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    onTap: () => _dersHucreDuzenle(hucre, dilim),
                    leading: CircleAvatar(
                      backgroundColor: dolu
                          ? const Color(0xFFEAB308)
                          : const Color(0xFF0F172A),
                      foregroundColor: dolu
                          ? const Color(0xFF0F172A)
                          : const Color(0xFFEAB308),
                      child: Text(
                        '${hucre.dersNo}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(
                      dolu ? hucre.dersAdi : 'Ders Seçmek İçin Dokunun',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: dolu ? Colors.white : Colors.grey,
                      ),
                    ),
                    subtitle: Text(
                      'Saat: ${dilim.etiket}'
                      '${hucre.sinif.isNotEmpty ? ' • Sınıf: ${hucre.sinif}' : ''}'
                      '${hucre.derslik.isNotEmpty ? ' • Derslik: ${hucre.derslik}' : ''}',
                    ),
                    trailing: IconButton(
                      tooltip: 'Saat Aralığını Değiştir',
                      icon: const Icon(Icons.schedule, color: Color(0xFFEAB308)),
                      onPressed: () => _saatAraligiDuzenle(dilim),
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
  String _filtreSinif = 'Tümü';

  void _yeniPlanEkle() {
    final haftaCtrl = TextEditingController();
    final tarihCtrl = TextEditingController();
    final sinifCtrl = TextEditingController(text: '10. Sınıf');
    final dersCtrl = TextEditingController(text: 'Felsefe');
    final uniteCtrl = TextEditingController();
    final kazanimCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E293B),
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
                'Yıllık Plan Kaydı Ekle',
                style: TextStyle(
                  color: Color(0xFFEAB308),
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: haftaCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Hafta No',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: tarihCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Tarih Aralığı',
                        border: OutlineInputBorder(),
                      ),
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
                      decoration: const InputDecoration(
                        labelText: 'Sınıf',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: dersCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Ders',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: uniteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Ünite / Konu',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: kazanimCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Kazanım',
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
                    if (kazanimCtrl.text.trim().isEmpty) return;
                    setState(() {
                      widget.planlar.add(
                        YillikPlanKaydi(
                          haftaNo: int.tryParse(haftaCtrl.text.trim()) ?? 1,
                          tarihAraligi: tarihCtrl.text.trim().isEmpty
                              ? 'Belirtilmedi'
                              : tarihCtrl.text.trim(),
                          sinifSeviyesi: sinifCtrl.text.trim(),
                          dersAdi: dersCtrl.text.trim(),
                          unite: uniteCtrl.text.trim().isEmpty
                              ? 'Genel Ünite'
                              : uniteCtrl.text.trim(),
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
    final siniflar = [
      'Tümü',
      ...{for (final p in widget.planlar) p.sinifSeviyesi},
    ];
    final gorunenPlanlar = _filtreSinif == 'Tümü'
        ? widget.planlar
        : widget.planlar.where((p) => p.sinifSeviyesi == _filtreSinif).toList();
    final tamamlananSayisi = gorunenPlanlar.where((p) => p.tamamlandi).length;
    final oran = gorunenPlanlar.isEmpty
        ? 0
        : ((tamamlananSayisi / gorunenPlanlar.length) * 100).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Yıllık Plan')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFEAB308),
        foregroundColor: const Color(0xFF0F172A),
        onPressed: _yeniPlanEkle,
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
                final secili = s == _filtreSinif;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(s),
                    selected: secili,
                    selectedColor: const Color(0xFFEAB308),
                    labelStyle: TextStyle(
                      color: secili ? const Color(0xFF0F172A) : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) => setState(() => _filtreSinif = s),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Tamamlanan: $tamamlananSayisi / ${gorunenPlanlar.length} (%$oran)',
                style: const TextStyle(color: Color(0xFFEAB308), fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: gorunenPlanlar.length,
              itemBuilder: (_, i) {
                final p = gorunenPlanlar[i];
                return Card(
                  color: const Color(0xFF1E293B),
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
                            Checkbox(
                              value: p.tamamlandi,
                              activeColor: const Color(0xFFEAB308),
                              checkColor: const Color(0xFF0F172A),
                              onChanged: (v) async {
                                setState(() => p.tamamlandi = v ?? false);
                                await widget.onKaydet();
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 20),
                              onPressed: () async {
                                setState(() => widget.planlar.remove(p));
                                await widget.onKaydet();
                              },
                            ),
                          ],
                        ),
                        Text(
                          p.tarihAraligi,
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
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
      backgroundColor: const Color(0xFF1E293B),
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
              'Yeni Sınıf Listesi Ekle',
              style: TextStyle(
                color: Color(0xFFEAB308),
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: subeCtrl,
              decoration: const InputDecoration(
                labelText: 'Şube (Örn: 10/G)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: derslikCtrl,
              decoration: const InputDecoration(
                labelText: 'Derslik (Örn: Z-04)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: ogrenciCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Öğrenciler (Her satıra bir öğrenci)',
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

  void _ogrenciEkleModal(SinifKaydi sinif) {
    final ogrCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: Text(
          '${sinif.subeAdi} - Öğrenci Ekle',
          style: const TextStyle(color: Color(0xFFEAB308), fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: ogrCtrl,
          decoration: const InputDecoration(
            labelText: 'No - Ad Soyad',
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
              if (ogrCtrl.text.trim().isNotEmpty) {
                setState(() => sinif.ogrenciler.add(ogrCtrl.text.trim()));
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
            color: const Color(0xFF1E293B),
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
                    tooltip: 'Öğrenci Ekle',
                    icon: const Icon(Icons.person_add_alt_1, color: Color(0xFFEAB308)),
                    onPressed: () => _ogrenciEkleModal(s),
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
