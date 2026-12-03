import 'package:flutter/material.dart';

void main() => runApp(const OnsApp());

const gold = Color(0xFFD5B36A);
const dark = Color(0xFF101019);

class OnsApp extends StatelessWidget {
  const OnsApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ONS Royal Universe',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: dark,
        colorScheme: ColorScheme.fromSeed(seedColor: gold, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selected = 0;
  final rooms = const ['الصالون الملكي', 'ليالي أُنس', 'مجلس الأصدقاء', 'سهرات النجوم'];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: dark,
        title: const Text('👑 ONS | أُنس', style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: IndexedStack(
        index: selected,
        children: [
          ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const Text('عالمك الملكي يبدأ هنا', textAlign: TextAlign.right, style: TextStyle(fontSize: 24, color: gold, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              const Text('غرف المجتمع', textAlign: TextAlign.right, style: TextStyle(fontSize: 18)),
              const SizedBox(height: 12),
              ...rooms.asMap().entries.map((entry) => Card(
                color: const Color(0xFF211D2B),
                child: ListTile(
                  leading: const CircleAvatar(backgroundColor: gold, child: Icon(Icons.mic, color: dark)),
                  title: Text(entry.value, textAlign: TextAlign.right),
                  subtitle: const Text('غرفة تجريبية • الصوت المباشر غير مفعّل', textAlign: TextAlign.right),
                  trailing: const Icon(Icons.chevron_right, color: gold),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => RoomScreen(name: entry.value),
                  )),
                ),
              )),
            ],
          ),
          const Center(child: Text('🎁 الهدايا — قريبًا', style: TextStyle(fontSize: 22, color: gold))),
          const Center(child: Text('🎮 الألعاب — قريبًا', style: TextStyle(fontSize: 22, color: gold))),
          const Center(child: Text('👤 الملف الشخصي — قريبًا', style: TextStyle(fontSize: 22, color: gold))),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (value) => setState(() => selected = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.card_giftcard), label: 'الهدايا'),
          NavigationDestination(icon: Icon(Icons.sports_esports), label: 'الألعاب'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'حسابي'),
        ],
      ),
    );
  }
}

class RoomScreen extends StatefulWidget {
  final String name;
  const RoomScreen({required this.name, super.key});
  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  int micCount = 12;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.name, style: const TextStyle(color: gold)), actions: [PopupMenuButton<int>(tooltip: 'إعدادات مالك الغرفة', icon: const Icon(Icons.settings), onSelected: (value) => setState(() => micCount = value), itemBuilder: (_) => [4, 6, 8, 12].map((n) => PopupMenuItem(value: n, child: Text('$n مايكات'))).toList())]),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Text('$micCount مقاعد صوتية', style: const TextStyle(fontSize: 20, color: gold)),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(18),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4, mainAxisSpacing: 20, crossAxisSpacing: 12,
              ),
              itemCount: micCount,
              itemBuilder: (context, index) => Column(
                children: [
                  const CircleAvatar(radius: 26, backgroundColor: Color(0xFF332B3C), child: Icon(Icons.mic_off, color: gold)),
                  const SizedBox(height: 5),
                  Text('مقعد ${index + 1}', style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text('نسخة واجهة أولية — لا يوجد اتصال صوتي حقيقي بعد', textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}
