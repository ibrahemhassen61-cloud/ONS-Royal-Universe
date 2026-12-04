/// Noble (النبيل) is a six-tier subscription, separate from VIP and gifting.
/// These are proposed entitlements; server verification is mandatory.
class OnsNoblePolicy {
  static const ranks = <String>[
    'الفارس', 'الدوق', 'اللورد', 'الإمبراطور', 'السلطان', 'الملك الأعظم',
  ];
  static const features = <String>[
    'شارة النبيل', 'إيموجي حصري', 'قائمة الزوار',
    'هدية النبيل', 'ماسة النبيل', 'تأثير النبيل',
    'تأثيرات التفعيل', 'بطاقة الملف الخاصة بالنبيل', 'إطار النبيل',
    'ظل الكتابة', 'مصاصة', 'خلفية منشور المنتدى المتحركة',
    'أيقونة المايك الذهبية', 'خلفية الغرفة', 'مركبة النبيل',
    'الحماية من طرد المشرف العادي', 'غير مرئي', 'لون حصري للاسم',
  ];
  static List<String> unlockedFeatures(int rank) {
    if (rank < 0 || rank >= ranks.length) return const [];
    return List.unmodifiable(features.take((rank + 1) * 3));
  }
  static bool canUseInvisible({required int rank, required bool active}) =>
      active && rank == 5;
}

/// Never use client-side rank or visibility flags as authorization.
/// The backend must authenticate identity, verify rank and password access,
/// and atomically remove unauthorized room sessions on password changes.
class OnsRoomAccessPolicy {
  static bool canEnter({
    required bool passwordProtected,
    required bool validPassword,
  }) => !passwordProtected || validPassword;

  /// A new password lock invalidates every existing session that has not
  /// independently verified the current lock revision, including invisible users.
  static bool mustRemoveSession({
    required bool passwordProtected,
    required bool verifiedCurrentPasswordRevision,
  }) => passwordProtected && !verifiedCurrentPasswordRevision;

  /// Invisibility only affects ordinary member lists, never moderation views.
  static bool showInMemberList({
    required bool invisibleEnabled,
    required bool isModeratorViewer,
  }) => !invisibleEnabled || isModeratorViewer;
}
