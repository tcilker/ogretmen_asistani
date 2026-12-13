import 'package:flutter/material.dart';

void main() {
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
      home: const AnaIskelet(),
    );
  }
}

class DersSaati {
  final int saatNo;
  final String saatAraligi;
  final String gun;
  String dersAdi;
  String sinif;
  String derslik;

  DersSaati({
    required this.saatNo,
    required this.saatAraligi,
    required this.gun,
    this.dersAdi = '',
    this.sinif = '',
    this.derslik = '',
  });
}

class YillikPlanHafta {
  final int haftaNo;
  final String tarihAraligi;
  final String sinifSeviyesi;
  final String dersAdi;
  String unite;
  String kazanim;
  bool tamamlandi;

  YillikPlanHafta({
    required this.haftaNo,
    required this.tarihAraligi,
    required this.sinifSeviyesi,
    required this.dersAdi,
    required this.unite,
    required this.kazanim,
    this.tamamlandi = false,
  });
}

class AnaIskelet extends StatefulWidget {
  const AnaIskelet({super.key});

  @override
  State<AnaIskelet> createState() => _AnaIskeletState();
}

class _AnaIskeletState extends State<AnaIskelet> {
  int _seciliSekme = 0;
  final String _nobetGunu = 'Cuma';
  String _seciliGun = 'Pazartesi';

  final List<String> _gunler = [
    'Pazartesi',
    'Salı',
    'Çarşamba',
    'Perşembe',
    'Cuma'
  ];

  final List<DersSaati> _dersProgrami = [
    DersSaati(saatNo: 1, saatAraligi: '08:30 - 09:10', gun: 'Pazartesi', dersAdi: 'Felsefe', sinif: '10/G', derslik: 'Z-04'),
    DersSaati(saatNo: 2, saatAraligi: '09:20 - 10:00', gun: 'Pazartesi', dersAdi: 'Felsefe', sinif: '10/G', derslik: 'Z-04'),
    DersSaati(saatNo: 3, saatAraligi: '10:10 - 10:50', gun: 'Pazartesi', dersAdi: 'Düşünme Eğitimi', sinif: '9/A', derslik: '102'),
    DersSaati(saatNo: 4, saatAraligi: '11:00 - 11:40', gun: 'Pazartesi'),
    DersSaati(saatNo: 5, saatAraligi: '11:50 - 12:30', gun: 'Pazartesi', dersAdi: 'Felsefe', sinif: '11/B', derslik: '205'),
  ];

  final List<YillikPlanHafta> _yillikPlanlar = [
    YillikPlanHafta(
      haftaNo: 14,
      tarihAraligi: '14 - 18 Aralık',
      sinifSeviyesi: '10. Sınıf',
      dersAdi: 'Felsefe',
      unite: '3. Ünite: Felsefenin Temel Konuları ve Problemleri',
      kazanim: 'Din felsefesinin temel kavramlarını ve akıl-inanç ilişkisini sorgular.',
      tamamlandi: true,
    ),
    YillikPlanHafta(
      haftaNo: 15,
      tarihAraligi: '21 - 25 Aralık',
      sinifSeviyesi: '10. Sınıf',
      dersAdi: 'Felsefe',
      unite: '3. Ünite: Felsefenin Temel Konuları ve Problemleri',
      kazanim: 'Tanrının varlığına ilişkin felsefi yaklaşımları (teizm, deizm, ateizm) karşılaştırır.',
    ),
    YillikPlanHafta(
      haftaNo: 14,
      tarihAraligi: '14 - 18 Aralık',
      sinifSeviyesi: '9. Sınıf',
      dersAdi: 'Düşünme Eğitimi',
      unite: '2. Ünite: Akıl Yürütme ve Argümantasyon',
      kazanim: 'Tümdengelim, tümevarım ve analoji yöntemlerini günlük yaşam örnekleriyle ayırt eder.',
    ),
  ];

  final Map<String, String> _gunlukNotlar = {};

  void _dersDuzenleModal(DersSaati ders) {
    final dersCtrl = TextEditingController(text: ders.dersAdi);
    final sinifCtrl = TextEditingController(text: ders.sinif);
    final derslikCtrl = TextEditingController(text: ders.derslik);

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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${ders.gun} • ${ders.saatNo}. Ders (${ders.saatAraligi})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFFEAB308),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: dersCtrl,
              decoration: const InputDecoration(
                labelText: 'Ders Adı (Örn: Felsefe)',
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
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEAB308),
                  foregroundColor: const Color(0xFF0F172A),
                ),
                onPressed: () {
                  setState(() {
                    ders.dersAdi = dersCtrl.text.trim();
                    ders.sinif = sinifCtrl.text.trim();
                    ders.derslik = derslikCtrl.text.trim();
                  });
                  Navigator.pop(ctx);
                },
                child: const Text('Kaydet', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sayfalar = [
      _anaSayfaGorunumu(),
      _dersProgramiGorunumu(),
      _yillikPlanGorunumu(),
      _gunlukPlanGorunumu(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Akademik Asistan',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFEAB308).withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFEAB308)),
            ),
            child: Text(
              'Nöbet: $_nobetGunu',
              style: const TextStyle(
                color: Color(0xFFEAB308),
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(child: sayfalar[_seciliSekme]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF1E293B),
        indicatorColor: const Color(0xFFEAB308).withOpacity(0.25),
        selectedIndex: _seciliSekme,
        onDestinationSelected: (index) => setState(() => _seciliSekme = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard, color: Color(0xFFEAB308)), label: 'Ana Sayfa'),
          NavigationDestination(icon: Icon(Icons.calendar_view_week_outlined), selectedIcon: Icon(Icons.calendar_view_week, color: Color(0xFFEAB308)), label: 'Program'),
          NavigationDestination(icon: Icon(Icons.list_alt_outlined), selectedIcon: Icon(Icons.list_alt, color: Color(0xFFEAB308)), label: 'Yıllık Plan'),
          NavigationDestination(icon: Icon(Icons.today_outlined), selectedIcon: Icon(Icons.today, color: Color(0xFFEAB308)), label: 'Günlük Plan'),
        ],
      ),
    );
  }

  Widget _anaSayfaGorunumu() {
    final bugunDersler = _dersProgrami.where((d) => d.gun == _seciliGun && d.dersAdi.isNotEmpty).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1E3A8A), Color(0xFF0F172A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFEAB308).withOpacity(0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('AKTİF DERS DURUMU', style: TextStyle(color: Color(0xFFEAB308), fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('10/G • Felsefe', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 4),
              Text('1. Ders (08:30 - 09:10) • Derslik: Z-04', style: TextStyle(color: Colors.white.withOpacity(0.8))),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text('Bugünkü Derslerim (${bugunDersler.length} Saat)', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        ...bugunDersler.map((d) => Card(
              color: const Color(0xFF1E293B),
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFEAB308),
                  foregroundColor: const Color(0xFF0F172A),
                  child: Text('${d.saatNo}', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                title: Text('${d.sinif} - ${d.dersAdi}', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${d.saatAraligi} • Derslik: ${d.derslik}'),
              ),
            )),
      ],
    );
  }

  Widget _dersProgramiGorunumu() {
    final gunDersleri = _dersProgrami.where((d) => d.gun == _seciliGun).toList();
    return Column(
      children: [
        SizedBox(
          height: 52,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: _gunler.length,
            itemBuilder: (ctx, i) {
              final gun = _gunler[i];
              final secili = gun == _seciliGun;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(gun),
                  selected: secili,
                  selectedColor: const Color(0xFFEAB308),
                  labelStyle: TextStyle(color: secili ? const Color(0xFF0F172A) : Colors.white, fontWeight: FontWeight.bold),
                  onSelected: (_) => setState(() => _seciliGun = gun),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: gunDersleri.length,
            itemBuilder: (ctx, i) {
              final d = gunDersleri[i];
              final bos = d.dersAdi.isEmpty;
              return Card(
                color: bos ? const Color(0xFF1E293B).withOpacity(0.5) : const Color(0xFF1E293B),
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  onTap: () => _dersDuzenleModal(d),
                  leading: Text('${d.saatNo}. Ders', style: const TextStyle(color: Color(0xFFEAB308), fontWeight: FontWeight.bold)),
                  title: Text(bos ? 'Boş Ders (Eklemek için dokunun)' : '${d.sinif} • ${d.dersAdi}',
                      style: TextStyle(color: bos ? Colors.grey : Colors.white, fontWeight: FontWeight.w600)),
                  subtitle: Text(d.saatAraligi),
                  trailing: const Icon(Icons.edit_outlined, size: 20),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _yillikPlanGorunumu() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _yillikPlanlar.length,
      itemBuilder: (ctx, i) {
        final plan = _yillikPlanlar[i];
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
                    Text('${plan.sinifSeviyesi} ${plan.dersAdi} • ${plan.haftaNo}. Hafta',
                        style: const TextStyle(color: Color(0xFFEAB308), fontWeight: FontWeight.bold)),
                    Checkbox(
                      value: plan.tamamlandi,
                      activeColor: const Color(0xFFEAB308),
                      checkColor: const Color(0xFF0F172A),
                      onChanged: (val) => setState(() => plan.tamamlandi = val ?? false),
                    ),
                  ],
                ),
                Text(plan.tarihAraligi, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 6),
                Text(plan.unite, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(plan.kazanim, style: TextStyle(color: Colors.white.withOpacity(0.85))),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _gunlukPlanGorunumu() {
    final aktifDersler = _dersProgrami.where((d) => d.gun == _seciliGun && d.dersAdi.isNotEmpty).toList();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: aktifDersler.length,
      itemBuilder: (ctx, i) {
        final ders = aktifDersler[i];
        final eslesenPlan = _yillikPlanlar.firstWhere(
          (p) => p.dersAdi == ders.dersAdi,
          orElse: () => YillikPlanHafta(
            haftaNo: 14,
            tarihAraligi: '14 - 18 Aralık',
            sinifSeviyesi: ders.sinif,
            dersAdi: ders.dersAdi,
            unite: 'Genel Ünite',
            kazanim: 'İlgili haftanın kazanımı tanımlanmadı.',
          ),
        );
        final anahtar = '${ders.gun}_${ders.saatNo}';

        return Card(
          color: const Color(0xFF1E293B),
          margin: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${ders.saatNo}. Ders (${ders.saatAraligi}) • ${ders.sinif} - ${ders.dersAdi}',
                    style: const TextStyle(color: Color(0xFFEAB308), fontWeight: FontWeight.bold, fontSize: 15)),
                const Divider(height: 20),
                Text('Kazanım: ${eslesenPlan.kazanim}', style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: _gunlukNotlar[anahtar] ?? '',
                  onChanged: (val) => _gunlukNotlar[anahtar] = val,
                  decoration: const InputDecoration(
                    labelText: 'Sınıf İçi Not / Kaldığım Sayfa / Ödev',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
