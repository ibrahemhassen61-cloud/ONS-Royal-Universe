import 'package:flutter/material.dart';

enum OnsEmojiAccess { free, paid, couples, friends, vip, seasonal }

class OnsEmojiPack {
  final String name;
  final OnsEmojiAccess access;
  final List<String> actions;
  const OnsEmojiPack(this.name, this.access, this.actions);
}

/// All packs use the SAME two ONS dragon mascots; only their expressions,
/// gestures and seasonal props change. Actual animation assets come later.
const onsEmojiPacks = <OnsEmojiPack>[
  OnsEmojiPack('تحيات أونس', OnsEmojiAccess.free,
    ['👋 Hello', '🙌 High Five', '😲 مستغرب', '😂 بيضحك', '🥳 فرحان', '🙏 شكرًا']),
  OnsEmojiPack('مشاعر أونس', OnsEmojiAccess.free,
    ['😭 بيعيط', '😘 بوسة', '🤗 حضن', '😴 نايم', '😎 روش', '😡 غضبان']),
  OnsEmojiPack('الملكي 1', OnsEmojiAccess.paid,
    ['😂 ضحك', '💕 حب', '😭 دموع', '🎮 لعب', '💃 رقص', '😲 دهشة']),
  OnsEmojiPack('الملكي 2', OnsEmojiAccess.paid,
    ['😘 بوسة', '🤗 حضن', '🤣 مقلب', '😴 نوم', '🎁 هدية', '🥳 حفلة']),
  OnsEmojiPack('الملكي 3', OnsEmojiAccess.paid,
    ['😡 غضب', '😂 ضحك', '💌 رسالة', '🎲 لعب', '😱 صدمة', '❤️ قلب']),
  OnsEmojiPack('الملكي 4', OnsEmojiAccess.paid,
    ['🥰 حب', '😢 حزن', '🎉 احتفال', '😎 ثقة', '🙈 كسوف', '🔥 نار']),
  OnsEmojiPack('الملكي 5', OnsEmojiAccess.paid,
    ['🤝 سلام', '🤣 ضحك', '💋 بوسة', '🏆 فوز', '🥺 رجاء', '🎂 عيد ميلاد']),
  OnsEmojiPack('الملكي 6', OnsEmojiAccess.paid,
    ['💞 حضن', '😴 نوم', '😂 هزار', '🕺 رقص', '🎁 مفاجأة', '👑 تاج']),
  OnsEmojiPack('الملكي 7', OnsEmojiAccess.paid,
    ['😍 إعجاب', '😭 دموع', '🎮 لعب', '🤗 حضن', '🥳 فرحة', '✨ سحر']),
  OnsEmojiPack('كابلز المستوى 12', OnsEmojiAccess.couples,
    ['💗 قلبين', '💋 بوسة', '🤗 حضن', '🌹 وردة', '🥰 حب', '💍 عهد']),
  OnsEmojiPack('الصديق الصدوق المستوى 12', OnsEmojiAccess.friends,
    ['🤝 صداقة', '🙌 هاي فايف', '😂 ضحك', '🎮 لعب', '🎁 هدية', '🏆 فوز']),
  OnsEmojiPack('VIP', OnsEmojiAccess.vip,
    ['👑 تحية ملكية', '✨ لمعان', '😎 فخامة', '💎 ماسة', '🥳 احتفال', '🔥 تنين']),
  OnsEmojiPack('رمضان والعيد', OnsEmojiAccess.seasonal,
    ['🌙 رمضان كريم', '🏮 فانوس', '🕌 تراويح', '🤲 دعاء', '🎊 عيد مبارك', '🎁 عيدية']),
];

bool canUseOnsEmoji(OnsEmojiAccess access, {
  required bool purchased,
  required int couplesLevel,
  required int friendsLevel,
  required bool vipActive,
  required bool seasonalAvailable,
}) {
  switch (access) {
    case OnsEmojiAccess.free: return true;
    case OnsEmojiAccess.paid: return purchased;
    case OnsEmojiAccess.couples: return couplesLevel >= 12;
    case OnsEmojiAccess.friends: return friendsLevel >= 12;
    case OnsEmojiAccess.vip: return vipActive;
    case OnsEmojiAccess.seasonal: return seasonalAvailable;
  }
}

class OnsEmojiCatalogueScreen extends StatelessWidget {
  const OnsEmojiCatalogueScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('🐉 إيموجيات أُنس')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('شخصيتان ثابتتان: تنين أُنس وتنينـة أُنس',
        style: TextStyle(color: Color(0xFFD5B36A), fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('معاينة فهرس الحركات فقط. الصور المتحركة والشراء والمستويات الحقيقية لم تُربط بعد.',
        style: TextStyle(color: Colors.white70)),
      const SizedBox(height: 16),
      ...onsEmojiPacks.map((pack) {
        final label = switch (pack.access) {
          OnsEmojiAccess.free => 'مجاني',
          OnsEmojiAccess.paid => 'بالماس • السعر لاحقًا',
          OnsEmojiAccess.couples => 'يفتح مجانًا عند كابلز 12',
          OnsEmojiAccess.friends => 'يفتح مجانًا عند صديق صدوق 12',
          OnsEmojiAccess.vip => 'متاح خلال اشتراك VIP النشط',
          OnsEmojiAccess.seasonal => 'موسمي • رمضان والعيد',
        };
        return Card(child: ExpansionTile(
          leading: const Text('🐉', style: TextStyle(fontSize: 26)),
          title: Text(pack.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(label, style: const TextStyle(color: Color(0xFFD5B36A), fontSize: 12)),
          children: [
            Padding(padding: const EdgeInsets.all(12),
              child: Wrap(spacing: 8, runSpacing: 8,
                children: pack.actions.map((action) => Chip(label: Text(action))).toList())),
          ],
        ));
      }),
    ]),
  );
}
