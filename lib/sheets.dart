import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models.dart';
import 'theme.dart';
import 'widgets.dart';

bool isConfirmedServerOrder(String? id) => id != null && id.trim().isNotEmpty;

Widget featureChip(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String subtitle,
  required Color gold,
  required bool dark,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    decoration: BoxDecoration(
      color: dark ? const Color(0xFF140A0A) : const Color(0xFFFFF6E3),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: gold.withValues(alpha: .9), width: 1.4),
    ),
    child: Row(
      children: [
        Icon(icon, color: gold, size: 26),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              if (subtitle.isNotEmpty)
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget goldBanner(
  BuildContext context, {
  required String text,
  required Color gold,
  required bool dark,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      children: [
        Expanded(
          child: Container(
            height: 2,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(99),
              gradient: LinearGradient(
                colors: [
                  gold.withValues(alpha: 0),
                  gold.withValues(alpha: .8),
                ],
              ),
            ),
          ),
        ),
        Icon(Icons.star_rounded, color: gold, size: 22),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
          decoration: BoxDecoration(
            color:
                dark ? const Color(0xFF170C0C) : const Color(0xFFFFF6E3),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: gold, width: 1.6),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: gold,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Icon(Icons.star_rounded, color: gold, size: 22),
        Expanded(
          child: Container(
            height: 2,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(99),
              gradient: LinearGradient(
                colors: [
                  gold.withValues(alpha: .8),
                  gold.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class ProductSheet extends StatefulWidget {
  final Product product;
  final bool isFavorite;
  final double remainingOrderWeightKg;
  final VoidCallback onFavorite;
  final Function(Product, {int qty, String option, int unitPrice}) onAdd;

  const ProductSheet({
    super.key,
    required this.product,
    required this.isFavorite,
    this.remainingOrderWeightKg = maxOrderWeightKg,
    required this.onFavorite,
    required this.onAdd,
  });

  @override
  State<ProductSheet> createState() => _ProductSheetState();
}

class _ProductSheetState extends State<ProductSheet> {
  int _qty = 1;
  late bool _fav;
  int _weightIdx = 1; // 0: نصف, 1: 1x, 2: 2x
  int _prepIdx = 0;
  int _imageIndex = 0;
  late final TextEditingController _qtyController;
  late final TextEditingController _customWeightController;

  static const _weights = [
    '250 جرام',
    '500 جرام',
    '750 جرام',
    '1 كيلو',
    '2 كيلو'
  ];
  static const _mults = [0.25, 0.5, 0.75, 1.0, 2.0];
  static const _maxCustomWeightKg = 100.0;

  List<String> get _prepOptions {
    final category = widget.product.category;
    final text = '${widget.product.name} ${widget.product.desc}';
    if (category.contains('دواجن') ||
        category.contains('فراخ') ||
        category.contains('صدور') ||
        category.contains('أجنحة') ||
        text.contains('دجاج') ||
        text.contains('فراخ')) {
      return ['عادي (مغلّف)', 'تقطيع ٤ قطع', 'تقطيع ٨ قطع', 'تتبيلة شوي'];
    }
    if (category.contains('لحوم') ||
        category.contains('لحم') ||
        category.contains('كفتة') ||
        category.contains('سجق') ||
        text.contains('لحم') ||
        text.contains('لحمة')) {
      return ['تقطيع حسب الطلب', 'شرائح رفيعة', 'مكعبات طبيخ', 'مفروم طازج'];
    }
    return ['تعبئة عادية', 'تغليف مفرّغ للهواء'];
  }

  @override
  void initState() {
    super.initState();
    _fav = widget.isFavorite;
    _qtyController = TextEditingController(text: '1');
    _customWeightController = TextEditingController();
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _customWeightController.dispose();
    super.dispose();
  }

  bool get _soldByWeight => productBaseWeightKg(widget.product.unit) != null;

  bool get _customWeightSelected => _weightIdx == _weights.length;

  double? get _customWeightKg {
    if (!_customWeightSelected) return null;
    final value = double.tryParse(
      _customWeightController.text.trim().replaceAll(',', '.'),
    );
    if (value == null ||
        !value.isFinite ||
        value < 0.001 ||
        value > _maxCustomWeightKg ||
        value > widget.remainingOrderWeightKg) {
      return null;
    }
    return value;
  }

  String _formatWeight(double value) =>
      value.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');

  String? get _customWeightError {
    if (!_customWeightSelected || _customWeightController.text.trim().isEmpty) {
      return null;
    }
    final value = double.tryParse(
      _customWeightController.text.trim().replaceAll(',', '.'),
    );
    if (value == null || !value.isFinite || value < 0.001) {
      return 'أقل وزن ممكن هو ١ جرام';
    }
    if (value > _maxCustomWeightKg) {
      return 'أقصى وزن مخصص هو ١٠٠ كجم';
    }
    if (value > widget.remainingOrderWeightKg) {
      return 'المتاح في الطلب ${_formatWeight(widget.remainingOrderWeightKg)} كجم فقط';
    }
    return null;
  }

  double get _selectedWeightKg =>
      _customWeightSelected ? (_customWeightKg ?? 0) : _mults[_weightIdx];

  int get _maxQty {
    if (!_soldByWeight) return maxOrderUnits;
    if (_selectedWeightKg <= 0) return 0;
    return (widget.remainingOrderWeightKg / _selectedWeightKg)
        .floor()
        .clamp(0, maxOrderUnits * 4)
        .toInt();
  }

  String get _selectedWeightLabel => _customWeightSelected
      ? '${_formatWeight(_customWeightKg ?? 0)} كيلو'
      : _weights[_weightIdx];

  int get _unitPrice {
    if (!_soldByWeight) return widget.product.price;
    if (_customWeightSelected && _customWeightKg == null) {
      return widget.product.price;
    }
    return productPriceForSelection(widget.product, _selectedWeightLabel);
  }

  void _setQty(int value) {
    final maxQty = _maxQty;
    final next = maxQty == 0 ? 0 : value.clamp(1, maxQty).toInt();
    setState(() {
      _qty = next;
      final text = next == 0 ? '' : '$next';
      _qtyController.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    });
  }

  void _onQtyChanged(String value) {
    final parsed = int.tryParse(value);
    if (parsed == null) {
      setState(() => _qty = 0);
      return;
    }
    if (parsed > _maxQty) {
      _setQty(_maxQty);
      return;
    }
    setState(() => _qty = parsed);
  }

  void _onCustomWeightChanged(String _) {
    if (_customWeightKg == null) {
      _setQty(0);
      return;
    }
    _setQty(_qty == 0 ? 1 : _qty);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final p = widget.product;
    final preps = _prepOptions;
    final gallery = p.images.isEmpty ? [p.image] : p.images;
    final total = _unitPrice * _qty;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                    color: cs.outlineVariant,
                    borderRadius: BorderRadius.circular(4)),
              ),
            ),
            const SizedBox(height: 14),
            Stack(
              children: [
                SizedBox(
                  height: 220,
                  child: PageView.builder(
                    itemCount: gallery.length,
                    onPageChanged: (index) =>
                        setState(() => _imageIndex = index),
                    itemBuilder: (_, index) => ProductImage(
                      image: gallery[index],
                      height: 220,
                      width: double.infinity,
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                ),
                if (gallery.length > 1)
                  Positioned(
                    bottom: 10,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        gallery.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: index == _imageIndex ? 16 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: index == _imageIndex
                                ? Colors.white
                                : Colors.white.withValues(alpha: .55),
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: CircleAvatar(
                    backgroundColor: cs.surface.withValues(alpha: .94),
                    child: IconButton(
                      icon: Icon(
                        _fav ? Icons.favorite : Icons.favorite_border,
                        color: _fav ? brandRed : cs.onSurfaceVariant,
                      ),
                      onPressed: () {
                        setState(() => _fav = !_fav);
                        widget.onFavorite();
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 4,
                  height: 22,
                  decoration: BoxDecoration(
                      color: cs.primary,
                      borderRadius: BorderRadius.circular(4)),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(p.name,
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: cs.onSurface)),
                ),
                Text('$_unitPrice ج.م',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: cs.primary)),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: brandGold.withValues(alpha: .16),
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(p.category,
                      style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurface,
                          fontWeight: FontWeight.w900)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8)),
                  child: Text('الوحدة الأساسية: ${p.unit}',
                      style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurfaceVariant,
                          fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(p.desc,
                style: TextStyle(
                    fontSize: 13, color: cs.onSurfaceVariant, height: 1.75)),
            if (p.ingredients.isNotEmpty ||
                p.allergens.isNotEmpty ||
                p.storageInstructions.isNotEmpty ||
                p.productionDate.isNotEmpty ||
                p.expiryDate.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (p.ingredients.isNotEmpty)
                      Text('المكونات: ${p.ingredients}',
                          style: TextStyle(fontSize: 12, color: cs.onSurface)),
                    if (p.allergens.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text('الحساسية: ${p.allergens}',
                          style: TextStyle(fontSize: 12, color: cs.onSurface)),
                    ],
                    if (p.storageInstructions.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text('الحفظ: ${p.storageInstructions}',
                          style: TextStyle(fontSize: 12, color: cs.onSurface)),
                    ],
                    if (p.productionDate.isNotEmpty ||
                        p.expiryDate.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        [
                          if (p.productionDate.isNotEmpty)
                            'الإنتاج: ${p.productionDate}',
                          if (p.expiryDate.isNotEmpty)
                            'الصلاحية: ${p.expiryDate}',
                        ].join(' · '),
                        style: TextStyle(fontSize: 12, color: cs.onSurface),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (_soldByWeight) ...[
              Text('اختر الوزن',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: cs.onSurface)),
              const SizedBox(height: 7),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ...List.generate(_weights.length, (i) {
                    final sel = _weightIdx == i;
                    return ChoiceChip(
                      label: Text(_weights[i]),
                      selected: sel,
                      onSelected: (_) {
                        setState(() => _weightIdx = i);
                        _setQty(_qty == 0 ? 1 : _qty);
                      },
                      selectedColor: cs.primary,
                      labelStyle: TextStyle(
                        color: sel ? cs.onPrimary : cs.onSurface,
                        fontWeight: FontWeight.w800,
                        fontSize: 11.5,
                      ),
                    );
                  }),
                  ChoiceChip(
                    label: const Text('وزن مخصص +'),
                    selected: _customWeightSelected,
                    onSelected: (_) {
                      setState(() => _weightIdx = _weights.length);
                      _setQty(_qty == 0 ? 1 : _qty);
                    },
                    selectedColor: cs.primary,
                    labelStyle: TextStyle(
                      color:
                          _customWeightSelected ? cs.onPrimary : cs.onSurface,
                      fontWeight: FontWeight.w800,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
              if (_customWeightSelected) ...[
                const SizedBox(height: 10),
                TextField(
                  key: const ValueKey('custom-weight-input'),
                  controller: _customWeightController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.start,
                  inputFormatters: [
                    TextInputFormatter.withFunction((oldValue, newValue) {
                      final valid = newValue.text.isEmpty ||
                          RegExp(r'^\d{0,3}(?:[.,]\d{0,3})?$')
                              .hasMatch(newValue.text);
                      return valid ? newValue : oldValue;
                    }),
                  ],
                  onChanged: _onCustomWeightChanged,
                  decoration: InputDecoration(
                    labelText: 'اكتب الوزن الذي تريده',
                    hintText: 'مثال: 1.5',
                    suffixText: 'كجم',
                    prefixIcon: const Icon(Icons.scale_outlined),
                    helperText: 'من ٠٫٠٠١ إلى ١٠٠ كجم',
                    errorText: _customWeightError,
                  ),
                ),
              ],
              const SizedBox(height: 5),
              Text(
                'حد الطلب ٣٠٬٠٠٠ كجم إجمالاً · المتاح في السلة ${_formatWeight(widget.remainingOrderWeightKg)} كجم',
                style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant),
              ),
            ],
            if (!_soldByWeight)
              Text(
                'اختر الكمية · الحد الأقصى ${maxOrderUnits.toString()} باقة أو وحدة',
                style: TextStyle(
                  fontSize: 11,
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            const SizedBox(height: 14),
            Text('التقطيع والتجهيز',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: cs.onSurface)),
            const SizedBox(height: 7),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(preps.length, (i) {
                final sel = _prepIdx == i;
                return ChoiceChip(
                  label: Text(preps[i]),
                  selected: sel,
                  onSelected: (_) => setState(() => _prepIdx = i),
                  selectedColor: brandGold,
                  labelStyle: TextStyle(
                    color: sel ? charcoal : cs.onSurface,
                    fontWeight: FontWeight.w800,
                    fontSize: 11.5,
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 10),
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('الإجمالي',
                        style: TextStyle(
                            fontSize: 11, color: cs.onSurfaceVariant)),
                    Text('$total ج.م',
                        style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w900,
                            color: cs.primary)),
                  ],
                ),
                const Spacer(),
                Container(
                  decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove, size: 18),
                        onPressed: _qty <= 1 ? null : () => _setQty(_qty - 1),
                      ),
                      SizedBox(
                        width: 82,
                        child: TextField(
                          controller: _qtyController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          onChanged: _onQtyChanged,
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                                vertical: 8, horizontal: 4),
                            border: InputBorder.none,
                          ),
                          style: TextStyle(
                              fontWeight: FontWeight.w900, color: cs.onSurface),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add, size: 18),
                        onPressed:
                            _qty >= _maxQty ? null : () => _setQty(_qty + 1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _qty < 1 || _maxQty == 0
                  ? null
                  : () {
                      final opt = _soldByWeight
                          ? '$_selectedWeightLabel · ${preps[_prepIdx]}'
                          : preps[_prepIdx];
                      widget.onAdd(p,
                          qty: _qty, option: opt, unitPrice: _unitPrice);
                      Navigator.pop(context);
                    },
              icon: const Icon(Icons.shopping_bag_outlined),
              label: Text('إضافة للسلة · $total ج.م'),
              style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15)),
            ),
          ],
        ),
      ),
    );
  }
}

class DeliverySetupSheet extends StatefulWidget {
  final String customerName;
  final String customerPhone;
  final String address;
  final String selectedSlot;
  final List<String> slots;
  final Function({
    required String customerName,
    required String customerPhone,
    required String address,
    required String selectedSlot,
  }) onSave;

  const DeliverySetupSheet({
    super.key,
    required this.customerName,
    required this.customerPhone,
    required this.address,
    required this.selectedSlot,
    required this.slots,
    required this.onSave,
  });

  @override
  State<DeliverySetupSheet> createState() => _DeliverySetupSheetState();
}

class _DeliverySetupSheetState extends State<DeliverySetupSheet> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _address;
  late final TextEditingController _customSlot;
  late String _slot;
  bool _isCustom = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.customerName);
    _phone = TextEditingController(text: widget.customerPhone);
    _address = TextEditingController(text: widget.address);
    _isCustom = widget.selectedSlot.isNotEmpty &&
        !widget.slots.contains(widget.selectedSlot);
    _slot = _isCustom
        ? 'custom'
        : (widget.slots.contains(widget.selectedSlot)
            ? widget.selectedSlot
            : (widget.slots.isNotEmpty ? widget.slots.first : 'أقرب وقت'));
    _customSlot =
        TextEditingController(text: _isCustom ? widget.selectedSlot : '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _customSlot.dispose();
    super.dispose();
  }

  Future<void> _editText(
    String title,
    TextEditingController controller, {
    TextInputType? keyboard,
    String? hint,
  }) async {
    final cs = Theme.of(context).colorScheme;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(title),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: keyboard,
            textDirection:
                keyboard == TextInputType.phone ? TextDirection.ltr : null,
            decoration: InputDecoration(hintText: hint),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('إلغاء', style: TextStyle(color: cs.onSurfaceVariant)),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _pickSlot() async {
    final cs = Theme.of(context).colorScheme;
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) {
        final localCustom = TextEditingController(text: _customSlot.text);
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'ميعاد وصول المندوب',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final slot in widget.slots)
                      ChoiceChip(
                        label: Text(slot),
                        selected: _slot == slot,
                        onSelected: (_) => Navigator.pop(sheetContext, slot),
                        selectedColor: cs.primary,
                        labelStyle: TextStyle(
                          color: _slot == slot ? cs.onPrimary : cs.onSurface,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: localCustom,
                  decoration: const InputDecoration(
                    hintText: 'أو اكتب ميعاد آخر، مثال: الساعة ٥ مساءً',
                    prefixIcon: Icon(Icons.schedule_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    final text = localCustom.text.trim();
                    Navigator.pop(
                        sheetContext, text.isEmpty ? 'أقرب وقت' : text);
                  },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: const Text('تأكيد الميعاد'),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (picked == null || !mounted) return;
    setState(() {
      _isCustom = !widget.slots.contains(picked);
      _slot = picked;
      _customSlot.text = picked;
    });
  }

  void _continue() {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتب الاسم')),
      );
      return;
    }
    if (_address.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتب العنوان بالتفصيل')),
      );
      return;
    }
    widget.onSave(
      customerName: _name.text.trim(),
      customerPhone: _phone.text.trim(),
      address: _address.text.trim(),
      selectedSlot: _isCustom && _customSlot.text.trim().isEmpty
          ? 'أقرب وقت'
          : _slot,
    );
    Navigator.pop(context);
  }

  Widget _row({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Material(
        color: dark ? const Color(0xFF160C0C) : creamCard,
        borderRadius: BorderRadius.circular(30),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(30),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: dark
                    ? const Color(0xFFE21B23)
                    : const Color(0xFFF1C7C7),
                width: 1.4,
              ),
              boxShadow: dark
                  ? [
                      BoxShadow(
                        color:
                            const Color(0xFFE21B23).withValues(alpha: .3),
                        blurRadius: 18,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dark
                        ? Colors.white
                        : cs.primary.withValues(alpha: .08),
                  ),
                  child: Icon(
                    icon,
                    color: dark ? const Color(0xFFB8080E) : cs.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        label,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: cs.onSurface,
                        ),
                      ),
                      if (value.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            value,
                            textAlign: TextAlign.right,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.chevron_left_rounded, color: cs.primary, size: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _feature({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color gold,
    required bool dark,
  }) =>
      featureChip(
        context,
        icon: icon,
        title: title,
        subtitle: subtitle,
        gold: gold,
        dark: dark,
      );

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final slotLabel = _isCustom
        ? (_customSlot.text.trim().isEmpty ? 'أقرب وقت' : _customSlot.text.trim())
        : _slot;
    final gold = dark ? const Color(0xFFE5B54B) : const Color(0xFFC99A34);

    return Scaffold(
      backgroundColor: dark ? const Color(0xFF0D0606) : creamBg,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: dark
                    ? [const Color(0xFF7F080D), const Color(0xFF350305)]
                    : [const Color(0xFFE4131B), const Color(0xFF790006)],
              ),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(42),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.of(context).maybePop(),
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white70),
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'عنوان الطلب والتوصيل',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.location_on_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ],
              ),
            ),
          ),
          Image.asset(
            'assets/design/delivery_hero.jpg',
            width: double.infinity,
            fit: BoxFit.fitWidth,
          ),
          const SizedBox(height: 18),
          _row(
            icon: Icons.person_rounded,
            label: 'الاسم',
            value: _name.text.trim(),
            onTap: () => _editText('الاسم', _name, hint: 'اكتب اسمك هنا'),
          ),
          _row(
            icon: Icons.phone_rounded,
            label: 'رقم الموبايل',
            value: _phone.text.trim(),
            onTap: () => _editText(
              'رقم الموبايل',
              _phone,
              keyboard: TextInputType.phone,
              hint: 'أدخل رقم هاتفك',
            ),
          ),
          _row(
            icon: Icons.location_on_rounded,
            label: 'العنوان بالتفصيل',
            value: _address.text.trim(),
            onTap: () => _editText(
              'العنوان بالتفصيل',
              _address,
              hint: 'الشارع، رقم العمارة، علامة مميزة',
            ),
          ),
          _row(
            icon: Icons.schedule_rounded,
            label: 'ميعاد المندوب',
            value: slotLabel,
            onTap: _pickSlot,
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      gradient: LinearGradient(
                        colors: [
                          gold.withValues(alpha: 0),
                          gold.withValues(alpha: .8),
                        ],
                      ),
                    ),
                  ),
                ),
                Icon(Icons.star_rounded, color: gold, size: 22),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 9),
                  decoration: BoxDecoration(
                    color: dark
                        ? const Color(0xFF170C0C)
                        : const Color(0xFFFFF6E3),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: gold, width: 1.6),
                  ),
                  child: Text(
                    'مميزات أبو ستّه',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: gold,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.star_rounded, color: gold, size: 22),
                Expanded(
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      gradient: LinearGradient(
                        colors: [
                          gold.withValues(alpha: .8),
                          gold.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: _feature(
                    icon: Icons.bolt_rounded,
                    title: 'توصيل سريع',
                    subtitle: '',
                    gold: gold,
                    dark: dark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _feature(
                    icon: Icons.headset_mic_rounded,
                    title: 'دعم فني',
                    subtitle: 'على مدار الساعة',
                    gold: gold,
                    dark: dark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: _feature(
                    icon: Icons.verified_user_rounded,
                    title: 'آمن',
                    subtitle: 'وموثوقية',
                    gold: gold,
                    dark: dark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _feature(
                    icon: Icons.card_giftcard_rounded,
                    title: 'عروض حصرية',
                    subtitle: 'ومفاجآت مميزة',
                    gold: gold,
                    dark: dark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SizedBox(
              height: 58,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFE4141C), Color(0xFFB8080E)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFE21B23).withValues(alpha: .45),
                      blurRadius: 22,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  onPressed: _continue,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'متابعة',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 12),
                      Icon(Icons.arrow_back_rounded,
                          size: 26, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Image.asset(
            'assets/design/delivery_city.jpg',
            width: double.infinity,
            fit: BoxFit.fitWidth,
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class CartSheet extends StatefulWidget {
  final List<CartLine> lines;
  final int subtotal;
  final ShopCatalog catalog;
  final String customerName;
  final String customerPhone;
  final String address;
  final String selectedSlot;
  final Function(CartLine, int) onQty;
  final VoidCallback onClear;
  final Function({
    required String customerName,
    required String customerPhone,
    required String address,
    required String selectedSlot,
  }) onSaveDelivery;
  final Future<String?> Function({
    required String zoneId,
    required String slotId,
    required Map<String, dynamic> address,
    required List<Map<String, dynamic>> items,
    required String couponCode,
    required String note,
  }) onPlaceServerOrder;
  final OrderRecord Function({
    required List<CartLine> lines,
    required int subtotal,
    required int deliveryFee,
    required int discount,
    required int total,
    required String customerName,
    required String customerPhone,
    required String address,
    required String deliverySlot,
    required String note,
  }) onCreateOrder;

  const CartSheet({
    super.key,
    required this.lines,
    required this.subtotal,
    required this.catalog,
    required this.customerName,
    required this.customerPhone,
    required this.address,
    required this.selectedSlot,
    required this.onQty,
    required this.onClear,
    required this.onSaveDelivery,
    required this.onPlaceServerOrder,
    required this.onCreateOrder,
  });

  @override
  State<CartSheet> createState() => _CartSheetState();
}

class _CartSheetState extends State<CartSheet> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _address;
  late final TextEditingController _customSlot;
  final TextEditingController _couponCtrl = TextEditingController();
  final TextEditingController _note = TextEditingController();
  late String _slot;
  bool _isCustomSlot = false;
  Coupon? _appliedCoupon;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.customerName);
    _phone = TextEditingController(text: widget.customerPhone);
    _address = TextEditingController(text: widget.address);
    _isCustomSlot = widget.selectedSlot.isNotEmpty &&
        !widget.catalog.deliverySlots.contains(widget.selectedSlot);
    _slot = _isCustomSlot
        ? 'custom'
        : (widget.catalog.deliverySlots.contains(widget.selectedSlot)
            ? widget.selectedSlot
            : (widget.catalog.deliverySlots.isNotEmpty
                ? widget.catalog.deliverySlots.first
                : 'أقرب وقت'));
    _customSlot =
        TextEditingController(text: _isCustomSlot ? widget.selectedSlot : '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _customSlot.dispose();
    _couponCtrl.dispose();
    _note.dispose();
    super.dispose();
  }

  InputDecoration _cartField(String hint,
      {IconData? icon, required bool dark}) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
      filled: true,
      fillColor: dark ? const Color(0xFF160C0C) : creamCard,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(
          color: dark
              ? const Color(0xFFE21B23)
              : const Color(0xFFF1C7C7),
          width: 1.3,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(
          color: Color(0xFFE21B23),
          width: 1.6,
        ),
      ),
    );
  }

  int get _deliveryFee {
    if (widget.lines.isEmpty) return 0;
    if (widget.catalog.freeDeliveryAbove > 0 &&
        widget.subtotal >= widget.catalog.freeDeliveryAbove) {
      return 0;
    }
    return widget.catalog.deliveryFee;
  }

  int get _discount {
    if (_appliedCoupon == null) return 0;
    return (widget.subtotal * _appliedCoupon!.discountPercent / 100).round();
  }

  int get _finalTotal => widget.subtotal - _discount + _deliveryFee;

  void _applyCoupon() {
    final code = _couponCtrl.text.trim().toUpperCase();
    if (code.isEmpty) return;
    Coupon? found;
    for (final c in widget.catalog.coupons) {
      if (c.code.toUpperCase() == code) {
        found = c;
        break;
      }
    }
    if (found == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الكود غير صالح أو منتهي')),
      );
      return;
    }
    setState(() => _appliedCoupon = found);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم تطبيق خصم ${found.discountPercent}%')),
    );
  }

  String _chosenSlot() {
    if (_isCustomSlot) {
      final t = _customSlot.text.trim();
      return t.isEmpty ? 'أقرب وقت' : t;
    }
    return _slot;
  }

  Future<void> _confirmInApp() async {
    if (_address.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتب عنوان التوصيل أولاً')),
      );
      return;
    }
    if (_name.text.trim().isEmpty || _phone.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتب الاسم ورقم الموبايل للتوصيل')),
      );
      return;
    }
    final slot = _chosenSlot();
    widget.onSaveDelivery(
      customerName: _name.text.trim(),
      customerPhone: _phone.text.trim(),
      address: _address.text.trim(),
      selectedSlot: slot,
    );

    String? serverOrderId;
    if (widget.catalog.deliveryZones.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('إعداد مناطق التوصيل غير مكتمل. لم يتم إرسال الطلب')),
      );
      return;
    }
    if (widget.catalog.deliveryZones.isNotEmpty) {
      final zone = widget.catalog.deliveryZones.first;
      DeliveryOption? selectedOption;
      if (!_isCustomSlot) {
        for (final option in widget.catalog.deliveryOptions) {
          if (option.label == slot) {
            selectedOption = option;
            break;
          }
        }
      }
      selectedOption ??= _isCustomSlot
          // A time typed by the customer is kept in the note; no published
          // window is booked on their behalf.
          ? DeliveryOption(id: '', zoneId: zone.id, label: slot)
          : widget.catalog.deliveryOptions.firstWhere(
              (option) => option.zoneId == zone.id,
              orElse: () => widget.catalog.deliveryOptions.isNotEmpty
                  ? widget.catalog.deliveryOptions.first
                  // No slot windows published yet: the server assigns the
                  // nearest slot for this zone when the option id is empty.
                  : DeliveryOption(id: '', zoneId: zone.id, label: slot),
            );
      if (selectedOption.zoneId.isNotEmpty) {
        final items = widget.lines.map((line) {
          final unitWeight =
              selectedProductWeightKg(line.product.unit, line.option);
          final quantity = line.qty * (unitWeight ?? 1);
          return <String, dynamic>{
            'product_id': line.product.id,
            'quantity': quantity,
          };
        }).toList();
        try {
          serverOrderId = await widget.onPlaceServerOrder(
            zoneId: selectedOption.zoneId,
            slotId: selectedOption.id,
            address: {
              'name': _name.text.trim(),
              'recipientName': _name.text.trim(),
              'phone': _phone.text.trim(),
              'line': _address.text.trim(),
              'address': _address.text.trim(),
              'city': 'أسيوط',
            },
            items: items,
            couponCode: _appliedCoupon?.code ?? '',
            // When no bookable window is published, keep the customer's
            // chosen time in the order note so the store still sees it.
            note: selectedOption.id.isEmpty && slot.isNotEmpty
                ? '${_note.text.trim()} | ميعاد التوصيل: $slot'.trim()
                : _note.text.trim(),
          );
          if (!isConfirmedServerOrder(serverOrderId)) {
            throw StateError('server_order_not_confirmed');
          }
        } catch (error) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('تعذر إرسال الطلب للخادم: $error')),
          );
          return;
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('تعذر تحديد منطقة التوصيل. لم يتم إرسال الطلب')),
        );
        return;
      }
    }

    var order = widget.onCreateOrder(
      lines: List<CartLine>.from(widget.lines),
      subtotal: widget.subtotal,
      deliveryFee: _deliveryFee,
      discount: _discount,
      total: _finalTotal,
      customerName: _name.text.trim(),
      customerPhone: _phone.text.trim(),
      address: _address.text.trim(),
      deliverySlot: slot,
      note: _note.text.trim(),
    );
    if (serverOrderId != null && serverOrderId.isNotEmpty) {
      order =
          order.copyWith(id: '#${serverOrderId.substring(0, 8).toUpperCase()}');
    }
    final navContext = Navigator.of(context).context;
    widget.onClear();
    Navigator.pop(context);
    showModalBottomSheet(
      context: navContext,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(navContext).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => OrderSuccessSheet(
        order: order,
        shopName: widget.catalog.appName,
        shopPhone: widget.catalog.phone,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final gold = dark ? const Color(0xFFE5B54B) : const Color(0xFFC99A34);
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final freeAbove = widget.catalog.freeDeliveryAbove;
    final remainingForFree = (freeAbove - widget.subtotal).clamp(0, freeAbove);

    return Padding(
      padding: EdgeInsets.fromLTRB(18, 10, 18, 20 + bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                    color: cs.outlineVariant,
                    borderRadius: BorderRadius.circular(4)),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text('سلة الطلب والتوصيل',
                    style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: cs.onSurface)),
                const Spacer(),
                if (widget.lines.isNotEmpty)
                  TextButton(
                      onPressed: widget.onClear, child: const Text('تفريغ')),
                IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context)),
              ],
            ),
            if (widget.lines.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.shopping_bag_outlined,
                        size: 46, color: cs.outlineVariant),
                    const SizedBox(height: 10),
                    Text('السلة فارغة حالياً',
                        style: TextStyle(color: cs.onSurfaceVariant)),
                  ],
                ),
              )
            else ...[
              if (freeAbove > 0) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: remainingForFree == 0
                        ? successGreen.withValues(alpha: .14)
                        : (dark
                            ? const Color(0xFF170C0C)
                            : const Color(0xFFFFF6E3)),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: remainingForFree == 0
                          ? successGreen.withValues(alpha: .8)
                          : gold.withValues(alpha: .9),
                      width: 1.3,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        remainingForFree == 0
                            ? Icons.check_circle_outline
                            : Icons.local_shipping_outlined,
                        size: 18,
                        color: remainingForFree == 0 ? successGreen : gold,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          remainingForFree == 0
                              ? 'حصلت على توصيل مجاني داخل أسيوط!'
                              : 'أضف منتجات بـ $remainingForFree ج.م للحصول على توصيل مجاني',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: remainingForFree == 0
                                ? successGreen
                                : cs.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              ...widget.lines.map((l) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color:
                          dark ? const Color(0xFF1B0F0F) : creamCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: dark
                            ? const Color(0xFFE21B23).withValues(alpha: .75)
                            : const Color(0xFFF1C7C7),
                        width: 1.3,
                      ),
                    ),
                    child: Row(
                      children: [
                        ProductImage(
                          image: l.product.image,
                          width: 48,
                          height: 48,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.product.name,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                      color: cs.onSurface)),
                              Text(
                                l.option.isEmpty
                                    ? '${l.unitPrice} ج.م · ${l.product.unit}'
                                    : '${l.unitPrice} ج.م · ${l.option}',
                                style: TextStyle(
                                    fontSize: 10.5, color: cs.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        QtyPill(
                          qty: l.qty,
                          onMinus: () => widget.onQty(l, -1),
                          onPlus: () => widget.onQty(l, 1),
                          compact: true,
                        ),
                      ],
                    ),
                  )),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _couponCtrl,
                      decoration: _cartField(
                        'كود الخصم (مثل ABO10)',
                        icon: Icons.confirmation_number_outlined,
                        dark: dark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                      onPressed: _applyCoupon, child: const Text('تطبيق')),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Icon(Icons.star_rounded, color: gold, size: 17),
                  const SizedBox(width: 5),
                  Text('بيانات التوصيل وميعاد المندوب',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: cs.onSurface)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _name,
                      decoration:
                          _cartField('الاسم', icon: Icons.person_outline, dark: dark),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      textDirection: TextDirection.ltr,
                      decoration: _cartField('رقم الموبايل',
                          icon: Icons.phone_outlined, dark: dark),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _address,
                decoration: _cartField(
                  'العنوان بالتفصيل في أسيوط (مثال: الميدوب، شارع ...)',
                  icon: Icons.place_outlined,
                  dark: dark,
                ),
              ),
              const SizedBox(height: 10),
              Text('ميعاد وصول المندوب المناسب لك',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: cs.onSurfaceVariant)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  ...widget.catalog.deliverySlots.map((s) {
                    final selected = !_isCustomSlot && _slot == s;
                    return ChoiceChip(
                      label: Text(s),
                      selected: selected,
                      onSelected: (_) => setState(() {
                        _isCustomSlot = false;
                        _slot = s;
                      }),
                      backgroundColor: dark
                          ? const Color(0xFF140A0A)
                          : const Color(0xFFFFF6E3),
                      shape: StadiumBorder(
                        side: BorderSide(
                            color: gold.withValues(alpha: .8), width: 1.2),
                      ),
                      selectedColor: cs.primary,
                      labelStyle: TextStyle(
                        color: selected ? cs.onPrimary : cs.onSurface,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    );
                  }),
                  ChoiceChip(
                    label: const Text('ميعاد آخر'),
                    selected: _isCustomSlot,
                    onSelected: (_) => setState(() => _isCustomSlot = true),
                    backgroundColor: dark
                        ? const Color(0xFF140A0A)
                        : const Color(0xFFFFF6E3),
                    shape: StadiumBorder(
                      side: BorderSide(
                          color: gold.withValues(alpha: .8), width: 1.2),
                    ),
                    selectedColor: cs.primary,
                    labelStyle: TextStyle(
                      color: _isCustomSlot ? cs.onPrimary : cs.onSurface,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              if (_isCustomSlot) ...[
                const SizedBox(height: 8),
                TextField(
                  controller: _customSlot,
                  decoration: _cartField(
                    'اكتب الميعاد المناسب لوصول المندوب',
                    icon: Icons.schedule_outlined,
                    dark: dark,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              TextField(
                controller: _note,
                decoration: _cartField(
                  'ملاحظة للتقطيع أو التوصيل (اختياري)',
                  icon: Icons.edit_note_outlined,
                  dark: dark,
                ),
              ),
              const SizedBox(height: 16),
              goldBanner(context, text: 'مميزات أبو ستّه', gold: gold, dark: dark),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: featureChip(context,
                        icon: Icons.bolt_rounded,
                        title: 'توصيل سريع',
                        subtitle: '',
                        gold: gold,
                        dark: dark),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: featureChip(context,
                        icon: Icons.headset_mic_rounded,
                        title: 'دعم فني',
                        subtitle: 'على مدار الساعة',
                        gold: gold,
                        dark: dark),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: featureChip(context,
                        icon: Icons.verified_user_rounded,
                        title: 'آمن',
                        subtitle: 'وموثوقية',
                        gold: gold,
                        dark: dark),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: featureChip(context,
                        icon: Icons.card_giftcard_rounded,
                        title: 'عروض حصرية',
                        subtitle: 'ومفاجآت مميزة',
                        gold: gold,
                        dark: dark),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: dark ? const Color(0xFF1B0F0F) : creamCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: dark
                        ? const Color(0xFFE21B23).withValues(alpha: .75)
                        : const Color(0xFFF1C7C7),
                    width: 1.3,
                  ),
                ),
                child: Column(
                  children: [
                    _PriceRow(
                        label: 'المجموع الفرعي',
                        value: '${widget.subtotal} ج.م'),
                    const SizedBox(height: 6),
                    _PriceRow(
                      label: 'رسوم التوصيل',
                      value: _deliveryFee == 0 ? 'مجاني' : '$_deliveryFee ج.م',
                      highlight: _deliveryFee == 0,
                    ),
                    if (_discount > 0) ...[
                      const SizedBox(height: 6),
                      _PriceRow(
                        label: 'خصم (${_appliedCoupon!.code})',
                        value: '-$_discount ج.م',
                        highlight: true,
                      ),
                    ],
                    const Divider(height: 18),
                    Row(
                      children: [
                        const Text('الإجمالي النهائي',
                            style: TextStyle(
                                fontWeight: FontWeight.w900, fontSize: 15)),
                        const Spacer(),
                        Text('$_finalTotal ج.م',
                            style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 20,
                                color: cs.primary)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 56,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFE4141C), Color(0xFFB8080E)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color:
                            const Color(0xFFE21B23).withValues(alpha: .45),
                        blurRadius: 22,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    onPressed: _confirmInApp,
                    icon: const Icon(Icons.check_circle_outline,
                        color: Colors.white),
                    label: Text(
                      'تأكيد الطلب داخل التطبيق · $_finalTotal ج.م',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _PriceRow(
      {required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: highlight ? successGreen : cs.onSurface,
          ),
        ),
      ],
    );
  }
}

class OrderSuccessSheet extends StatelessWidget {
  final OrderRecord order;
  final String shopName;
  final String shopPhone;

  const OrderSuccessSheet({
    super.key,
    required this.order,
    required this.shopName,
    required this.shopPhone,
  });

  String _whatsappBody() {
    final b = StringBuffer(
        'السلام عليكم، طلب جديد من تطبيق $shopName (${order.id}):\n');
    for (final i in order.items) {
      b.writeln('• ${i.name} (${i.unit}) × ${i.qty} = ${i.qty * i.price} ج.م');
    }
    if (order.discount > 0) b.writeln('الخصم: -${order.discount} ج.م');
    b.writeln(
        'التوصيل: ${order.deliveryFee == 0 ? "مجاني" : "${order.deliveryFee} ج.م"}');
    b.writeln('الإجمالي النهائي: ${order.total} ج.م');
    if (order.customerName.isNotEmpty)
      b.writeln('الاسم: ${order.customerName}');
    if (order.customerPhone.isNotEmpty)
      b.writeln('الموبايل: ${order.customerPhone}');
    b.writeln('العنوان: ${order.address}');
    b.writeln('ميعاد وصول المندوب: ${order.deliverySlot}');
    if (order.note.isNotEmpty) b.writeln('ملاحظة: ${order.note}');
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final digits = shopPhone.replaceAll(RegExp(r'[^0-9]'), '');
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: CircleAvatar(
              radius: 32,
              backgroundColor: successGreen.withValues(alpha: .15),
              child:
                  const Icon(Icons.check_circle, color: successGreen, size: 40),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'تم تسجيل طلبك بنجاح!',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.w900, color: cs.onSurface),
          ),
          const SizedBox(height: 4),
          Text(
            'رقم الطلب ${order.id} · ميعاد المندوب: ${order.deliverySlot}',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: cs.outlineVariant.withValues(alpha: .7)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('حالة التوصيل داخل التطبيق: ${order.statusLabel}',
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: cs.primary)),
                const SizedBox(height: 6),
                Text('العنوان: ${order.address}',
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                Text('الإجمالي: ${order.total} ج.م (الدفع عند الاستلام)',
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (digits.isNotEmpty)
            FilledButton.icon(
              onPressed: () {
                final url =
                    'https://wa.me/$digits?text=${Uri.encodeComponent(_whatsappBody())}';
                openExternalLink(url, context, 'تعذر فتح واتساب');
              },
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('إرسال تفاصيل الطلب على واتساب المحل'),
            ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('متابعة حالة الطلب في طلباتي'),
          ),
        ],
      ),
    );
  }
}
