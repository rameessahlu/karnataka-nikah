import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/api.dart';
import '../../data/models.dart';
import '../common.dart';
import 'admin_profile.dart';

/// The Rishta Coordinator adds a verified profile (and its login), or edits one.
class ProfileForm extends StatefulWidget {
  const ProfileForm({super.key, this.existing});
  final Profile? existing;
  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final _form = GlobalKey<FormState>();
  final _c = <String, TextEditingController>{};
  String _gender = 'female';
  String _marital = 'never_married';
  DateTime? _dob;
  bool _verified = false;
  bool _busy = false;

  bool get _isNew => widget.existing == null;

  static const _profileFields = [
    'name', 'heightCm', 'sect', 'community', 'motherTongue', 'education', 'occupation', 'income',
    'city', 'district', 'religiousPractice', 'familyDetails', 'about', 'partnerPreferences',
  ];
  static const _privateFields = ['phone', 'guardianName', 'guardianRelation', 'guardianPhone', 'idCheckNote', 'notes'];

  TextEditingController c(String k) => _c.putIfAbsent(k, TextEditingController.new);

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    if (p != null) {
      for (final k in _profileFields) {
        c(k).text = '${p.data[k] ?? ''}';
      }
      _gender = p.gender;
      _marital = p.maritalStatus.isEmpty ? 'never_married' : p.maritalStatus;
      _dob = p.dob;
      Api.privateOf(p.id).then((d) {
        for (final k in _privateFields) {
          c(k).text = d[k] as String? ?? '';
        }
      });
    }
  }

  String _dobString() =>
      '${_dob!.year.toString().padLeft(4, '0')}-${_dob!.month.toString().padLeft(2, '0')}-${_dob!.day.toString().padLeft(2, '0')}';

  Future<void> _save() async {
    final l = context.l;
    if (!_form.currentState!.validate() || _dob == null) {
      if (_dob == null) toast(context, '${l.fieldDob}: ${l.requiredField}');
      return;
    }
    final minAge = _gender == 'male' ? 21 : 18;
    if (ageFrom(_dob!) < minAge) {
      toast(context, '${l.fieldAge}: $minAge+');
      return;
    }
    setState(() => _busy = true);
    try {
      final profile = {for (final k in _profileFields) k: c(k).text.trim()}
        ..['gender'] = _gender
        ..['maritalStatus'] = _marital;
      final priv = {for (final k in _privateFields) k: c(k).text.trim()};
      if (_isNew) {
        final r = await Api.call('createMember', {
          'username': c('username').text.trim().toLowerCase(),
          'verified': _verified,
          'profile': {...profile, 'dob': _dobString()},
          'private': priv,
        });
        if (!mounted) return;
        await showLoginDialog(context, r['username'] as String, r['password'] as String, priv['phone']!);
        if (mounted) Navigator.pop(context);
      } else {
        final id = widget.existing!.id;
        final h = int.tryParse(profile['heightCm'] as String);
        final batch = Api.db.batch()
          ..update(Api.db.doc('profiles/$id'), {
            ...profile,
            'heightCm': h,
            'dob': Timestamp.fromDate(DateTime.utc(_dob!.year, _dob!.month, _dob!.day)),
            'updatedAt': FieldValue.serverTimestamp(),
          })
          ..update(Api.db.doc('private/$id'), priv);
        await batch.commit();
        if (mounted) {
          toast(context, l.saved);
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) toast(context, errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(String key, String label, {bool required = false, int lines = 1, TextInputType? type, String? hint}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          key: Key('f_$key'),
          controller: c(key),
          minLines: lines,
          maxLines: lines == 1 ? 1 : lines + 3,
          keyboardType: type,
          decoration: InputDecoration(labelText: required ? '$label *' : label, helperText: hint),
          validator: required ? (v) => (v == null || v.trim().isEmpty) ? context.l.requiredField : null : null,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? l.addProfile : l.editProfile)),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          if (_isNew)
            _field('username', l.username, required: true, hint: l.usernameHint),
          _field('name', l.fieldName, required: true),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'female', label: Text(l.female)),
              ButtonSegment(value: 'male', label: Text(l.male)),
            ],
            selected: {_gender},
            onSelectionChanged: _isNew ? (s) => setState(() => _gender = s.first) : null,
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('${l.fieldDob} *'),
            subtitle: Text(_dob == null ? l.notSet : _dobString()),
            trailing: const Icon(Icons.calendar_month),
            onTap: () async {
              final now = DateTime.now();
              final d = await showDatePicker(
                context: context,
                initialDate: _dob ?? DateTime(now.year - 24),
                firstDate: DateTime(now.year - 80),
                lastDate: DateTime(now.year - 18, now.month, now.day),
                initialEntryMode: DatePickerEntryMode.input,
              );
              if (d != null) setState(() => _dob = d);
            },
          ),
          DropdownButtonFormField<String>(
            initialValue: _marital,
            decoration: InputDecoration(labelText: l.fieldMaritalStatus),
            items: [for (final m in maritalStatuses) DropdownMenuItem(value: m, child: Text(maritalLabel(l, m)))],
            onChanged: (v) => setState(() => _marital = v ?? _marital),
          ),
          const SizedBox(height: 12),
          _field('heightCm', '${l.fieldHeight} (cm)', type: TextInputType.number),
          _field('city', l.fieldCity, required: true),
          _field('district', l.fieldDistrict),
          _field('sect', l.fieldSect),
          _field('community', l.fieldCommunity),
          _field('motherTongue', l.fieldMotherTongue),
          _field('education', l.fieldEducation),
          _field('occupation', l.fieldOccupation),
          _field('income', l.fieldIncome),
          _field('religiousPractice', l.fieldReligious, lines: 2),
          _field('familyDetails', l.fieldFamily, lines: 3),
          _field('about', l.fieldAbout, lines: 3),
          _field('partnerPreferences', l.fieldPartner, lines: 3),
          const Divider(height: 32),
          Text(l.privateSection, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          _field('phone', l.phone, required: true, type: TextInputType.phone),
          _field('guardianName', l.guardianName),
          _field('guardianRelation', l.guardianRelation),
          _field('guardianPhone', l.guardianPhone, type: TextInputType.phone),
          _field('idCheckNote', l.idCheckNote),
          _field('notes', l.notes, lines: 2),
          if (_isNew)
            CheckboxListTile(
              key: const Key('verified'),
              contentPadding: EdgeInsets.zero,
              value: _verified,
              onChanged: (v) => setState(() => _verified = v ?? false),
              title: Text(l.verifiedCheck),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('saveProfile'),
            onPressed: _busy || (_isNew && !_verified) ? null : _save,
            child: Padding(padding: const EdgeInsets.all(12), child: Text(l.save)),
          ),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }
}
