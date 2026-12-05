import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OnsAccountId {
  const OnsAccountId(this.displayId, this.baseId, this.vipExpiresAtMs);
  final String displayId;
  final String baseId;
  final int? vipExpiresAtMs;
}

abstract interface class OnsAccountIdSource {
  Future<OnsAccountId> getDisplayId();
}

class OnsAccountIdLabel extends StatelessWidget {
  const OnsAccountIdLabel({this.request, super.key});
  final Future<OnsAccountId>? request;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<OnsAccountId>(
      future: request,
      builder: (context, snapshot) {
        final id = snapshot.data;
        if (id == null) {
          final label = snapshot.connectionState == ConnectionState.waiting
              ? 'جاري جلب ID أُنس…'
              : snapshot.hasError
              ? 'رقم أُنس مش متاح دلوقتي'
              : 'رقم أُنس يظهر بعد ربط الخدمة';
          return Text(
            label,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 11, color: Colors.white70),
          );
        }
        return Tooltip(
          message: 'نسخ رقم أُنس',
          child: InkWell(
            onTap: () async {
              await Clipboard.setData(ClipboardData(text: id.displayId));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم نسخ رقم أُنس')),
                );
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                'ONS ID: ${id.displayId}',
                textDirection: TextDirection.ltr,
                style: const TextStyle(fontSize: 12, color: Color(0xFFFFE082)),
              ),
            ),
          ),
        );
      },
    );
  }
}
