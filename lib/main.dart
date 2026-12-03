import 'package:zego_uikit_prebuilt_live_audio_room/zego_uikit_prebuilt_live_audio_room.dart';
import 'config/zego_config.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  final rooms = ['الصالون الملكي', 'ليالي أُنس', 'مجلس الأصدقاء', 'سهرات النجوم'];
  final Set<String> ownedRooms = {};
  @override
  void initState() { super.initState(); _loadRooms(); }
  Future<void> _loadRooms() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() { for (final name in prefs.getStringList('owned_rooms') ?? <String>[]) { ownedRooms.add(name); if (!rooms.contains(name)) rooms.add(name); } });
  }
  Future<void> _createRoom() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(title: const Text('إنشاء غرفتي'), content: TextField(controller: controller, maxLength: 35, decoration: const InputDecoration(hintText: 'اسم الغرفة')), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')), FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('إنشاء'))]));
    controller.dispose();
    if (name == null || name.isEmpty || rooms.contains(name)) return;
    final prefs = await SharedPreferences.getInstance();
    ownedRooms.add(name);
    await prefs.setStringList('owned_rooms', ownedRooms.toList());
    if (!mounted) return;
    setState(() => rooms.add(name));
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: dark,
        title: const Text('👑 ONS | أُنس', style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      floatingActionButton: selected == 0 ? FloatingActionButton.extended(onPressed: _createRoom, icon: const Icon(Icons.add), label: const Text('إنشاء غرفة')) : null,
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
                    builder: (_) => RoomScreen(name: entry.value, isOwner: ownedRooms.contains(entry.value)),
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
  final bool isOwner;
  const RoomScreen({required this.name, required this.isOwner, super.key});
  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  int micCount = 12;
  String get roomId {
    var hash = 2166136261;
    for (final unit in widget.name.codeUnits) {
      hash = ((hash ^ unit) * 16777619) & 0xffffffff;
    }
    return 'ons_${hash.toRadixString(16)}';
  }
  Future<void> _joinVoice() async {
    final prefs = await SharedPreferences.getInstance();
    var userId = prefs.getString('zego_test_user_id');
    if (userId == null || userId.isEmpty) {
      userId = 'ons_${DateTime.now().microsecondsSinceEpoch}';
      await prefs.setString('zego_test_user_id', userId);
    }
    if (!mounted) return;
    final tokenController = TextEditingController();
    final token = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تجربة الصوت المباشر'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('انسخ User ID ده واستخدمه عند إنشاء Token تجريبي من ZEGOCLOUD. الرمز لازم يكون لنفس المستخدم.'),
            const SizedBox(height: 10),
            const Text('User ID', style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
            SelectableText(userId!, style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 10),
            Text('Room ID: $roomId', style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 12),
            const Text('لا تدخل AppSign أو ServerSecret هنا.'),
            TextField(controller: tokenController, decoration: const InputDecoration(labelText: 'Temporary Token'), maxLines: 2),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(ctx, tokenController.text.trim()), child: const Text('دخول')),
        ],
      ),
    );
    if (token == null || token.isEmpty || !mounted) return;
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => Scaffold(
      appBar: AppBar(title: Text(widget.name)),
      body: SafeArea(child: ZegoUIKitPrebuiltLiveAudioRoom(
        appID: ZegoConfig.appId,
        token: token,
        userID: userId!,
        userName: 'ONS User',
        roomID: roomId,
        config: widget.isOwner
            ? ZegoUIKitPrebuiltLiveAudioRoomConfig.host()
            : ZegoUIKitPrebuiltLiveAudioRoomConfig.audience(),
      )),
    )));
  }
  @override
  void initState() { super.initState(); _loadMicCount(); }
  Future<void> _loadMicCount() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => micCount = prefs.getInt('mic_count_\${widget.name}') ?? 12);
  }
  Future<void> _changeMicCount(int count) async {
    if (!widget.isOwner) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('mic_count_\${widget.name}', count);
    if (mounted) setState(() => micCount = count);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.name, style: const TextStyle(color: gold)), actions: [if (widget.isOwner) PopupMenuButton<int>(tooltip: 'عدد المايكات', icon: const Icon(Icons.settings), onSelected: _changeMicCount, itemBuilder: (_) => [4, 6, 8, 12].map((n) => PopupMenuItem(value: n, child: Text('$n مايكات'))).toList())]),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Text('$micCount مقاعد صوتية', style: const TextStyle(fontSize: 20, color: gold)),
          const SizedBox(height: 8),
          Text(widget.isOwner ? 'أنت مالك هذه الغرفة على هذا الجهاز' : 'غرفة عرض — إعدادات المالك غير متاحة', style: const TextStyle(fontSize: 12)),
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
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              Text('معرّف الغرفة: $roomId', style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 8),
              FilledButton.icon(onPressed: _joinVoice, icon: const Icon(Icons.headset_mic), label: const Text('تجربة الصوت برمز مؤقت')),
              const SizedBox(height: 8),
              const Text('نسخة اختبار: الاتصال يحتاج Token صالحًا، ولا توجد مصادقة إنتاجية بعد.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
            ]),
          ),
        ],
      ),
    );
  }
}
