import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const gold = Color(0xFFD6B15E);
const ink = Color(0xFF101010);
const panel = Color(0xFF1B1B1B);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const url = String.fromEnvironment('SUPABASE_URL');
  const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  if (url.isNotEmpty && anonKey.isNotEmpty) {
    await Supabase.initialize(url: url, anonKey: anonKey);
  }
  runApp(const ProcessionApp());
}

bool get backendConfigured {
  const url = String.fromEnvironment('SUPABASE_URL');
  const key = String.fromEnvironment('SUPABASE_ANON_KEY');
  return url.isNotEmpty && key.isNotEmpty;
}

class ProcessionApp extends StatelessWidget {
  const ProcessionApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'موكب الشهيد محمد العسكري',
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: ink,
          colorScheme: ColorScheme.fromSeed(
            seedColor: gold,
            brightness: Brightness.dark,
            surface: panel,
          ),
          useMaterial3: true,
        ),
        home: const HomePage(),
      );
}

class AppSection {
  const AppSection(this.title, this.subtitle, this.icon, this.table);
  final String title;
  final String subtitle;
  final IconData icon;
  final String table;
}

const sections = <AppSection>[
  AppSection('القسم الإعلامي', 'الأخبار والتغطيات والإعلانات', Icons.campaign_outlined, 'news'),
  AppSection('المجالس الحسينية', 'مواعيد المجالس والمحاضرات', Icons.mosque_outlined, 'majalis'),
  AppSection('المجالس المركزية', 'الفعاليات والمناسبات المركزية', Icons.event_note_outlined, 'majalis'),
  AppSection('الصور الميدانية', 'توثيق نشاطات وخدمة الموكب', Icons.photo_camera_back_outlined, 'media_items'),
  AppSection('المكتبة الصورية', 'أرشيف صور الموكب', Icons.photo_library_outlined, 'library_items'),
  AppSection('أقسام الموكب', 'التعريف بالإدارة والخدمات واللجان', Icons.groups_outlined, 'procession_sections'),
];

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<List<Map<String, dynamic>>> _latestNews() async {
    if (!backendConfigured) return [];
    final rows = await Supabase.instance.client
        .from('news')
        .select('id,title,body,created_at')
        .eq('published', true)
        .order('published_at', ascending: false)
        .limit(3);
    return List<Map<String, dynamic>>.from(rows);
  }

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: ink,
            centerTitle: true,
            title: const Text('موكب الشهيد محمد العسكري',
                style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 17)),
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
          body: RefreshIndicator(
            onRefresh: () async { await _latestNews(); },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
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
                        Text('بِسْمِ اللهِ الرَّحْمٰنِ الرَّحِيم', style: TextStyle(color: gold, fontSize: 14)),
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
                          color: panel,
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
                                  Text(item.title, textAlign: TextAlign.center,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                  const SizedBox(height: 6),
                                  Text(item.subtitle, textAlign: TextAlign.center,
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
                if (backendConfigured)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      child: FutureBuilder<List<Map<String, dynamic>>>(
                        future: _latestNews(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator(color: gold));
                          }
                          if (snapshot.hasError) {
                            return Text('تعذر تحميل الأخبار: ${snapshot.error}',
                                style: const TextStyle(color: Colors.white70));
                          }
                          final rows = snapshot.data ?? [];
                          if (rows.isEmpty) return const SizedBox.shrink();
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('آخر الأخبار', style: TextStyle(color: gold, fontSize: 19, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 10),
                              ...rows.map((row) => Card(
                                color: panel,
                                child: ListTile(
                                  title: Text(row['title']?.toString() ?? ''),
                                  subtitle: Text(row['body']?.toString() ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
                                ),
                              )),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                if (!backendConfigured)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(18),
                      child: Text('سيتم تفعيل المحتوى المباشر بعد ربط خادم التطبيق المستقل.',
                          textAlign: TextAlign.center, style: TextStyle(color: Colors.white54)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
}

class SectionPage extends StatelessWidget {
  const SectionPage({super.key, required this.section});
  final AppSection section;

  Future<List<Map<String, dynamic>>> _load() async {
    if (!backendConfigured) return [];
    var query = Supabase.instance.client.from(section.table).select('*').eq('published', true);
    if (section.table == 'procession_sections') {
      final rows = await Supabase.instance.client.from(section.table).select('*')
          .eq('is_visible', true).order('sort_order');
      return List<Map<String, dynamic>>.from(rows);
    }
    final orderColumn = section.table == 'majalis' ? 'event_date' : 'created_at';
    final rows = await query.order(orderColumn, ascending: false).limit(100);
    return List<Map<String, dynamic>>.from(rows);
  }

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: Text(section.title)),
          body: !backendConfigured
              ? const _BackendNotice()
              : FutureBuilder<List<Map<String, dynamic>>>(
                  future: _load(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: gold));
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('تعذر تحميل البيانات. تحقق من اتصال الخادم وصلاحيات قاعدة البيانات.\n${snapshot.error}',
                          textAlign: TextAlign.center));
                    }
                    final rows = snapshot.data ?? [];
                    if (rows.isEmpty) {
                      return const Center(child: Text('لا توجد منشورات متاحة في هذا القسم حالياً.',
                          style: TextStyle(color: Colors.white70)));
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: rows.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = rows[index];
                        final title = item['title']?.toString() ?? '';
                        final description = (item['body'] ?? item['description'] ?? '').toString();
                        final location = item['location']?.toString() ?? '';
                        return Card(
                          color: panel,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(title, style: const TextStyle(color: gold, fontSize: 17, fontWeight: FontWeight.bold)),
                                if (description.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(description, style: const TextStyle(height: 1.7, color: Colors.white70)),
                                ],
                                if (location.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text('المكان: $location', style: const TextStyle(color: Colors.white54)),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      );
}

class _BackendNotice extends StatelessWidget {
  const _BackendNotice();
  @override
  Widget build(BuildContext context) => const Center(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: Text('هذا القسم سيعرض محتوى قاعدة بيانات الموكب بعد إعداد اتصال الخادم.',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, height: 1.8)),
        ),
      );
}
