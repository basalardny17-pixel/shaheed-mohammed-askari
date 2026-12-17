import 'package:flutter/material.dart';

void main() => runApp(const ProcessionApp());

const gold = Color(0xFFD6B15E);
const ink = Color(0xFF101010);

class ProcessionApp extends StatelessWidget {
  const ProcessionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'موكب الشهيد محمد العسكري',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: ink,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          brightness: Brightness.dark,
          surface: const Color(0xFF1B1B1B),
        ),
        fontFamily: 'Arial',
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const sections = <_Section>[
    _Section('القسم الإعلامي', 'الأخبار والتغطيات والإعلانات', Icons.campaign_outlined),
    _Section('المجالس الحسينية', 'مواعيد المجالس والمحاضرات', Icons.mosque_outlined),
    _Section('المجالس المركزية', 'الفعاليات والمناسبات المركزية', Icons.event_note_outlined),
    _Section('الصور الميدانية', 'توثيق نشاطات وخدمة الموكب', Icons.photo_camera_back_outlined),
    _Section('المكتبة الصورية', 'أرشيف صور الموكب', Icons.photo_library_outlined),
    _Section('أقسام الموكب', 'التعريف بالإدارة والخدمات واللجان', Icons.groups_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: ink,
          centerTitle: true,
          title: const Text('موكب الشهيد محمد العسكري',
              style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 18)),
          actions: [
            IconButton(
              tooltip: 'حول التطبيق',
              onPressed: () => showAboutDialog(
                context: context,
                applicationName: 'موكب الشهيد محمد العسكري',
                applicationVersion: '1.0.0',
                children: const [Text('المنصة الرسمية لأخبار ونشاطات وأرشيف الموكب.')],
              ),
              icon: const Icon(Icons.info_outline, color: gold),
            ),
          ],
        ),
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF292319), Color(0xFF171717)],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  border: Border.all(color: gold.withOpacity(.55)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('بِسْمِ اللهِ الرَّحْمٰنِ الرَّحِيم',
                        style: TextStyle(color: gold, fontSize: 14)),
                    SizedBox(height: 14),
                    Text('موكب الشهيد محمد العسكري',
                        style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, height: 1.5)),
                    SizedBox(height: 8),
                    Text('منصة الموكب الرسمية للتواصل والإعلام وتوثيق المجالس والفعاليات.',
                        style: TextStyle(color: Colors.white70, height: 1.7)),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(18, 0, 18, 12),
                child: Text('أقسام التطبيق',
                    style: TextStyle(color: gold, fontSize: 19, fontWeight: FontWeight.bold)),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = sections[index];
                    return Card(
                      color: const Color(0xFF1B1B1B),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: gold.withOpacity(.28)),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => SectionPage(section: item),
                        )),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(item.icon, color: gold, size: 34),
                              const SizedBox(height: 12),
                              Text(item.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                              const SizedBox(height: 6),
                              Text(item.subtitle,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Colors.white60, fontSize: 11, height: 1.5)),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                  childCount: sections.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.05,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionPage extends StatelessWidget {
  const SectionPage({super.key, required this.section});
  final _Section section;

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: Text(section.title)),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(section.icon, color: gold, size: 56),
                  const SizedBox(height: 18),
                  Text(section.title,
                      style: const TextStyle(color: gold, fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  const Text(
                    'هذا القسم جاهز للربط بلوحة الإدارة وإضافة الأخبار والصور والمحتوى.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, height: 1.8),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _Section {
  const _Section(this.title, this.subtitle, this.icon);
  final String title;
  final String subtitle;
  final IconData icon;
}
