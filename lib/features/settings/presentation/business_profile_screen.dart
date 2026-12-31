import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/status_tone.dart';
import '../../../core/widgets/app_message.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/settings_repository.dart';

/// Edits the business details printed on receipts. Every field is optional.
class BusinessProfileScreen extends StatefulWidget {
  const BusinessProfileScreen({super.key});

  @override
  State<BusinessProfileScreen> createState() => _BusinessProfileScreenState();
}

class _BusinessProfileScreenState extends State<BusinessProfileScreen> {
  final SettingsRepository _repository = SettingsRepository();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _address = TextEditingController();
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final settings = await _repository.loadSettings();
    if (!mounted) return;
    _name.text = settings.businessName;
    _email.text = settings.businessEmail;
    _phone.text = settings.businessPhone;
    _address.text = settings.businessAddress;
    setState(() => _isLoading = false);
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      await _repository.saveSettings(
        AppSettings(
          businessName: _name.text.trim(),
          businessEmail: _email.text.trim(),
          businessPhone: _phone.text.trim(),
          businessAddress: _address.text.trim(),
        ),
      );
      if (!mounted) return;
      showAppMessage(
        context,
        'Business profile saved',
        tone: StatusTone.success,
      );
      Navigator.pop(context);
    } catch (error) {
      debugPrint('Saving business profile failed: $error');
      if (!mounted) return;
      setState(() => _isSaving = false);
      showAppMessage(
        context,
        'Your profile was not saved. Please try again.',
        tone: StatusTone.danger,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Business profile')),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Text(
                    'These details appear on your receipts.',
                    style: AppTextStyles.body.muted(context),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Business name',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Phone'),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _address,
                    textCapitalization: TextCapitalization.words,
                    minLines: 2,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Address'),
                  ),
                  const SizedBox(height: 28),
                  PrimaryButton(
                    label: 'Save profile',
                    isLoading: _isSaving,
                    onPressed: _save,
                  ),
                ],
              ),
      ),
    );
  }
}
