import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/api.dart';
import '../../data/models.dart';
import '../common.dart';
import '../profile_view.dart';

/// Free-period end date, fee, and support WhatsApp number.
class AdminSettingsTab extends StatelessWidget {
  const AdminSettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final ref = Api.db.doc('config/app');
    return StreamBuilder<AppConfig>(
      stream: Api.config(),
      builder: (c, snap) {
        if (snap.hasError) return Message(errorText(context, snap.error!));
        if (!snap.hasData) return const Busy();
        final cfg = snap.data!;
        return ListView(padding: const EdgeInsets.all(12), children: [
          ListTile(
            leading: const Icon(Icons.event),
            title: Text(l.freeUntil),
            subtitle: Text(cfg.freeUntil == null ? l.notSet : formatDate(context, cfg.freeUntil!)),
            trailing: TextButton(
              child: Text(l.pickDate),
              onPressed: () async {
                final now = DateTime.now();
                final d = await showDatePicker(
                  context: context,
                  initialDate: cfg.freeUntil ?? DateTime(now.year, now.month + 6, now.day),
                  firstDate: DateTime(now.year - 1),
                  lastDate: DateTime(now.year + 5),
                );
                if (d != null) {
                  // End of that day.
                  await ref.set({'freeUntil': Timestamp.fromDate(DateTime(d.year, d.month, d.day, 23, 59))},
                      SetOptions(merge: true));
                }
              },
            ),
          ),
          _EditTile(
            icon: Icons.currency_rupee,
            label: l.connectFee,
            value: '${cfg.connectFeeInr}',
            number: true,
            onSave: (v) => ref.set({'connectFeeInr': int.tryParse(v) ?? 100}, SetOptions(merge: true)),
          ),
          _EditTile(
            icon: Icons.chat,
            label: l.supportNumber,
            value: cfg.supportWhatsApp,
            number: true,
            onSave: (v) => ref.set({'supportWhatsApp': v.trim()}, SetOptions(merge: true)),
          ),
        ]);
      },
    );
  }
}

class _EditTile extends StatelessWidget {
  const _EditTile({required this.icon, required this.label, required this.value, required this.onSave, this.number = false});
  final IconData icon;
  final String label;
  final String value;
  final bool number;
  final Future<void> Function(String) onSave;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value.isEmpty ? l.notSet : value),
      trailing: const Icon(Icons.edit),
      onTap: () async {
        final c = TextEditingController(text: value);
        final ok = await showDialog<bool>(
          context: context,
          builder: (d) => AlertDialog(
            title: Text(label),
            content: TextField(
              controller: c,
              keyboardType: number ? TextInputType.number : TextInputType.text,
              autofocus: true,
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.cancel)),
              FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(l.save)),
            ],
          ),
        );
        if (ok == true) await onSave(c.text);
      },
    );
  }
}
