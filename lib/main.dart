import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'ons_room_invite.dart';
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
    runApp(OnsApp(voice: voice, voiceSetupFailed: voice == null && !kDebugMode));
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
        colorScheme: ColorScheme.fromSeed(seedColor: gold, brightness: Brightness.dark),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(backgroundColor: dark, centerTitle: true),
        cardTheme: CardThemeData(color: panel, shape: RoundedRectangleBorder(side: BorderSide(color: violet.withValues(alpha: 0.45)), borderRadius: BorderRadius.circular(16))),
        navigationBarTheme: NavigationBarThemeData(backgroundColor: const Color(0xFF171020), indicatorColor: violet.withValues(alpha: 0.38), height: 62, labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 11))),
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
  final rooms = ['الصالون الملكي', 'ليالي أُنس', 'مجلس الأصدقاء', 'سهرات النجوم'];
  final Map<String, String> ownedRooms = {};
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
    final encoded =
        widget.voiceSetupFailed ? null : prefs.getString(_roomPreferencesKey);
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
      rooms.addAll(saved.keys.where((name) => !rooms.contains(name)));
      roomsReady = true;
    });
  }

  void _openRoom({
    required String name,
    required String id,
    required bool isOwner,
  }) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => RoomScreen(
        name: name,
        roomId: id,
        isOwner: isOwner,
        voice: widget.voice,
        voiceSetupFailed: widget.voiceSetupFailed,
      ),
    ));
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
        const SnackBar(content: Text('الاسم مستخدم هنا بالفعل. جرّب اسمًا آخر.')),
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
      final saved = await prefs.setString(_roomPreferencesKey, jsonEncode(updated));
      if (!mounted) return;
      setState(() {
        ownedRooms[room.name] = room.id;
        if (!rooms.contains(room.name)) rooms.add(room.name);
      });
      if (!saved) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('المجلس جاهز، لكن لم يُحفظ على الجهاز. احتفظ برمز دعوته.'),
        ));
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
    child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Text(title, textAlign: TextAlign.right, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: gold)),
      const SizedBox(height: 5),
      Text(subtitle, textAlign: TextAlign.right, style: const TextStyle(color: Colors.white60)),
    ]),
  );

  Widget _roomsPage() => ListView(
    padding: const EdgeInsets.fromLTRB(14, 10, 14, 90),
    children: [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF381163), Color(0xFF1B0733)]),
          border: Border.all(color: gold.withValues(alpha: 0.7)),
          borderRadius: BorderRadius.circular(20)),
        child: Row(children: [
          Container(width: 44, height: 44,
            decoration: BoxDecoration(shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [
                Color(0xFFFFE082), Color(0xFFFFB300), Color(0xFF8C5800)])),
            child: const Icon(Icons.person, color: Color(0xFF1A082E))),
          const SizedBox(width: 10),
          const Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('ضيف أُنس', style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.bold)),
              Text('حساب تجريبي', style: TextStyle(
                color: gold, fontSize: 11)),
            ])),
          const Icon(Icons.diamond_outlined, color: Color(0xFFE040FB)),
          const SizedBox(width: 5),
          const Text('الرصيد غير متاح', style: TextStyle(
            fontSize: 11, color: gold)),
        ]),
      ),
      const SizedBox(height: 14),
      Container(
        width: double.infinity, padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF381163), Color(0xFF1B0733)]),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: gold.withValues(alpha: 0.7)),
          boxShadow: [BoxShadow(color: violet.withValues(alpha: 0.25), blurRadius: 16)]),
        child: const Column(children: [
          Icon(Icons.auto_awesome, color: gold, size: 27),
          SizedBox(height: 6),
          Text('فعاليات أُنس الملكية', style: TextStyle(
            fontSize: 20, fontWeight: FontWeight.bold, color: gold)),
          SizedBox(height: 5),
          Text('مسابقات وجوائز داخل المجالس الصوتية • قريبًا',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.white70)),
        ]),
      ),
      const SizedBox(height: 18),
      if (widget.voiceSetupFailed)
        const Text('إعداد خدمة الصوت غير مكتمل. لا يمكن فتح مجلس متصل الآن.',
          textAlign: TextAlign.center, style: TextStyle(color: Colors.amber)),
      _header('🔥 الرومات الرائجة', widget.voice == null
          ? 'الغرف المعروضة تجريبية • ترتيب الترند غير مفعّل'
          : 'مجالسك المحفوظة على جهازك • ترتيب الترند غير مفعّل'),
      ...rooms.asMap().entries.map((entry) {
        final name = entry.value;
        final owner = ownedRooms.containsKey(name);
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF280B47), Color(0xFF140524)]),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: gold.withValues(alpha: 0.65))),
          child: ListTile(
            onTap: () => _openRoom(
              name: name,
              id: ownedRooms[name] ?? OnsRoomInvite.legacyRoomId(name),
              isOwner: owner,
            ),
            leading: Container(width: 48, height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [
                  Color(0xFF6A1B9A), Color(0xFF270848)]),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: gold)),
              child: const Icon(Icons.graphic_eq, color: gold)),
            title: Text(name, style: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.bold)),
            subtitle: Text(owner ? 'مجلسك • إدارة الغرفة' : 'مجلس تجريبي',
              style: const TextStyle(fontSize: 11, color: gold)),
            trailing: const Icon(Icons.chevron_left, color: gold),
          ),
        );
      }),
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
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16)),
    child: Column(children: [
      Text(icon, style: const TextStyle(fontSize: 22)),
      const SizedBox(height: 4),
      Text(number, style: const TextStyle(fontWeight: FontWeight.bold, color: gold)),
      Text(label, style: const TextStyle(fontSize: 10, color: Colors.white60)),
    ]),
  );

  int giftCategory = 0;
  static const giftSymbols = ['🌹', '💜', '🎂', '🧸', '💎', '👑', '🏰', '🦋',
    '🚘', '🛥️', '🌌', '🦄', '🌟', '💐', '🎆', '🏆'];
  static const giftNames = ['وردة ملكية', 'قلب أُنس', 'كيكة الاحتفال', 'دبدوب',
    'ماسة', 'تاج', 'قصر', 'فراشة', 'سيارة فاخرة', 'يخت', 'مجرة',
    'حصان أسطوري', 'نجمة', 'باقة ورد', 'ألعاب نارية', 'كأس'];
  int _giftPrice(int index) {
    if (index == 159) return 5000000;
    if (index < 32) return 100 + index * 200;
    if (index < 64) return 10000 + (index - 32) * 300;
    if (index < 96) return 20000 + (index - 64) * 300;
    if (index < 128) return 30000 + (index - 96) * 2200;
    if (index < 152) return 100000 + (index - 128) * 37000;
    return 1000000 + (index - 152) * 500000;
  }
  String _giftEffect(int price) {
    if (price >= 1000000) return 'أسطوري • إعلان عام عند الربط بالخادم';
    if (price >= 100000) return 'ملكي متعدد المراحل';
    if (price >= 30000) return 'سينمائي';
    if (price >= 20000) return 'تأثير قوي';
    if (price >= 10000) return 'تأثير فاخر';
    return 'تأثير خفيف';
  }
  Widget _giftsPage() => Column(children: [
    const SizedBox(height: 8),
    const Text('🎁 متجر أُنس', style: TextStyle(
      fontSize: 21, fontWeight: FontWeight.bold, color: gold)),
    const Text('160 هدية عامة • من 100 إلى 5,000,000 عملة',
      style: TextStyle(fontSize: 11, color: Colors.white70)),
    const SizedBox(height: 8),
    Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(children: [
        for (final entry in ['الكل', 'VIP', 'النبيل'].asMap().entries)
          Expanded(child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: ChoiceChip(
              selected: giftCategory == entry.key,
              label: Text(entry.value, style: const TextStyle(fontSize: 11)),
              onSelected: (_) => setState(() => giftCategory = entry.key),
            ),
          )),
      ])),
    if (giftCategory == 0)
      Expanded(child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
        itemCount: 160,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, childAspectRatio: 0.88,
          crossAxisSpacing: 7, mainAxisSpacing: 7),
        itemBuilder: (_, i) {
          final price = _giftPrice(i);
          return InkWell(
            onTap: i == 159
                ? () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => const OnsVisualPreviews(
                      initial: OnsVisualPreview.dragonCastle,
                    ),
                  ))
                : () => showDialog<void>(context: context,
              builder: (ctx) => AlertDialog(
                title: Text('${giftNames[i % giftNames.length]} ${i + 1}'),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(giftSymbols[i % giftSymbols.length],
                    style: const TextStyle(fontSize: 66)),
                  Text('$price عملة', style: const TextStyle(color: gold)),
                  Text(_giftEffect(price)),
                  const SizedBox(height: 10),
                  const Text('معاينة فهرس فقط؛ الرسوم والصوت والتحويلات الحقيقية لم تُنفذ بعد.',
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
                ]),
                actions: [TextButton(onPressed: () => Navigator.pop(ctx),
                  child: const Text('إغلاق'))])),
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [
                  Color(0xFF3D1A5E), Color(0xFF1A0D2B)]),
                border: Border.all(color: violet.withValues(alpha: 0.65)),
                borderRadius: BorderRadius.circular(13)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(i == 159 ? '🐉' : giftSymbols[i % giftSymbols.length],
                  style: const TextStyle(fontSize: 31)),
                const SizedBox(height: 5),
                Text(i == 159 ? 'قلعة التنين' : '${giftNames[i % giftNames.length]} ${i + 1}',
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10)),
                const SizedBox(height: 4),
                Text('💎 $price', maxLines: 1,
                  style: const TextStyle(fontSize: 10, color: gold)),
              ]),
            ),
          );
        },
      ))
    else
      Expanded(child: Center(child: Padding(
        padding: const EdgeInsets.all(22),
        child: Text(giftCategory == 1
          ? 'هدايا VIP الحصرية • تُضاف بعد تحديد عناصرها وتصميماتها'
          : 'هدايا النبيل الحصرية • تُضاف بعد تحديد عناصرها وتصميماتها',
          textAlign: TextAlign.center,
          style: const TextStyle(color: gold)),
      ))),
    const Padding(padding: EdgeInsets.all(8),
      child: Text('كتالوج تجريبي بعناصر مؤقتة • لا يوجد إرسال أو خصم رصيد',
        style: TextStyle(fontSize: 10, color: Colors.white60))),
  ]);

  Widget _gamesPage() => ListView(padding: const EdgeInsets.all(10), children: [
    _header('🎮 صالة الألعاب', 'ألعاب اجتماعية قادمة لمجالس أُنس'),
    for (final game in [('🎲', 'النرد الملكي'), ('🧩', 'تحدي الذكاء'), ('🏆', 'مسابقة الأصدقاء')])
      Card(child: ListTile(
        dense: true,
        visualDensity: const VisualDensity(vertical: -3),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
        leading: Text(game.$1, style: const TextStyle(fontSize: 22)),
        title: Text(game.$2, textAlign: TextAlign.right),
        subtitle: const Text('قريبًا • لم يتم تطوير اللعبة بعد', textAlign: TextAlign.right),
        trailing: const Icon(Icons.lock_outline, color: gold),
      )),
  ]);

  Widget _profilePage() => Padding(
    padding: const EdgeInsets.all(10),
    child: Column(children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF4B2872), Color(0xFF1B122B)]),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: gold.withValues(alpha: 0.4))),
        child: Row(children: [
          const CircleAvatar(radius: 29, backgroundColor: panel,
            child: Icon(Icons.person, color: gold, size: 30)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            const Text('ضيف أُنس', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            OnsAccountIdLabel(request: _displayIdRequest),
            const Text('الإحصائيات والرصيد بعد تفعيل الحساب',
              textAlign: TextAlign.right, style: TextStyle(fontSize: 10, color: Colors.white60)),
          ])),
        ]),
      ),
      const SizedBox(height: 10),
      Expanded(child: LayoutBuilder(builder: (context, constraints) {
        final items = <(String, IconData, VoidCallback?)>[
          ('الملف الشخصي', Icons.person_outline, () => Navigator.push(context,
            MaterialPageRoute<void>(builder: (_) => OnsDetailedProfileScreen(idRequest: _displayIdRequest)))),
          ('المظهر', Icons.auto_awesome, () => Navigator.push(context,
            MaterialPageRoute<void>(builder: (_) => const OnsAppearanceScreen()))),
          ('المتجر', Icons.storefront, () => Navigator.push(context,
            MaterialPageRoute<void>(builder: (_) => const OnsStoreScreen()))),
          ('الهدايا', Icons.card_giftcard, () => setState(() => selected = 1)),
          ('VIP', Icons.diamond_outlined, () => Navigator.push(context,
            MaterialPageRoute<void>(builder: (_) => const OnsVipIdsScreen()))),
          ('النبيل', Icons.workspace_premium, () => Navigator.push(context,
            MaterialPageRoute<void>(builder: (_) => const OnsNobleScreen()))),
          ('مستوى الشرف', Icons.military_tech, () => Navigator.push(context,
            MaterialPageRoute<void>(builder: (_) => const SenderAppearancePreview()))),
          ('الزوار', Icons.visibility_outlined, () => Navigator.push(context,
            MaterialPageRoute<void>(builder: (_) => const OnsProfileVisitorsScreen()))),
          ('العائلات', Icons.groups_outlined, () => Navigator.push(context,
            MaterialPageRoute<void>(builder: (_) => const OnsFamilyScreen()))),
          ('الكابلز', Icons.favorite_border, () => Navigator.push(context,
            MaterialPageRoute<void>(builder: (_) => const OnsCouplesScreen()))),
          ('الألعاب', Icons.sports_esports, () => setState(() => selected = 2)),
          ('المحفظة', Icons.account_balance_wallet_outlined, null),
                    ('الإعدادات', Icons.settings_outlined, null),
        ];
        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 7, crossAxisSpacing: 7,
            mainAxisExtent: 72),
          itemBuilder: (_, i) => InkWell(
            onTap: items[i].$3 ?? () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${items[i].$1} قيد التطوير'))),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [Color(0xFF442062), Color(0xFF1B0D2B), Color(0xFF12091D)]),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: violet.withValues(alpha: 0.55))),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(shape: BoxShape.circle,
                    color: violet.withValues(alpha: 0.22),
                    border: Border.all(color: gold.withValues(alpha: 0.40))),
                  child: Icon(items[i].$2, color: gold, size: 21)),
                const SizedBox(height: 3),
                Text(items[i].$1, maxLines: 1, textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        );
      })),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🐉 أُنس | ONS', style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
        actions: [IconButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('الإشعارات قيد التطوير'))),
          icon: const Icon(Icons.notifications_none, color: gold))],
      ),
      floatingActionButton: selected == 0 ? FloatingActionButton.extended(
        backgroundColor: gold, foregroundColor: dark,
        onPressed: _createRoom, icon: const Icon(Icons.add), label: const Text('إنشاء مجلس')) : null,
      body: IndexedStack(index: selected, children: [_roomsPage(), _giftsPage(), _gamesPage(), _profilePage()]),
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
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'المجالس'),
          NavigationDestination(icon: Icon(Icons.card_giftcard_outlined), selectedIcon: Icon(Icons.card_giftcard), label: 'الهدايا'),
          NavigationDestination(icon: Icon(Icons.sports_esports_outlined), selectedIcon: Icon(Icons.sports_esports), label: 'الألعاب'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي'),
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
  String get roomId => widget.roomId;

  Future<void> _copyRoomCode() async {
    try {
      await Clipboard.setData(ClipboardData(text: OnsRoomInvite.display(roomId)));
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
        await Navigator.of(context).push<void>(MaterialPageRoute<void>(
          builder: (_) => OnsConnectedVoiceRoom(grant: grant, gateway: gateway),
        ));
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
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('انسخ User ID ده واستخدمه عند إنشاء Token تجريبي من ZEGOCLOUD. الرمز لازم يكون لنفس المستخدم.'),
            const SizedBox(height: 10),
            const Text('User ID', style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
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
              decoration: const InputDecoration(labelText: 'الرمز الصوتي المؤقت'),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(ctx, inputToken.trim()), child: const Text('دخول')),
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
        userName: 'ONS_User',
        roomID: roomId,
        config: widget.isOwner
            ? ZegoUIKitPrebuiltLiveAudioRoomConfig.host()
            : ZegoUIKitPrebuiltLiveAudioRoomConfig.audience(),
      )),
    )));
  }
  @override
  void initState() {
    super.initState();
    _loadRoomSettings();
  }

  Future<void> _loadRoomSettings() async {
    if (!widget.isOwner) return;
    final prefs = await SharedPreferences.getInstance();
    final level = prefs.getInt('room_level_$roomId') ??
        prefs.getInt('room_level_${widget.name}') ??
        1;
    final loverEnabled = prefs.getBool('lover_mic_$roomId') ??
        prefs.getBool('lover_mic_${widget.name}') ??
        false;
    if (!mounted) return;
    setState(() {
      micCount = OnsRoomInvite.validateMicCount(prefs.getInt('mic_count_$roomId'));
      roomLevel = level;
      loverMicOpen = level >= 3 && loverEnabled;
    });
  }

  Future<void> _setMicCount(int value) async {
    if (!widget.isOwner || !OnsRoomInvite.allowedMicCounts.contains(value)) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('mic_count_$roomId', value);
    if (mounted) setState(() => micCount = value);
  }

  Future<void> _setRoomLevel(int level) async {
    if (!widget.isOwner) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('room_level_$roomId', level);
    if (level < 3) await prefs.setBool('lover_mic_$roomId', false);
    if (mounted) setState(() {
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
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => const OnsRoyalEntranceScreen()));
  }

  void _showEmojiPanel() {
    final rng = Random.secure();
    final visiblePacks = onsEmojiPacks.where((p) => p.access != OnsEmojiAccess.vip).toList();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: panel,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetContext) => DefaultTabController(
        length: visiblePacks.length,
        child: SizedBox(
          height: MediaQuery.sizeOf(sheetContext).height * 0.70,
          child: Column(children: [
            const SizedBox(height: 14),
            const Text('🐉 إيموجيات أُنس', style: TextStyle(color: gold, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('كل الباكيجات ظاهرة للمعاينة • VIP خاص بالمشتركين',
              style: TextStyle(fontSize: 11, color: Colors.white70)),
            TabBar(isScrollable: true, tabAlignment: TabAlignment.start,
              tabs: visiblePacks.map((p) => Tab(text: p.name)).toList()),
            Expanded(child: TabBarView(children: visiblePacks.map((pack) {
              final isFree = pack.access == OnsEmojiAccess.free;
              final hint = switch (pack.access) {
                OnsEmojiAccess.free => 'مجاني',
                OnsEmojiAccess.paid => 'باكيج بالماس • الشراء قريبًا',
                OnsEmojiAccess.couples => 'يتفتح مجانًا عند كابلز Level 12',
                OnsEmojiAccess.friends => 'يتفتح مجانًا عند الصديق الصدوق Level 12',
                OnsEmojiAccess.seasonal => 'باكيج موسمي',
                OnsEmojiAccess.vip => '',
              };
              final actions = <String>[...pack.actions,
                if (isFree && pack.name == 'تحيات أونس') ...['🎲 النرد', '🎡 الروليت']];
              return Column(children: [
                Padding(padding: const EdgeInsets.all(12),
                  child: Text(hint, style: const TextStyle(color: gold))),
                Expanded(child: GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, childAspectRatio: 1.05,
                    crossAxisSpacing: 8, mainAxisSpacing: 8),
                  itemCount: actions.length,
                  itemBuilder: (ctx, index) {
                    final action = actions[index];
                    return Card(child: InkWell(
                      onTap: () {
                        if (!isFree) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text('$hint — لا يوجد شراء أو فتح فعلي حاليًا')));
                          return;
                        }
                        if (action == '🎲 النرد') {
                          final roll = rng.nextInt(6) + 1;
                          showDialog<void>(context: context, builder: (d) => AlertDialog(
                            title: const Text('🎲 نتيجة النرد'),
                            content: Text('$roll', textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 64, color: gold)),
                            actions: [TextButton(onPressed: () => Navigator.pop(d),
                              child: const Text('تمام'))]));
                        } else if (action == '🎡 الروليت') {
                          final number = rng.nextInt(10) + 1;
                          showDialog<void>(context: context, builder: (d) => AlertDialog(
                            title: const Text('🎡 روليت اجتماعي'),
                            content: Text('الرقم العشوائي: $number',
                              textAlign: TextAlign.center, style: const TextStyle(fontSize: 24)),
                            actions: [TextButton(onPressed: () => Navigator.pop(d),
                              child: const Text('تمام'))]));
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text('معاينة: $action • إرسال الإيموجي المتحرك قيد التطوير')));
                        }
                      },
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text(action.split(' ').first, style: const TextStyle(fontSize: 29)),
                        const SizedBox(height: 5),
                        Text(action, textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 11)),
                        if (!isFree) const Icon(Icons.lock_outline, size: 14, color: gold),
                      ]),
                    ));
                  },
                )),
              ]);
            }).toList())),
          ]),
        ),
      ),
    );
  }

  void _roomSheet(String title, List<(String, IconData, String)> entries) {
    showModalBottomSheet<void>(
      context: context, backgroundColor: panel, isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => SafeArea(child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(title, style: const TextStyle(color: gold, fontSize: 19,
            fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          GridView.builder(shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: entries.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4, mainAxisSpacing: 8, crossAxisSpacing: 8,
              childAspectRatio: 0.95),
            itemBuilder: (_, i) => InkWell(
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(entries[i].$3))),
              child: Container(
                decoration: BoxDecoration(color: dark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: gold.withValues(alpha: .35))),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(entries[i].$2, color: gold, size: 26),
                  const SizedBox(height: 6),
                  Text(entries[i].$1, textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 11)),
                ]))),
          ),
          const SizedBox(height: 12),
          TextButton(onPressed: () => Navigator.pop(ctx),
            child: const Text('إغلاق')),
        ]),
      )));
  }

  void _showRoomGifts() => _roomSheet('🎁 هدايا الغرفة • معاينة', [
    ('تاج', Icons.workspace_premium_outlined, 'إرسال الهدايا يحتاج محفظة وخادمًا'),
    ('تنين', Icons.auto_awesome, 'إرسال الهدايا يحتاج محفظة وخادمًا'),
    ('وردة', Icons.local_florist_outlined, 'إرسال الهدايا يحتاج محفظة وخادمًا'),
    ('ماسة', Icons.diamond_outlined, 'إرسال الهدايا يحتاج محفظة وخادمًا'),
    ('قصر', Icons.castle_outlined, 'إرسال الهدايا يحتاج محفظة وخادمًا'),
    ('نجمة', Icons.star_outline, 'إرسال الهدايا يحتاج محفظة وخادمًا'),
    ('قلب', Icons.favorite_outline, 'إرسال الهدايا يحتاج محفظة وخادمًا'),
    ('هدية', Icons.card_giftcard, 'إرسال الهدايا يحتاج محفظة وخادمًا'),
  ]);

  void _showRoomInfo() => _roomSheet('👑 معلومات المجلس', [
    ('الأعضاء', Icons.people_outline, 'قائمة الحضور تحتاج اتصالًا حقيقيًا'),
    ('المساهمة', Icons.emoji_events_outlined, 'المساهمة تحتاج هدايا موثقة'),
    ('المستويات', Icons.military_tech_outlined, 'المستويات تحتاج خادمًا'),
    ('العائلة', Icons.groups_outlined, 'العائلات قيد التطوير'),
  ]);

  void _showRoomAdmin() => _roomSheet('⚙️ إدارة المجلس', [
    ('المايكات', Icons.mic_outlined, 'غيّر عدد المايكات من زر الإعدادات بالأعلى'),
    ('قفل الغرفة', Icons.lock_outline, 'قفل الغرفة يحتاج خادمًا للتحقق'),
    ('كتم', Icons.volume_off_outlined, 'الكتم يحتاج صلاحيات خادم'),
    ('طرد', Icons.person_remove_outlined, 'الطرد يحتاج صلاحيات خادم'),
    ('منع الكتابة', Icons.chat_bubble_outline, 'المنع يحتاج صلاحيات خادم'),
    ('الموسيقى', Icons.music_note_outlined, 'تشغيل الموسيقى يحتاج تكامل صوتي'),
    ('الترحيب', Icons.waving_hand_outlined, 'الترحيب قيد التطوير'),
    ('بيانات الغرفة', Icons.edit_outlined, 'تعديل البيانات قيد التطوير'),
  ]);

  Widget _royalTopSeat(String symbol, String label, Color color) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 56, height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: panel,
          border: Border.all(color: color, width: 2),
        ),
        child: Text(symbol, style: const TextStyle(fontSize: 24)),
      ),
      const SizedBox(height: 5),
      Text(label, style: const TextStyle(fontSize: 11)),
    ],
  );

  Widget _micSeat(int index) => InkWell(
    borderRadius: BorderRadius.circular(18),
    onTap: () => OnsRoomProfileCard.showDemo(context, seat: index + 1),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
    Container(
      width: 58, height: 58,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(colors: [Color(0xFF4C2B65), Color(0xFF1B152A)]),
        border: Border.all(color: gold.withValues(alpha: 0.7), width: 1.5),
        boxShadow: [BoxShadow(color: violet.withValues(alpha: 0.2), blurRadius: 12)],
      ),
      child: const Icon(Icons.mic_off_outlined, color: gold, size: 24),
    ),
    const SizedBox(height: 6),
    Text('مقعد ${index + 1}', style: const TextStyle(fontSize: 11, color: Colors.white70)),
  ]));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.name, style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
        actions: [
          if (widget.isOwner) IconButton(
            key: const Key('copy-room-invite'),
            onPressed: _copyRoomCode,
            tooltip: 'نسخ رمز دعوة المجلس',
            icon: const Icon(Icons.share_outlined, color: gold),
          ),
          if (widget.isOwner) PopupMenuButton<String>(
            tooltip: 'إعدادات الروم التجريبية',
            icon: const Icon(Icons.settings, color: gold),
            onSelected: (value) {
              if (value == 'lover') { _toggleLoverMic(); return; }
              if (value.startsWith('mics:')) {
                final count = int.tryParse(value.substring(5));
                if (count != null) _setMicCount(count);
                return;
              }
              final level = int.tryParse(value);
              if (level != null) _setRoomLevel(level);
            },
            itemBuilder: (_) => [
              const PopupMenuItem(enabled: false, child: Text('المقاعد • معاينة محلية')),
              for (final count in OnsRoomInvite.allowedMicCounts)
                CheckedPopupMenuItem(
                  value: 'mics:$count',
                  checked: micCount == count,
                  child: Text('$count مايكات للضيوف'),
                ),
              const PopupMenuDivider(),
              const PopupMenuItem(enabled: false, child: Text('مستوى الروم • معاينة محلية')),
              for (final level in [1, 2, 3, 5, 10])
                PopupMenuItem(value: '$level', child: Text('مستوى $level')),
              PopupMenuItem(value: 'lover', enabled: roomLevel >= 3,
                child: Text(roomLevel < 3 ? 'مايك العشيق • يفتح عند مستوى 3'
                  : loverMicOpen ? 'إغلاق مايك العشيق' : 'فتح مايك العشيق')),
            ],
          ),
        ],
      ),
      body: SafeArea(child: Column(children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF49306C), Color(0xFF1D142A)]),
            border: Border.all(color: gold.withValues(alpha: 0.5)),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(children: [
            const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.castle_outlined, color: gold, size: 25),
              SizedBox(width: 10),
              Text('🐉  ✦  👑  ✦  🐉', style: TextStyle(fontSize: 20)),
              SizedBox(width: 10),
              Icon(Icons.castle_outlined, color: gold, size: 25),
            ]),
            const SizedBox(height: 8),
            Text(widget.name, textAlign: TextAlign.center,
              style: const TextStyle(color: gold, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(widget.isOwner ? 'أنت مالك المجلس على هذا الجهاز' : 'مجلس تجريبي',
              style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _royalTopSeat('👑', 'أونر الروم', gold),
            if (roomLevel >= 3) ...[
              const SizedBox(width: 24),
              InkWell(
                onTap: widget.isOwner ? _toggleLoverMic : null,
                child: _royalTopSeat(loverMicOpen ? '🎙️' : '🔒',
                  'مايك العشيق', const Color(0xFFCA86F5)),
              ),
            ],
          ]),
        ),
        Text('مستوى الروم $roomLevel • $micCount مايكات أساسية',
          style: const TextStyle(fontSize: 11, color: Colors.white70)),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('🎙️ المقاعد الملكية', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text('$micCount مقاعد', style: const TextStyle(color: gold)),
          ])),
        Expanded(child: GridView.builder(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4, mainAxisSpacing: 5, crossAxisSpacing: 6, childAspectRatio: 1.0),
          itemCount: micCount,
          itemBuilder: (_, index) => _micSeat(index),
        )),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          decoration: const BoxDecoration(color: panel,
            borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              InkWell(onTap: widget.isOwner ? _showRoomAdmin : _showRoomInfo, child: const Column(children: [Icon(Icons.music_note, color: gold), SizedBox(height: 5), Text('موسيقى', style: TextStyle(fontSize: 11))])),
              InkWell(onTap: _showRoomGifts, child: const Column(children: [Icon(Icons.card_giftcard, color: gold), SizedBox(height: 5), Text('هدايا', style: TextStyle(fontSize: 11))])),
              InkWell(onTap: _showEmojiPanel, child: const Column(children: [Icon(Icons.emoji_emotions_outlined, color: gold), SizedBox(height: 5), Text('إيموجي', style: TextStyle(fontSize: 11))])),
              InkWell(onTap: () => _roomSheet('💬 دردشة المجلس', [
                ('الرسائل', Icons.chat_bubble_outline, 'الدردشة الجماعية تحتاج خادمًا'),
                ('الترحيب', Icons.waving_hand_outlined, 'رسائل الترحيب قيد التطوير'),
                ('القواعد', Icons.rule_outlined, 'قواعد المجلس قيد التطوير'),
                ('الأعضاء', Icons.people_outline, 'الأعضاء الحقيقيون يحتاجون اتصالًا'),
              ]), child: const Column(children: [Icon(Icons.chat_bubble_outline, color: gold), SizedBox(height: 5), Text('دردشة', style: TextStyle(fontSize: 11))])),
              InkWell(onTap: widget.isOwner ? _showRoomAdmin : _showRoomInfo, child: Column(children: [const Icon(Icons.shield_outlined, color: gold), const SizedBox(height: 5), Text(widget.isOwner ? 'إدارة' : 'معلومات', style: const TextStyle(fontSize: 11))])),
            ]),
            const SizedBox(height: 10),
            OutlinedButton.icon(onPressed: _showDragonEntrance,
              icon: const Icon(Icons.auto_awesome), label: const Text('معاينة دخوليات وإطارات التنانين')),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: FilledButton.icon(
              onPressed: joiningVoice || widget.voiceSetupFailed ? null : _joinVoice,
              icon: const Icon(Icons.headset_mic),
              label: Text(joiningVoice ? 'لحظة… بنوصّلك بالمجلس'
                  : widget.voice != null ? 'دخول بالصوت' : 'دخول تجربة الصوت المباشر'),
            )),
            const SizedBox(height: 8),
            Text(widget.voice != null
                  ? 'دخول تلقائي • صاحب المجلس يتحدث والضيف يستمع في هذه الدفعة.'
                  : 'معاينة فقط • تجربة الصوت تحتاج رمزًا مؤقتًا يدويًا.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: Colors.white60)),

          ]),
        ),
      ])),
    );
  }

  // ignore: unused_element
  Widget _roomAction(IconData icon, String label) => InkWell(
    onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('$label: الواجهة جاهزة، والوظيفة الفعلية قيد التطوير'))),
    child: Column(children: [
      Icon(icon, color: gold),
      const SizedBox(height: 5),
      Text(label, style: const TextStyle(fontSize: 11)),
    ]),
  );

}

class DragonGiftPreview extends StatefulWidget {
  final String icon;
  final Color color;
  const DragonGiftPreview({required this.icon, required this.color, super.key});
  @override
  State<DragonGiftPreview> createState() => _DragonGiftPreviewState();
}
class _DragonGiftPreviewState extends State<DragonGiftPreview> with SingleTickerProviderStateMixin {
  late final AnimationController animation;
  @override
  void initState() {
    super.initState();
    animation = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat(reverse: true);
  }
  @override
  void dispose() {
    animation.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 260, height: 240,
    child: AnimatedBuilder(animation: animation, builder: (context, child) {
      final t = Curves.easeInOut.transform(animation.value);
      return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        SizedBox(height: 175, child: Stack(alignment: Alignment.center, children: [
          Container(width: 115 + t * 60, height: 115 + t * 60,
            decoration: BoxDecoration(shape: BoxShape.circle,
              border: Border.all(color: widget.color.withValues(alpha: 0.3 + 0.65 * t), width: 2 + t * 3),
              boxShadow: [BoxShadow(color: widget.color.withValues(alpha: 0.2 + t * 0.3), blurRadius: 15 + t * 30)])),
          Transform.translate(offset: Offset(0, -12 * t),
            child: Transform.scale(scale: 0.9 + t * 0.25,
              child: Text(widget.icon, style: const TextStyle(fontSize: 90)))),
        ])),
        const SizedBox(height: 8),
        const Text('نموذج حركة أولي • المؤثر السينمائي والصوت لاحقًا',
          textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.white60)),
      ]);
    }),
  );
}

class DragonRankFrame extends StatefulWidget {
  final int rank;
  final double size;
  const DragonRankFrame({required this.rank, this.size = 120, super.key});
  @override
  State<DragonRankFrame> createState() => _DragonRankFrameState();
}
class _DragonRankFrameState extends State<DragonRankFrame> with SingleTickerProviderStateMixin {
  late final AnimationController animation;
  static const colors = [
    Color(0xFFB0BEC5), Color(0xFF42A5F5), Color(0xFFAB47BC),
    Color(0xFFFFCA28), Color(0xFFEF5350), Color(0xFFFFD54F),
  ];
  @override
  void initState() {
    super.initState();
    animation = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..repeat(reverse: true);
  }
  @override
  void dispose() { animation.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (context, _) {
      final t = Curves.easeInOut.transform(animation.value);
      final rankIndex = widget.rank < 0 ? 0 : (widget.rank > 5 ? 5 : widget.rank);
      final c = colors[rankIndex];
      return SizedBox(width: widget.size + 24, height: widget.size + 30,
        child: Stack(alignment: Alignment.center, children: [
          Container(width: widget.size + t * 12, height: widget.size + t * 12,
            decoration: BoxDecoration(shape: BoxShape.circle,
              gradient: RadialGradient(colors: [c.withValues(alpha: 0.36), dark]),
              border: Border.all(color: c.withValues(alpha: 0.5 + t * 0.5), width: 2.5),
              boxShadow: [BoxShadow(color: c.withValues(alpha: 0.15 + t * 0.35), blurRadius: 14 + t * 24)])),
          Transform.translate(offset: Offset(0, -5 * t),
            child: Text('🐉', style: TextStyle(fontSize: widget.size * 0.48))),
          Positioned(top: 0, child: Text('✦', style: TextStyle(color: c, fontSize: 21 + t * 9))),
          Positioned(bottom: 0, child: Text('⚜️  ✦  ⚜️', style: TextStyle(color: c, fontSize: 15 + t * 3))),
        ]),
      );
    },
  );
}
