import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'ons_room_invite.dart';
import 'ons_room_local_chat.dart';
import 'ons_royal_admin_preview.dart';
import 'ons_royal_gifts.dart';
import 'ons_royal_room_chrome.dart';
import 'ons_royal_trend.dart';
import 'ons_account_id.dart';
import 'ons_vip_ids_screen.dart';
import 'ons_connected_voice_room.dart';
import 'ons_voice_configuration.dart';
import 'ons_voice_gateway.dart';
import 'ons_visual_previews.dart';
import 'royal_theme.dart';

import 'dart:math';

import 'ons_emoji_catalogue.dart';
import 'ons_family_screen.dart';
import 'ons_couples_screen.dart';
import 'sender_appearance_preview.dart';
import 'ons_appearance_screen.dart';
import 'ons_store_screen.dart';
import 'ons_detailed_profile_screen.dart';
import 'ons_room_profile_card.dart';
import 'ons_royal_entrance_screen.dart';
import 'ons_noble_screen.dart';
import 'ons_profile_visitors_screen.dart';

import 'package:zego_uikit_prebuilt_live_audio_room/zego_uikit_prebuilt_live_audio_room.dart';

import 'config/zego_config.dart';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final voice = OnsVoiceConfiguration.fromDefines()?.gateway();
    runApp(
      OnsApp(voice: voice, voiceSetupFailed: voice == null && !kDebugMode),
    );
  } on OnsVoiceError {
    runApp(const OnsApp(voiceSetupFailed: true));
  }
}

const gold = RoyalTheme.goldLight;
const dark = RoyalTheme.bgDark;
const panel = Color(0xFF1C1030);
const violet = RoyalTheme.purpleGlow;

class OnsApp extends StatelessWidget {
  const OnsApp({this.voice, this.voiceSetupFailed = false, super.key});

  final OnsVoiceGateway? voice;
  final bool voiceSetupFailed;
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ONS Royal Universe',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: dark,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: dark,
          centerTitle: true,
        ),
        cardTheme: CardThemeData(
          color: panel,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: violet.withValues(alpha: 0.45)),
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF171020),
          indicatorColor: violet.withValues(alpha: 0.38),
          height: 62,
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 11),
          ),
        ),
      ),
      home: HomeScreen(voice: voice, voiceSetupFailed: voiceSetupFailed),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({this.voice, this.voiceSetupFailed = false, super.key});

  final OnsVoiceGateway? voice;
  final bool voiceSetupFailed;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selected = 0;
  Future<OnsAccountId>? _displayIdRequest;
  final rooms = [
    'الصالون الملكي',
    'ليالي أُنس',
    'مجلس الأصدقاء',
    'سهرات النجوم',
  ];
  final Map<String, String> ownedRooms = {};
  final Map<String, int> roomThemes = {};
  static const sampleTrend = <String, (int, int)>{
    'الصالون الملكي': (84, 56000),
    'ليالي أُنس': (38, 16500),
    'مجلس الأصدقاء': (24, 8500),
    'سهرات النجوم': (18, 11000),
  };
  bool roomsReady = false;
  bool creatingRoom = false;
  String get _roomPreferencesKey =>
      widget.voice == null ? 'owned_room_ids' : 'owned_online_room_ids';

  @override
  void initState() {
    super.initState();
    if (widget.voice != null || widget.voiceSetupFailed) rooms.clear();
    _loadRooms();
  }

  Future<void> _loadRooms() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = <String, String>{
      if (widget.voice == null && !widget.voiceSetupFailed)
        for (final name in prefs.getStringList('owned_rooms') ?? <String>[])
          name: OnsRoomInvite.legacyRoomId(name),
    };
    final encoded = widget.voiceSetupFailed
        ? null
        : prefs.getString(_roomPreferencesKey);
    if (encoded != null) {
      try {
        final data = jsonDecode(encoded);
        if (data is Map<String, dynamic>) {
          for (final entry in data.entries) {
            final id = entry.value;
            if (id is String && OnsRoomInvite.parse(id) == id) {
              saved[entry.key] = id;
            }
          }
        }
      } on FormatException {
        // Keep legacy rooms usable if restored preferences are damaged.
      }
    }
    if (!mounted) return;
    setState(() {
      ownedRooms.addAll(saved);
      for (final id in saved.values) {
        roomThemes[id] = OnsRoyalPalettes.normalize(
          prefs.getInt(OnsRoyalPalettes.keyFor(id)) ?? 0,
        );
      }
      rooms.addAll(saved.keys.where((name) => !rooms.contains(name)));
      roomsReady = true;
    });
  }

  Future<void> _openRoom({
    required String name,
    required String id,
    required bool isOwner,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RoomScreen(
          name: name,
          roomId: id,
          isOwner: isOwner,
          voice: widget.voice,
          voiceSetupFailed: widget.voiceSetupFailed,
        ),
      ),
    );
    if (!isOwner || !mounted) return;
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(
        () => roomThemes[id] = OnsRoyalPalettes.normalize(
          prefs.getInt(OnsRoyalPalettes.keyFor(id)) ?? 0,
        ),
      );
    }
  }

  Future<void> _createRoom() async {
    if (!roomsReady || creatingRoom || widget.voiceSetupFailed) return;
    String roomName = '';
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إنشاء غرفتي'),
        content: TextField(
          autofocus: true,
          maxLength: 35,
          onChanged: (value) => roomName = value,
          decoration: const InputDecoration(hintText: 'اسم الغرفة'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(roomName.trim()),
            child: const Text('إنشاء'),
          ),
        ],
      ),
    );
    if (!mounted || name == null || name.isEmpty) return;
    if (rooms.contains(name)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الاسم مستخدم هنا بالفعل. جرّب اسمًا آخر.'),
        ),
      );
      return;
    }
    setState(() => creatingRoom = true);
    try {
      final gateway = widget.voice;
      final room = gateway == null
          ? OnsRemoteRoom(OnsRoomInvite.generate(), name)
          : await gateway.createRoom(name);
      final prefs = await SharedPreferences.getInstance();
      final updated = {...ownedRooms, room.name: room.id};
      final saved = await prefs.setString(
        _roomPreferencesKey,
        jsonEncode(updated),
      );
      if (!mounted) return;
      setState(() {
        ownedRooms[room.name] = room.id;
        if (!rooms.contains(room.name)) rooms.add(room.name);
      });
      if (!saved) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'المجلس جاهز، لكن لم يُحفظ على الجهاز. احتفظ برمز دعوته.',
            ),
          ),
        );
      }
      _openRoom(name: room.name, id: room.id, isOwner: true);
    } catch (error) {
      if (mounted) _voiceProblem(context, error);
    } finally {
      if (mounted) setState(() => creatingRoom = false);
    }
  }

  Future<void> _joinByCode() async {
    String input = '';
    final id = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, update) {
          final parsed = OnsRoomInvite.parse(input);
          return AlertDialog(
            title: const Text('دخول مجلس بدعوة'),
            content: TextField(
              autofocus: true,
              textDirection: TextDirection.ltr,
              autocorrect: false,
              enableSuggestions: false,
              onChanged: (value) => update(() => input = value),
              onSubmitted: (_) {
                if (parsed != null) Navigator.of(dialogContext).pop(parsed);
              },
              decoration: const InputDecoration(
                labelText: 'رمز المجلس',
                hintText: 'ONS-…',
                helperText: 'الصق الرمز الذي أرسله لك صاحب المجلس.',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: parsed == null
                    ? null
                    : () => Navigator.of(dialogContext).pop(parsed),
                child: const Text('دخول كضيف'),
              ),
            ],
          );
        },
      ),
    );
    if (!mounted || id == null) return;
    _openRoom(name: 'مجلس بالدعوة', id: id, isOwner: false);
  }

  Widget _header(String title, String subtitle) => Padding(
    padding: const EdgeInsets.only(bottom: 14, top: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          title,
          textAlign: TextAlign.right,
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: gold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          textAlign: TextAlign.right,
          style: const TextStyle(color: Colors.white60),
        ),
      ],
    ),
  );

  Widget _roomsPage() => ListView(
    padding: const EdgeInsets.fromLTRB(14, 10, 14, 90),
    children: [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF381163), Color(0xFF1B0733)],
          ),
          border: Border.all(color: gold.withValues(alpha: 0.7)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFFFE082),
                    Color(0xFFFFB300),
                    Color(0xFF8C5800),
                  ],
                ),
              ),
              child: const Icon(Icons.person, color: Color(0xFF1A082E)),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ضيف أُنس',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'حساب تجريبي',
                    style: TextStyle(color: gold, fontSize: 11),
                  ),
                ],
              ),
            ),
            const Icon(Icons.diamond_outlined, color: Color(0xFFE040FB)),
            const SizedBox(width: 5),
            const Text(
              'الرصيد غير متاح',
              style: TextStyle(fontSize: 11, color: gold),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF381163), Color(0xFF1B0733)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: gold.withValues(alpha: 0.7)),
          boxShadow: [
            BoxShadow(color: violet.withValues(alpha: 0.25), blurRadius: 16),
          ],
        ),
        child: const Column(
          children: [
            Icon(Icons.auto_awesome, color: gold, size: 27),
            SizedBox(height: 6),
            Text(
              'فعاليات أُنس الملكية',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: gold,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'مسابقات وجوائز داخل المجالس الصوتية • قريبًا',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      if (widget.voiceSetupFailed)
        const Text(
          'إعداد خدمة الصوت غير مكتمل. لا يمكن فتح مجلس متصل الآن.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.amber),
        ),
      _header(
        'مجالس أُنس الرائجة',
        widget.voice == null
            ? 'معاينة ببيانات تجريبية • ترتيب حسب الحضور والهدايا'
            : 'المجالس المحفوظة • بيانات الترند المباشر غير متاحة',
      ),
      OnsRoyalTrend(
        rooms: [
          for (final (position, name) in rooms.indexed)
            OnsTrendRoom(
              id: ownedRooms[name] ?? OnsRoomInvite.legacyRoomId(name),
              name: name,
              members: widget.voice == null ? sampleTrend[name]?.$1 : null,
              giftDiamonds: widget.voice == null ? sampleTrend[name]?.$2 : null,
              theme:
                  roomThemes[ownedRooms[name]] ??
                  position % OnsRoyalPalettes.colors.length,
              action: () => _openRoom(
                name: name,
                id: ownedRooms[name] ?? OnsRoomInvite.legacyRoomId(name),
                isOwner: ownedRooms.containsKey(name),
              ),
            ),
        ],
      ),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        onPressed: widget.voiceSetupFailed ? null : _joinByCode,
        icon: const Icon(Icons.key_outlined),
        label: const Text('دخول مجلس برمز'),
      ),
      OutlinedButton.icon(
        onPressed: roomsReady && !creatingRoom && !widget.voiceSetupFailed
            ? _createRoom
            : null,
        icon: const Icon(Icons.add_circle_outline),
        label: const Text('إنشاء مجلس جديد'),
      ),
    ],
  );

  Widget _stat(String icon, String number, String label) => Container(
    padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 4),
    decoration: BoxDecoration(
      color: panel,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 4),
        Text(
          number,
          style: const TextStyle(fontWeight: FontWeight.bold, color: gold),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.white60),
        ),
      ],
    ),
  );

  Widget _gamesPage() => ListView(
    padding: const EdgeInsets.all(10),
    children: [
      _header('🎮 صالة الألعاب', 'ألعاب اجتماعية قادمة لمجالس أُنس'),
      for (final game in [
        ('🎲', 'النرد الملكي'),
        ('🧩', 'تحدي الذكاء'),
        ('🏆', 'مسابقة الأصدقاء'),
      ])
        Card(
          child: ListTile(
            dense: true,
            visualDensity: const VisualDensity(vertical: -3),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 0,
            ),
            leading: Text(game.$1, style: const TextStyle(fontSize: 22)),
            title: Text(game.$2, textAlign: TextAlign.right),
            subtitle: const Text(
              'قريبًا • لم يتم تطوير اللعبة بعد',
              textAlign: TextAlign.right,
            ),
            trailing: const Icon(Icons.lock_outline, color: gold),
          ),
        ),
    ],
  );

  Widget _profilePage() => Padding(
    padding: const EdgeInsets.all(10),
    child: Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF4B2872), Color(0xFF1B122B)],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: gold.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 29,
                backgroundColor: panel,
                child: Icon(Icons.person, color: gold, size: 30),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'ضيف أُنس',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    OnsAccountIdLabel(request: _displayIdRequest),
                    const Text(
                      'الإحصائيات والرصيد بعد تفعيل الحساب',
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 10, color: Colors.white60),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final items = <(String, IconData, VoidCallback?)>[
                (
                  'الملف الشخصي',
                  Icons.person_outline,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => OnsDetailedProfileScreen(
                        idRequest: _displayIdRequest,
                      ),
                    ),
                  ),
                ),
                (
                  'المظهر',
                  Icons.auto_awesome,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const OnsAppearanceScreen(),
                    ),
                  ),
                ),
                (
                  'المتجر',
                  Icons.storefront,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const OnsStoreScreen(),
                    ),
                  ),
                ),
                (
                  'الهدايا',
                  Icons.card_giftcard,
                  () => setState(() => selected = 1),
                ),
                (
                  'VIP',
                  Icons.diamond_outlined,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const OnsVipIdsScreen(),
                    ),
                  ),
                ),
                (
                  'النبيل',
                  Icons.workspace_premium,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const OnsNobleScreen(),
                    ),
                  ),
                ),
                (
                  'مستوى الشرف',
                  Icons.military_tech,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const SenderAppearancePreview(),
                    ),
                  ),
                ),
                (
                  'الزوار',
                  Icons.visibility_outlined,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const OnsProfileVisitorsScreen(),
                    ),
                  ),
                ),
                (
                  'العائلات',
                  Icons.groups_outlined,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const OnsFamilyScreen(),
                    ),
                  ),
                ),
                (
                  'الكابلز',
                  Icons.favorite_border,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const OnsCouplesScreen(),
                    ),
                  ),
                ),
                (
                  'الألعاب',
                  Icons.sports_esports,
                  () => setState(() => selected = 2),
                ),
                ('المحفظة', Icons.account_balance_wallet_outlined, null),
                if (widget.voice == null && !widget.voiceSetupFailed)
                  (
                    'لوحة تحكم تجريبية',
                    Icons.admin_panel_settings_outlined,
                    () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const OnsRoyalAdminPreview(),
                      ),
                    ),
                  ),
                ('الإعدادات', Icons.settings_outlined, null),
              ];
              return GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 7,
                  crossAxisSpacing: 7,
                  mainAxisExtent: 72,
                ),
                itemBuilder: (_, i) => InkWell(
                  onTap:
                      items[i].$3 ??
                      () => ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${items[i].$1} قيد التطوير')),
                      ),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF442062),
                          Color(0xFF1B0D2B),
                          Color(0xFF12091D),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: violet.withValues(alpha: 0.55)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: violet.withValues(alpha: 0.22),
                            border: Border.all(
                              color: gold.withValues(alpha: 0.40),
                            ),
                          ),
                          child: Icon(items[i].$2, color: gold, size: 21),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          items[i].$1,
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '🐉 أُنس | ONS',
          style: TextStyle(color: gold, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('الإشعارات قيد التطوير')),
            ),
            icon: const Icon(Icons.notifications_none, color: gold),
          ),
        ],
      ),
      floatingActionButton: selected == 0
          ? FloatingActionButton.extended(
              backgroundColor: gold,
              foregroundColor: dark,
              onPressed: _createRoom,
              icon: const Icon(Icons.add),
              label: const Text('إنشاء مجلس'),
            )
          : null,
      body: IndexedStack(
        index: selected,
        children: [
          _roomsPage(),
          const OnsRoyalGiftsPage(),
          _gamesPage(),
          _profilePage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (value) {
          setState(() {
            selected = value;
            final voice = widget.voice;
            if (value == 3 && voice is OnsAccountIdSource) {
              _displayIdRequest = (voice as OnsAccountIdSource).getDisplayId();
            }
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'المجالس',
          ),
          NavigationDestination(
            icon: Icon(Icons.card_giftcard_outlined),
            selectedIcon: Icon(Icons.card_giftcard),
            label: 'الهدايا',
          ),
          NavigationDestination(
            icon: Icon(Icons.sports_esports_outlined),
            selectedIcon: Icon(Icons.sports_esports),
            label: 'الألعاب',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}

void _voiceProblem(BuildContext context, Object error) {
  final code = error is OnsVoiceError ? error.code : '';
  final message = switch (code) {
    'authentication_required' => 'تعذّر تسجيل الدخول للمجلس. جرّب مرة أخرى.',
    'room_unavailable' => 'المجلس غير متاح. تأكد من رمز الدعوة.',
    'invalid_room_name' => 'اسم المجلس غير صالح. جرّب اسمًا أقصر.',
    'rate_limited' => 'محاولات كتير. استنى شوية وحاول تاني.',
    _ => 'تعذّر الاتصال بخدمة الصوت. جرّب مرة أخرى.',
  };
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

class RoomScreen extends StatefulWidget {
  final String name;
  final String roomId;
  final bool isOwner;
  final OnsVoiceGateway? voice;
  final bool voiceSetupFailed;
  const RoomScreen({
    required this.name,
    required this.roomId,
    required this.isOwner,
    this.voice,
    this.voiceSetupFailed = false,
    super.key,
  });
  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  int micCount = OnsRoomInvite.defaultMicCount;
  int roomLevel = 1;
  bool loverMicOpen = false;
  int roomTheme = 0;
  String get roomId => widget.roomId;

  Future<void> _copyRoomCode() async {
    try {
      await Clipboard.setData(
        ClipboardData(text: OnsRoomInvite.display(roomId)),
      );
    } on PlatformException {
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('رمز دعوة المجلس'),
          content: SelectableText(OnsRoomInvite.display(roomId)),
        ),
      );
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('اتنسخ الرمز. ابعته للي تحب تدعوه.')),
    );
  }

  bool joiningVoice = false;

  Future<void> _joinVoice() async {
    if (joiningVoice || widget.voiceSetupFailed) return;
    setState(() => joiningVoice = true);
    try {
      final gateway = widget.voice;
      if (gateway == null) {
        await _joinManualPreviewVoice();
      } else {
        final grant = await gateway.joinRoom(roomId);
        if (!mounted) return;
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) =>
                OnsConnectedVoiceRoom(grant: grant, gateway: gateway),
          ),
        );
      }
    } catch (error) {
      if (mounted) _voiceProblem(context, error);
    } finally {
      if (mounted) setState(() => joiningVoice = false);
    }
  }

  Future<void> _joinManualPreviewVoice() async {
    final prefs = await SharedPreferences.getInstance();
    var userId = prefs.getString('zego_test_user_id');
    if (userId == null || userId.isEmpty) {
      userId = 'ons_${DateTime.now().microsecondsSinceEpoch}';
      await prefs.setString('zego_test_user_id', userId);
    }
    if (!mounted) return;
    String inputToken = '';
    final token = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تجربة الصوت المباشر'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'انسخ User ID ده واستخدمه عند إنشاء Token تجريبي من ZEGOCLOUD. الرمز لازم يكون لنفس المستخدم.',
              ),
              const SizedBox(height: 10),
              const Text(
                'User ID',
                style: TextStyle(color: gold, fontWeight: FontWeight.bold),
              ),
              SelectableText(userId!, style: const TextStyle(fontSize: 13)),
              const SizedBox(height: 10),
              Text('Room ID: $roomId', style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 12),
              const Text('لا تدخل AppSign أو ServerSecret هنا.'),
              TextField(
                onChanged: (value) => inputToken = value,
                obscureText: true,
                autocorrect: false,
                enableSuggestions: false,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'الرمز الصوتي المؤقت',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, inputToken.trim()),
            child: const Text('دخول'),
          ),
        ],
      ),
    );
    if (token == null || token.isEmpty || !mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(widget.name)),
          body: SafeArea(
            child: ZegoUIKitPrebuiltLiveAudioRoom(
              appID: ZegoConfig.appId,
              token: token,
              userID: userId!,
              userName: 'ONS_User',
              roomID: roomId,
              config: widget.isOwner
                  ? ZegoUIKitPrebuiltLiveAudioRoomConfig.host()
                  : ZegoUIKitPrebuiltLiveAudioRoomConfig.audience(),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadRoomSettings();
  }

  Future<void> _loadRoomSettings() async {
    if (!widget.isOwner) return;
    final prefs = await SharedPreferences.getInstance();
    final level =
        prefs.getInt('room_level_$roomId') ??
        prefs.getInt('room_level_${widget.name}') ??
        1;
    final loverEnabled =
        prefs.getBool('lover_mic_$roomId') ??
        prefs.getBool('lover_mic_${widget.name}') ??
        false;
    if (!mounted) return;
    setState(() {
      roomTheme = OnsRoyalPalettes.normalize(
        prefs.getInt(OnsRoyalPalettes.keyFor(roomId)) ?? 0,
      );
      micCount = OnsRoomInvite.validateMicCount(
        prefs.getInt('mic_count_$roomId'),
      );
      roomLevel = level;
      loverMicOpen = level >= 3 && loverEnabled;
    });
  }

  Future<void> _setMicCount(int value) async {
    if (!widget.isOwner || !OnsRoomInvite.allowedMicCounts.contains(value))
      return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('mic_count_$roomId', value);
    if (mounted) setState(() => micCount = value);
  }

  Future<void> _setRoomLevel(int level) async {
    if (!widget.isOwner) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('room_level_$roomId', level);
    if (level < 3) await prefs.setBool('lover_mic_$roomId', false);
    if (mounted)
      setState(() {
        roomLevel = level;
        if (level < 3) loverMicOpen = false;
      });
  }

  Future<void> _toggleLoverMic() async {
    if (!widget.isOwner || roomLevel < 3) return;
    final prefs = await SharedPreferences.getInstance();
    final next = !loverMicOpen;
    await prefs.setBool('lover_mic_$roomId', next);
    if (mounted) setState(() => loverMicOpen = next);
  }

  void _showDragonEntrance() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const OnsRoyalEntranceScreen()),
    );
  }

  void _showEmojiPanel() {
    final rng = Random.secure();
    final visiblePacks = onsEmojiPacks
        .where((p) => p.access != OnsEmojiAccess.vip)
        .toList();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: panel,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => DefaultTabController(
        length: visiblePacks.length,
        child: SizedBox(
          height: MediaQuery.sizeOf(sheetContext).height * 0.70,
          child: Column(
            children: [
              const SizedBox(height: 14),
              const Text(
                '🐉 إيموجيات أُنس',
                style: TextStyle(
                  color: gold,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'كل الباكيجات ظاهرة للمعاينة • VIP خاص بالمشتركين',
                style: TextStyle(fontSize: 11, color: Colors.white70),
              ),
              TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: visiblePacks.map((p) => Tab(text: p.name)).toList(),
              ),
              Expanded(
                child: TabBarView(
                  children: visiblePacks.map((pack) {
                    final isFree = pack.access == OnsEmojiAccess.free;
                    final hint = switch (pack.access) {
                      OnsEmojiAccess.free => 'مجاني',
                      OnsEmojiAccess.paid => 'باكيج بالماس • الشراء قريبًا',
                      OnsEmojiAccess.couples =>
                        'يتفتح مجانًا عند كابلز Level 12',
                      OnsEmojiAccess.friends =>
                        'يتفتح مجانًا عند الصديق الصدوق Level 12',
                      OnsEmojiAccess.seasonal => 'باكيج موسمي',
                      OnsEmojiAccess.vip => '',
                    };
                    final actions = <String>[
                      ...pack.actions,
                      if (isFree && pack.name == 'تحيات أونس') ...[
                        '🎲 النرد',
                        '🎡 الروليت',
                      ],
                    ];
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            hint,
                            style: const TextStyle(color: gold),
                          ),
                        ),
                        Expanded(
                          child: GridView.builder(
                            padding: const EdgeInsets.all(12),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  childAspectRatio: 1.05,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                ),
                            itemCount: actions.length,
                            itemBuilder: (ctx, index) {
                              final action = actions[index];
                              return Card(
                                child: InkWell(
                                  onTap: () {
                                    if (!isFree) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            '$hint — لا يوجد شراء أو فتح فعلي حاليًا',
                                          ),
                                        ),
                                      );
                                      return;
                                    }
                                    if (action == '🎲 النرد') {
                                      final roll = rng.nextInt(6) + 1;
                                      showDialog<void>(
                                        context: context,
                                        builder: (d) => AlertDialog(
                                          title: const Text('🎲 نتيجة النرد'),
                                          content: Text(
                                            '$roll',
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontSize: 64,
                                              color: gold,
                                            ),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(d),
                                              child: const Text('تمام'),
                                            ),
                                          ],
                                        ),
                                      );
                                    } else if (action == '🎡 الروليت') {
                                      final number = rng.nextInt(10) + 1;
                                      showDialog<void>(
                                        context: context,
                                        builder: (d) => AlertDialog(
                                          title: const Text('🎡 روليت اجتماعي'),
                                          content: Text(
                                            'الرقم العشوائي: $number',
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontSize: 24,
                                            ),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(d),
                                              child: const Text('تمام'),
                                            ),
                                          ],
                                        ),
                                      );
                                    } else {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'معاينة: $action • إرسال الإيموجي المتحرك قيد التطوير',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        action.split(' ').first,
                                        style: const TextStyle(fontSize: 29),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        action,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                      if (!isFree)
                                        const Icon(
                                          Icons.lock_outline,
                                          size: 14,
                                          color: gold,
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _roomSheet(String title, List<(String, IconData, String)> entries) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: panel,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: gold,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: entries.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.95,
                ),
                itemBuilder: (_, i) => InkWell(
                  onTap: () =>
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(entries[i].$3))),
                  child: Container(
                    decoration: BoxDecoration(
                      color: dark,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: gold.withValues(alpha: .35)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(entries[i].$2, color: gold, size: 26),
                        const SizedBox(height: 6),
                        Text(
                          entries[i].$1,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('إغلاق'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRoomGifts() => showOnsRoyalRoomGifts(context);

  Future<void> _chooseRoomBackground() async {
    if (!widget.isOwner) return;
    final choice = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: panel,
      builder: (ctx) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(ctx).height * .66,
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'خلفيات المجلس • محفوظة على هذا الجهاز',
                  style: TextStyle(
                    fontSize: 17,
                    color: gold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 125,
                    mainAxisExtent: 89,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: OnsRoyalPalettes.colors.length,
                  itemBuilder: (_, index) => DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: OnsRoyalPalettes.gradient(index),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: OutlinedButton(
                      key: ValueKey('room-theme-$index'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(6),
                        side: BorderSide(
                          color: index == roomTheme ? gold : Colors.white24,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      onPressed: () => Navigator.of(ctx).pop(index),
                      child: Text(
                        OnsRoyalPalettes.labels[index],
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (choice == null || !mounted) return;
    final prefs = await SharedPreferences.getInstance();
    if (await prefs.setInt(OnsRoyalPalettes.keyFor(roomId), choice) &&
        mounted) {
      setState(() => roomTheme = choice);
    }
  }

  void _showRoomInfo() => _roomSheet('👑 معلومات المجلس', [
    ('الأعضاء', Icons.people_outline, 'قائمة الحضور تحتاج اتصالًا حقيقيًا'),
    ('المساهمة', Icons.emoji_events_outlined, 'المساهمة تحتاج هدايا موثقة'),
    ('المستويات', Icons.military_tech_outlined, 'المستويات تحتاج خادمًا'),
    ('العائلة', Icons.groups_outlined, 'العائلات قيد التطوير'),
  ]);

  void _showRoomAdmin() => _roomSheet('⚙️ إدارة المجلس', [
    (
      'المايكات',
      Icons.mic_outlined,
      'غيّر عدد المايكات من زر الإعدادات بالأعلى',
    ),
    ('قفل الغرفة', Icons.lock_outline, 'قفل الغرفة يحتاج خادمًا للتحقق'),
    ('كتم', Icons.volume_off_outlined, 'الكتم يحتاج صلاحيات خادم'),
    ('طرد', Icons.person_remove_outlined, 'الطرد يحتاج صلاحيات خادم'),
    ('منع الكتابة', Icons.chat_bubble_outline, 'المنع يحتاج صلاحيات خادم'),
    ('الموسيقى', Icons.music_note_outlined, 'تشغيل الموسيقى يحتاج تكامل صوتي'),
    ('الترحيب', Icons.waving_hand_outlined, 'الترحيب قيد التطوير'),
    ('بيانات الغرفة', Icons.edit_outlined, 'تعديل البيانات قيد التطوير'),
  ]);

  Widget _micSeat(int index) => OnsRoyalMicTile(
    icon: Icons.mic_none_rounded,
    label: 'مقعد ${index + 1}',
    onTap: () => OnsRoomProfileCard.showDemo(context, seat: index + 1),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.name,
          style: const TextStyle(color: gold, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (widget.isOwner)
            IconButton(
              key: const Key('copy-room-invite'),
              onPressed: _copyRoomCode,
              tooltip: 'نسخ رمز دعوة المجلس',
              icon: const Icon(Icons.share_outlined, color: gold),
            ),
          if (widget.isOwner)
            PopupMenuButton<String>(
              tooltip: 'إعدادات الروم التجريبية',
              icon: const Icon(Icons.settings, color: gold),
              onSelected: (value) {
                if (value == 'background') {
                  _chooseRoomBackground();
                  return;
                }
                if (value == 'lover') {
                  _toggleLoverMic();
                  return;
                }
                if (value.startsWith('mics:')) {
                  final count = int.tryParse(value.substring(5));
                  if (count != null) _setMicCount(count);
                  return;
                }
                final level = int.tryParse(value);
                if (level != null) _setRoomLevel(level);
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'background',
                  child: Text('خلفية المجلس'),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  enabled: false,
                  child: Text('المقاعد • معاينة محلية'),
                ),
                for (final count in OnsRoomInvite.allowedMicCounts)
                  CheckedPopupMenuItem(
                    value: 'mics:$count',
                    checked: micCount == count,
                    child: Text('$count مايكات للضيوف'),
                  ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  enabled: false,
                  child: Text('مستوى الروم • معاينة محلية'),
                ),
                for (final level in [1, 2, 3, 5, 10])
                  PopupMenuItem(value: '$level', child: Text('مستوى $level')),
                PopupMenuItem(
                  value: 'lover',
                  enabled: roomLevel >= 3,
                  child: Text(
                    roomLevel < 3
                        ? 'مايك العشيق • يفتح عند مستوى 3'
                        : loverMicOpen
                        ? 'إغلاق مايك العشيق'
                        : 'فتح مايك العشيق',
                  ),
                ),
              ],
            ),
        ],
      ),
      body: DecoratedBox(
        key: ValueKey('room-surface-$roomTheme'),
        decoration: BoxDecoration(
          gradient: OnsRoyalPalettes.gradient(roomTheme),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 7),
                  children: [
                    OnsRoyalRoomHeader(
                      name: widget.name,
                      roleLabel: widget.isOwner
                          ? 'مالك المجلس • معاينة'
                          : 'ضيف المجلس • معاينة',
                      level: roomLevel,
                      micCount: micCount,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 110,
                          height: 106,
                          child: OnsRoyalMicTile(
                            icon: Icons.workspace_premium_outlined,
                            label: 'مالك المجلس',
                            accent: gold,
                            occupied: true,
                            level: roomLevel,
                          ),
                        ),
                        if (roomLevel >= 3) ...[
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 110,
                            height: 106,
                            child: OnsRoyalMicTile(
                              icon: loverMicOpen
                                  ? Icons.favorite_outline
                                  : Icons.lock_outline,
                              label: 'مايك العشيق',
                              accent: const Color(0xffdba4f1),
                              onTap: widget.isOwner ? _toggleLoverMic : null,
                            ),
                          ),
                        ],
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'المقاعد الملكية',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '$micCount مقاعد',
                            style: const TextStyle(color: gold),
                          ),
                        ],
                      ),
                    ),
                    GridView.builder(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            mainAxisSpacing: 6,
                            crossAxisSpacing: 7,
                            mainAxisExtent: 90,
                          ),
                      itemCount: micCount,
                      itemBuilder: (_, index) => _micSeat(index),
                    ),
                  ],
                ),
              ),
              OnsRoyalRoomDock(
                actions: [
                  OnsRoyalRoomAction(
                    icon: Icons.music_note,
                    label: 'موسيقى',
                    onTap: widget.isOwner ? _showRoomAdmin : _showRoomInfo,
                  ),
                  OnsRoyalRoomAction(
                    icon: Icons.card_giftcard,
                    label: 'هدايا',
                    onTap: _showRoomGifts,
                  ),
                  OnsRoyalRoomAction(
                    icon: Icons.emoji_emotions_outlined,
                    label: 'إيموجي',
                    onTap: _showEmojiPanel,
                  ),
                  OnsRoyalRoomAction(
                    icon: Icons.chat_bubble_outline,
                    label: 'دردشة',
                    onTap: () => showOnsRoomLocalChat(context, roomId),
                  ),
                  OnsRoyalRoomAction(
                    icon: Icons.shield_outlined,
                    label: widget.isOwner ? 'إدارة' : 'معلومات',
                    onTap: widget.isOwner ? _showRoomAdmin : _showRoomInfo,
                  ),
                ],
                voiceLabel: joiningVoice
                    ? 'لحظة… بنوصّلك بالمجلس'
                    : widget.voice != null
                    ? 'دخول بالصوت'
                    : 'دخول تجربة الصوت المباشر',
                onVoice: joiningVoice || widget.voiceSetupFailed
                    ? null
                    : _joinVoice,
                footer: widget.voice != null
                    ? null
                    : 'معاينة • الصوت المباشر غير مفعّل في النسخة دي',
                secondary: OutlinedButton.icon(
                  onPressed: _showDragonEntrance,
                  icon: const Icon(Icons.auto_awesome, size: 16),
                  label: const Text('دخوليات وإطارات التنانين'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ignore: unused_element
  Widget _roomAction(IconData icon, String label) => InkWell(
    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label: الواجهة جاهزة، والوظيفة الفعلية قيد التطوير'),
      ),
    ),
    child: Column(
      children: [
        Icon(icon, color: gold),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    ),
  );
}

class DragonGiftPreview extends StatefulWidget {
  final String icon;
  final Color color;
  const DragonGiftPreview({required this.icon, required this.color, super.key});
  @override
  State<DragonGiftPreview> createState() => _DragonGiftPreviewState();
}

class _DragonGiftPreviewState extends State<DragonGiftPreview>
    with SingleTickerProviderStateMixin {
  late final AnimationController animation;
  @override
  void initState() {
    super.initState();
    animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 260,
    height: 240,
    child: AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(animation.value);
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 175,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 115 + t * 60,
                    height: 115 + t * 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: widget.color.withValues(alpha: 0.3 + 0.65 * t),
                        width: 2 + t * 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: widget.color.withValues(alpha: 0.2 + t * 0.3),
                          blurRadius: 15 + t * 30,
                        ),
                      ],
                    ),
                  ),
                  Transform.translate(
                    offset: Offset(0, -12 * t),
                    child: Transform.scale(
                      scale: 0.9 + t * 0.25,
                      child: Text(
                        widget.icon,
                        style: const TextStyle(fontSize: 90),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'نموذج حركة أولي • المؤثر السينمائي والصوت لاحقًا',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Colors.white60),
            ),
          ],
        );
      },
    ),
  );
}

class DragonRankFrame extends StatefulWidget {
  final int rank;
  final double size;
  const DragonRankFrame({required this.rank, this.size = 120, super.key});
  @override
  State<DragonRankFrame> createState() => _DragonRankFrameState();
}

class _DragonRankFrameState extends State<DragonRankFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController animation;
  static const colors = [
    Color(0xFFB0BEC5),
    Color(0xFF42A5F5),
    Color(0xFFAB47BC),
    Color(0xFFFFCA28),
    Color(0xFFEF5350),
    Color(0xFFFFD54F),
  ];
  @override
  void initState() {
    super.initState();
    animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (context, _) {
      final t = Curves.easeInOut.transform(animation.value);
      final rankIndex = widget.rank < 0
          ? 0
          : (widget.rank > 5 ? 5 : widget.rank);
      final c = colors[rankIndex];
      return SizedBox(
        width: widget.size + 24,
        height: widget.size + 30,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: widget.size + t * 12,
              height: widget.size + t * 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [c.withValues(alpha: 0.36), dark],
                ),
                border: Border.all(
                  color: c.withValues(alpha: 0.5 + t * 0.5),
                  width: 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: c.withValues(alpha: 0.15 + t * 0.35),
                    blurRadius: 14 + t * 24,
                  ),
                ],
              ),
            ),
            Transform.translate(
              offset: Offset(0, -5 * t),
              child: Text('🐉', style: TextStyle(fontSize: widget.size * 0.48)),
            ),
            Positioned(
              top: 0,
              child: Text(
                '✦',
                style: TextStyle(color: c, fontSize: 21 + t * 9),
              ),
            ),
            Positioned(
              bottom: 0,
              child: Text(
                '⚜️  ✦  ⚜️',
                style: TextStyle(color: c, fontSize: 15 + t * 3),
              ),
            ),
          ],
        ),
      );
    },
  );
}
