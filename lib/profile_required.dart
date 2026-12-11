import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import 'backend.dart';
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
    required double latitude,
    required double longitude,
    String? photoPath,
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

  static const _defaultCenter = LatLng(27.1809, 31.1837); // أسيوط
  late final MapController _mapController = MapController();
  LatLng _selectedLocation = _defaultCenter;
  bool _locating = false;
  String? _mapAddress;
  bool _geocoding = false;
  XFile? _photoFile;

  Future<void> _pickPhoto({required bool fromCamera}) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (picked != null && mounted) setState(() => _photoFile = picked);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'تعذر اختيار الصورة. حاول مرة أخرى.');
      }
    }
  }

  void _choosePhotoSource() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('اختيار من الصور'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickPhoto(fromCamera: false);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('التقاط صورة'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickPhoto(fromCamera: true);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _onMapMoved(MapCamera camera) async {
    _selectedLocation = camera.center;
    await _reverseGeocode(camera.center);
  }

  Future<void> _reverseGeocode(LatLng point) async {
    if (_geocoding) return;
    _geocoding = true;
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?lat=${point.latitude}'
        '&lon=${point.longitude}&format=json&accept-language=ar&zoom=18',
      );
      final response = await http.get(uri, headers: {
        'User-Agent': 'com.buddyapps.abositta_flutter'
      }).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final data = response.body;
        final nameMatch =
            RegExp('"display_name"\\s*:\\s*"((?:[^"\\\\]|\\\\.)*)"')
                .firstMatch(data);
        if (nameMatch != null && mounted) {
          final decoded = nameMatch
              .group(1)!
              .replaceAll(r'\u061f', '؟')
              .replaceAll(r'\"', '"');
          setState(() {
            _mapAddress = decoded;
            // Auto-fill the address from the map so the user doesn't have to
            // type it; manual edits are preserved.
            if (_addressController.text.trim().isEmpty) {
              _addressController.text = decoded;
            }
          });
        }
      }
    } catch (_) {
      // Reverse geocoding is best-effort; the manual address field stays
      // authoritative.
    } finally {
      _geocoding = false;
    }
  }

  Future<void> _useCurrentLocation() async {
    if (_locating) return;
    setState(() {
      _locating = true;
      _error = null;
    });
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) {
          setState(() => _error =
              'اسمح للتطبيق بالوصول لموقعك من إعدادات الهاتف، أو حدد مكانك على الخريطة يدويًا.');
        }
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      );
      final target = LatLng(position.latitude, position.longitude);
      _mapController.move(target, 17);
      setState(() => _selectedLocation = target);
      await _reverseGeocode(target);
    } catch (_) {
      if (mounted) {
        setState(() =>
            _error = 'تعذر تحديد موقعك الحالي. حدد مكانك على الخريطة يدويًا.');
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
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
        latitude: _selectedLocation.latitude,
        longitude: _selectedLocation.longitude,
        photoPath: _photoFile?.path,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error is PhoneTakenError
            ? error.toString()
            : 'تعذر حفظ البيانات. تحقق من الاتصال ثم أعد المحاولة.';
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
        Center(
          child: GestureDetector(
            onTap: _choosePhotoSource,
            child: Stack(
              children: [
                Container(
                  width: 96,
                  height: 96,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: brandGold, width: 3),
                  ),
                  child: CircleAvatar(
                    backgroundColor:
                        dark ? espressoSoft : const Color(0xFFFAF2E7),
                    backgroundImage: _photoFile != null
                        ? FileImage(File(_photoFile!.path))
                        : null,
                    child: _photoFile == null
                        ? Icon(Icons.person_rounded,
                            size: 48, color: cs.onSurfaceVariant)
                        : null,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  child: Material(
                    color: brandRed,
                    shape: const CircleBorder(),
                    child: const Padding(
                      padding: EdgeInsets.all(7),
                      child: Icon(Icons.camera_alt_rounded,
                          color: Colors.white, size: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'صورتك الشخصية (اختياري)',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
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
        const SizedBox(height: 12),
        _buildMapPicker(cs, dark),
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
        const SizedBox(height: 10),
        _summaryTile(
          cs,
          dark,
          icon: Icons.map_outlined,
          label: 'الموقع على الخريطة',
          value: _mapAddress ??
              'خط عرض ${_selectedLocation.latitude.toStringAsFixed(5)}، '
                  'خط طول ${_selectedLocation.longitude.toStringAsFixed(5)}',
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

  Widget _buildMapPicker(ColorScheme cs, bool dark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 190,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _selectedLocation,
                    initialZoom: 15,
                    minZoom: 5,
                    maxZoom: 19,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.drag |
                          InteractiveFlag.pinchZoom |
                          InteractiveFlag.doubleTapZoom,
                    ),
                    onMapEvent: (event) {
                      if (event is MapEventMoveEnd ||
                          event is MapEventFlingAnimationEnd) {
                        _onMapMoved(event.camera);
                      }
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.buddyapps.abositta_flutter',
                    ),
                  ],
                ),
                IgnorePointer(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          size: 40,
                          color: brandRed,
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: .35),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  left: 8,
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(99),
                    elevation: 2,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(99),
                      onTap: _useCurrentLocation,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _locating
                                ? const SizedBox(
                                    width: 15,
                                    height: 15,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                : const Icon(Icons.my_location_rounded,
                                    size: 16, color: brandRed),
                            const SizedBox(width: 6),
                            Text(
                              'موقعي الحالي',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w900,
                                color: Colors.grey.shade900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _mapAddress != null
              ? (_geocoding ? 'جارٍ تحديد العنوان من الخريطة…' : _mapAddress!)
              : 'اسحب الخريطة لتضع الدبوس على بابك بدقة، أو اضغط «موقعي الحالي».',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.5,
            height: 1.5,
            fontWeight: FontWeight.w700,
            color: cs.onSurfaceVariant,
          ),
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
