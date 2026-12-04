import 'package:flutter/material.dart';

import 'theme.dart';

/// Mandatory post-login step: the customer must confirm a valid phone number
/// and delivery address before using the app (like delivery apps do).
class ProfileRequiredScreen extends StatefulWidget {
  final String initialName;
  final String initialPhone;
  final String initialAddress;
  final Future<void> Function({
    required String name,
    required String phone,
    required String address,
  }) onConfirm;

  const ProfileRequiredScreen({
    super.key,
    required this.initialName,
    required this.initialPhone,
    required this.initialAddress,
    required this.onConfirm,
  });

  @override
  State<ProfileRequiredScreen> createState() => _ProfileRequiredScreenState();
}

class _ProfileRequiredScreenState extends State<ProfileRequiredScreen> {
  late final TextEditingController _nameController =
      TextEditingController(text: widget.initialName);
  late final TextEditingController _phoneController =
      TextEditingController(text: widget.initialPhone);
  late final TextEditingController _addressController =
      TextEditingController(text: widget.initialAddress);
  bool _confirming = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  String? _phoneError(String raw) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    final normalized = raw
        .replaceAll(RegExp(r'[\s\-()]'), '')
        .replaceAllMapped(RegExp('[٠-٩]'), (m) {
      final match = m[0];
      if (match == null || match.isEmpty) return match ?? '';
      return arabic.indexOf(match).toString();
    });
    var digits = normalized.startsWith('+20')
        ? normalized.substring(3)
        : normalized.replaceFirst(RegExp(r'^20'), '');
    if (!digits.startsWith('0')) digits = '0$digits';
    if (RegExp(r'^01[0125]\d{8}$').hasMatch(digits)) return null;
    return 'اكتب رقم موبايل مصري صحيح مثل 01012345678';
  }

  String? _addressError(String raw) {
    if (raw.trim().length < 5) {
      return 'اكتب عنوان واضح: الشارع، رقم العمارة، الدور، علامة مميزة.';
    }
    return null;
  }

  void _goToConfirm() {
    FocusScope.of(context).unfocus();
    final phoneErr = _phoneError(_phoneController.text);
    final addressErr = _addressError(_addressController.text);
    if (phoneErr != null || addressErr != null) {
      setState(() => _error = phoneErr ?? addressErr);
      return;
    }
    setState(() {
      _error = null;
      _confirming = true;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onConfirm(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'تعذر حفظ البيانات. تحقق من الاتصال ثم أعد المحاولة.';
      });
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: dark ? espressoBg : const Color(0xFF4C0203),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
                decoration: BoxDecoration(
                  color: dark ? espressoCard : const Color(0xFFFFFCF7),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: dark
                        ? const Color(0xFF5A4038)
                        : const Color(0xFFE3BE79),
                    width: 1.4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: dark ? .35 : .22),
                      blurRadius: 26,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: _confirming
                    ? _buildConfirm(cs, dark)
                    : _buildForm(cs, dark),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ColorScheme cs, String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 46,
            height: 3.5,
            decoration: BoxDecoration(
              color: brandRed,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w900,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5,
            height: 1.6,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  Widget _buildForm(ColorScheme cs, bool dark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeader(
          cs,
          'أكمل بياناتك للمتابعة',
          'لازم نعرف رقم موبايل وعنوان التوصيل قبل إتمام أي طلب.',
        ),
        _field(
          controller: _nameController,
          hint: 'الاسم (اختياري)',
          icon: Icons.person_outline_rounded,
          cs: cs,
          dark: dark,
        ),
        const SizedBox(height: 12),
        _field(
          controller: _phoneController,
          hint: 'رقم الموبايل مثل 01012345678',
          icon: Icons.phone_iphone_rounded,
          cs: cs,
          dark: dark,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
        ),
        const SizedBox(height: 12),
        _field(
          controller: _addressController,
          hint:
              'العنوان بالتفصيل: المنطقة، الشارع، رقم العمارة، الدور، علامة مميزة',
          icon: Icons.location_on_outlined,
          cs: cs,
          dark: dark,
          maxLines: 3,
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              height: 1.5,
              fontWeight: FontWeight.w800,
              color: brandRed,
            ),
          ),
        ],
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            key: const ValueKey('profile-required-next'),
            style: FilledButton.styleFrom(
              backgroundColor: brandRed,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _goToConfirm,
            child: const Text(
              'متابعة',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConfirm(ColorScheme cs, bool dark) {
    final phone = _phoneController.text.trim();
    final address = _addressController.text.trim();
    final name = _nameController.text.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeader(
          cs,
          'تأكيد البيانات',
          'راجع بياناتك قبل التأكيد — هنتواصل معاك على الرقم ده ونوصل على العنوان ده.',
        ),
        _summaryTile(
          cs,
          dark,
          icon: Icons.person_outline_rounded,
          label: 'الاسم',
          value: name.isEmpty ? 'بدون اسم' : name,
        ),
        const SizedBox(height: 10),
        _summaryTile(
          cs,
          dark,
          icon: Icons.phone_iphone_rounded,
          label: 'رقم الموبايل',
          value: phone,
        ),
        const SizedBox(height: 10),
        _summaryTile(
          cs,
          dark,
          icon: Icons.location_on_outlined,
          label: 'عنوان التوصيل',
          value: address,
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              height: 1.5,
              fontWeight: FontWeight.w800,
              color: brandRed,
            ),
          ),
        ],
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            key: const ValueKey('profile-required-confirm'),
            style: FilledButton.styleFrom(
              backgroundColor: brandRed,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(
                    'تأكيد البيانات',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                  ),
          ),
        ),
        const SizedBox(height: 6),
        TextButton(
          onPressed: _saving
              ? null
              : () => setState(() {
                    _confirming = false;
                    _error = null;
                  }),
          child: const Text('تعديل البيانات'),
        ),
      ],
    );
  }

  Widget _summaryTile(
    ColorScheme cs,
    bool dark, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: dark ? espressoSoft : const Color(0xFFFAF2E7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: dark ? const Color(0xFF4A3A34) : const Color(0xFFEDE0CD),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: brandRed),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required ColorScheme cs,
    required bool dark,
    TextInputType? keyboardType,
    TextDirection? textDirection,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      minLines: maxLines > 1 ? 2 : 1,
      textDirection: textDirection,
      textAlign:
          textDirection == TextDirection.ltr ? TextAlign.left : TextAlign.right,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: maxLines == 1 ? Icon(icon, size: 20) : null,
        prefix: maxLines > 1
            ? Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Icon(icon, size: 20, color: cs.onSurfaceVariant),
              )
            : null,
        filled: true,
        fillColor: dark ? espressoSoft : const Color(0xFFFAF2E7),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      ),
    );
  }
}
