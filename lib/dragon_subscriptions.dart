import 'package:flutter/material.dart';

/// Dragon memberships are separate from cumulative-recharge VIP status.
/// This is a catalogue and renewal-policy preview, NOT a payment implementation.
class DragonSubscriptionPolicy {
  static const names = <String>[
    'التنين الفضي', 'التنين الأزرق', 'التنين البنفسجي',
    'التنين الذهبي', 'التنين القرمزي', 'التنين الإمبراطوري',
  ];
  static const prices = <int>[200000, 1000000, 5000000, 15000000, 30000000, 60000000];
  static const duration = Duration(days: 30);

  static int renewalReward({required int rank, required bool previouslySubscribed}) {
    if (rank < 0 || rank >= prices.length) {
      throw RangeError.range(rank, 0, prices.length - 1, 'rank');
    }
    return previouslySubscribed ? prices[rank] ~/ 2 : 0;
  }

  /// Historical subscriptions count even after expiration.
  static bool eligibleForRenewalReward(int completedPriorPurchases) =>
      completedPriorPurchases > 0;
}

class DragonSubscriptionsScreen extends StatefulWidget {
  const DragonSubscriptionsScreen({super.key});

  @override
  State<DragonSubscriptionsScreen> createState() => _DragonSubscriptionsScreenState();
}

class _DragonSubscriptionsScreenState extends State<DragonSubscriptionsScreen> {
  int selectedRank = 0;
  bool hasPriorSubscription = false;
  static const accent = Color(0xFFD5B36A);
  static const colors = <Color>[
    Color(0xFFB0BEC5), Color(0xFF42A5F5), Color(0xFFAB47BC),
    Color(0xFFFFCA28), Color(0xFFEF5350), Color(0xFFFFD54F),
  ];

  String format(int value) => value.toString().replaceAllMapped(
    RegExp(r'\\B(?=(\\d{3})+(?!\\d))'), (m) => ',',
  );

  @override
  Widget build(BuildContext context) {
    final price = DragonSubscriptionPolicy.prices[selectedRank];
    final reward = DragonSubscriptionPolicy.renewalReward(
      rank: selectedRank, previouslySubscribed: hasPriorSubscription,
    );
    final color = colors[selectedRank];
    return Scaffold(
      appBar: AppBar(title: const Text('🐉 عضويات التنانين')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF41285C), Color(0xFF171020)]),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accent),
          ),
          child: const Column(children: [
            Text('🐉', style: TextStyle(fontSize: 54)),
            Text('مجلس التنانين', style: TextStyle(fontSize: 23, color: accent, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('كل عضوية مدتها 30 يومًا • مستقلة عن نظام VIP',
              textAlign: TextAlign.center),
          ]),
        ),
        const SizedBox(height: 14),
        const Text('اختار رتبتك', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        ...List.generate(DragonSubscriptionPolicy.names.length, (i) => Card(
          child: RadioListTile<int>(
            value: i, groupValue: selectedRank,
            activeColor: colors[i],
            onChanged: (value) => setState(() => selectedRank = value ?? 0),
            title: Text(DragonSubscriptionPolicy.names[i], style: TextStyle(color: colors[i])),
            subtitle: Text('${format(DragonSubscriptionPolicy.prices[i])} ماسة / 30 يوم'),
            secondary: const Text('🐉', style: TextStyle(fontSize: 28)),
          ),
        )),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            border: Border.all(color: color),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(children: [
            Text(DragonSubscriptionPolicy.names[selectedRank],
              style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('سعر الاشتراك: ${format(price)} ماسة'),
            const SizedBox(height: 10),
            SwitchListTile(
              title: const Text('سبق لي الاشتراك في رتبة تنين'),
              subtitle: const Text('للمعاينة فقط، حتى لو العضوية القديمة انتهت'),
              value: hasPriorSubscription,
              onChanged: (value) => setState(() => hasPriorSubscription = value),
            ),
            Text('مكافأة ${hasPriorSubscription ? 'التجديد' : 'أول اشتراك'}: ${format(reward)}',
              style: const TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 17)),
            const SizedBox(height: 10),
            const Text('مكافآت التجديد تُستخدم للهدايا والإيموجيات المدفوعة فقط، ولا تُستخدم لتجديد العضوية.',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
          ]),
        ),
        const SizedBox(height: 14),
        const Card(child: Padding(
          padding: EdgeInsets.all(14),
          child: Text(
            'نموذج توضيحي فقط: لا يتم خصم ماس أو إضافة رصيد حقيقي هنا. '
            'الشراء والتجديد وصرف المكافأة يجب تنفيذها على خادم آمن مع سجل معاملات، '
            'ومنع تكرار المكافأة لنفس عملية الدفع.',
            textAlign: TextAlign.center,
          ),
        )),
      ]),
    );
  }
}
