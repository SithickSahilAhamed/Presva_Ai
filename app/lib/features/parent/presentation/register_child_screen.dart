import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_client.dart';
import '../../../core/auth/current_user_provider.dart';

const _presetAvatars = ['preset-1', 'preset-2', 'preset-3', 'preset-4'];
const _consentPolicyVersion = 'v1-draft';
const _retentionOptions = [30, 60, 90, 180];

class RegisterChildScreen extends ConsumerStatefulWidget {
  const RegisterChildScreen({super.key});

  @override
  ConsumerState<RegisterChildScreen> createState() => _RegisterChildScreenState();
}

class _RegisterChildScreenState extends ConsumerState<RegisterChildScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  DateTime? _dateOfBirth;
  String _avatarKey = _presetAvatars.first;

  bool _consentDataCollection = false;
  bool _consentAiInteraction = false;
  bool _consentVoiceRecording = false;
  bool _consentMediaStorage = false;
  int _retentionDays = 90;
  bool _guardianAffirmed = false;

  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool get _ageWarning {
    if (_dateOfBirth == null) return false;
    final age = DateTime.now().difference(_dateOfBirth!).inDays / 365.25;
    return age < 5 || age > 12;
  }

  bool get _canSubmit =>
      _dateOfBirth != null && _consentDataCollection && _guardianAffirmed && !_isSubmitting;

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 8, now.month, now.day),
      firstDate: DateTime(now.year - 18),
      lastDate: now,
    );
    if (picked != null) setState(() => _dateOfBirth = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || !_canSubmit) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final scopes = <String>[
      'DATA_COLLECTION',
      if (_consentAiInteraction) 'AI_INTERACTION',
      if (_consentVoiceRecording) 'VOICE_RECORDING',
      if (_consentMediaStorage) 'MEDIA_STORAGE',
    ];

    try {
      final dio = ref.read(apiClientProvider);
      await dio.post('/children', data: {
        'name': _nameController.text.trim(),
        'dateOfBirth': _dateOfBirth!.toIso8601String(),
        'avatarUrl': _avatarKey,
        'consent': {
          'scopes': scopes,
          'retentionDays': _retentionDays,
          'policyVersion': _consentPolicyVersion,
        },
      });

      ref.invalidate(currentUserProvider);
      if (mounted) context.go('/parent');
    } catch (e) {
      setState(() => _errorMessage = 'Could not register child: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register Child')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Child details', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Name'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(_dateOfBirth == null
                        ? 'Date of birth'
                        : 'Date of birth: ${_dateOfBirth!.toLocal().toString().split(' ').first}'),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: _pickDateOfBirth,
                  ),
                  if (_ageWarning)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Heads up: PRESVA is designed for ages ~5-12.',
                        style: TextStyle(color: Colors.orange),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text('Avatar', style: Theme.of(context).textTheme.bodyMedium),
                  Wrap(
                    spacing: 8,
                    children: _presetAvatars.map((key) {
                      return ChoiceChip(
                        label: Text(key),
                        selected: _avatarKey == key,
                        onSelected: (_) => setState(() => _avatarKey = key),
                      );
                    }).toList(),
                  ),
                  const Divider(height: 32),
                  Text('Consent', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  const Text(
                    'These permissions apply now and to features that ship later, '
                    'so you only need to consent once.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Data collection (required)'),
                    subtitle: const Text('Basic profile and activity data needed for the app to function.'),
                    value: _consentDataCollection,
                    onChanged: (v) => setState(() => _consentDataCollection = v ?? false),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('AI companion interaction'),
                    value: _consentAiInteraction,
                    onChanged: (v) => setState(() => _consentAiInteraction = v ?? false),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Voice recording'),
                    value: _consentVoiceRecording,
                    onChanged: (v) => setState(() => _consentVoiceRecording = v ?? false),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Media storage'),
                    value: _consentMediaStorage,
                    onChanged: (v) => setState(() => _consentMediaStorage = v ?? false),
                  ),
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: const Text('Advanced: data retention'),
                    children: [
                      DropdownButtonFormField<int>(
                        value: _retentionDays,
                        items: _retentionOptions
                            .map((d) => DropdownMenuItem(value: d, child: Text('$d days')))
                            .toList(),
                        onChanged: (v) => setState(() => _retentionDays = v ?? 90),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('I confirm I am this child\'s parent/legal guardian and consent to the above.'),
                    value: _guardianAffirmed,
                    onChanged: (v) => setState(() => _guardianAffirmed = v ?? false),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _canSubmit ? _submit : null,
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Register Child'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
