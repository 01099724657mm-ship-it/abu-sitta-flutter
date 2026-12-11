import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models.dart';
import 'theme.dart';
import 'widgets.dart';

bool isConfirmedServerOrder(String? id) => id != null && id.trim().isNotEmpty;

/// Maps raw server/RPC errors to short Arabic messages the customer can act
/// on, instead of showing exception internals in the checkout sheet.
String orderErrorText(Object error) {
  final raw = error.toString();
  String pick(String code) {
    final i = raw.indexOf(code);
    return i < 0 ? '' : raw.substring(i);
  }

  if (pick('authentication_required').isNotEmpty ||
      raw.contains('AuthException') ||
      raw.toLowerCase().contains('jwt')) {
    return 'سجّل الدخول بحسابك أولاً ثم أعد إرسال الطلب';
  }
  if (pick('minimum_order_not_met').isNotEmpty) {
    return 'الحد الأدنى لقيمة الطلب لم يتحقق بعد — أضف منتجات أخرى';
  }
  if (pick('insufficient_stock').isNotEmpty ||
      pick('insufficient_unexpired_stock').isNotEmpty) {
    return 'الكمية المطلوبة أكبر من المتاح حالياً — عدّل الكمية أو اختر منتجاً آخر';
  }
  if (pick('product_unavailable').isNotEmpty) {
    return 'أحد المنتجات لم يعد متاحاً — حدّث القائمة وأعد المحاولة';
  }
  if (pick('coupon_invalid_or_expired').isNotEmpty ||
      pick('coupon_minimum_not_met').isNotEmpty) {
    return 'الكوبون غير صالح لهذا الطلب';
  }
  if (pick('delivery_zone_unavailable').isNotEmpty ||
      pick('delivery_slot_unavailable').isNotEmpty) {
    return 'إعداد التوصيل من المتجر غير مكتمل حالياً — تواصل معنا واتساب';
  }
  if (pick('backend_not_configured').isNotEmpty) {
    return 'خدمة الطلبات غير مفعّلة في هذه النسخة';
  }
  return 'تعذر إرسال الطلب، حاول مرة أخرى';
}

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
            color: dark ? const Color(0xFF170C0C) : const Color(0xFFFFF6E3),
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

  /// When true the sheet renders as a full page with the menu header and
  /// brand wave footer (the mockup product page).
  final bool fullScreen;
  final int cartCount;
  final VoidCallback? onCart;

  const ProductSheet({
    super.key,
    required this.product,
    required this.isFavorite,
    this.remainingOrderWeightKg = maxOrderWeightKg,
    required this.onFavorite,
    required this.onAdd,
    this.fullScreen = false,
    this.cartCount = 0,
    this.onCart,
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
  late final TextEditingController _noteController;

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
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _customWeightController.dispose();
    _noteController.dispose();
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
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final p = widget.product;
    final preps = _prepOptions;
    final gallery = p.images.isEmpty ? [p.image] : p.images;
    final total = _unitPrice * _qty;
    final dark = Theme.of(context).brightness == Brightness.dark;

    final pageBg = dark ? const Color(0xFF070404) : creamBg;
    final panel = dark ? const Color(0xFF100A0A) : creamCard;
    final fieldBg = dark ? const Color(0xFF171112) : creamSoft;
    final fieldBorder =
        dark ? const Color(0xFF382626) : const Color(0xFFEADAC9);

    final Widget content = SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!widget.fullScreen) ...[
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
            ],
            Stack(
              children: [
                SizedBox(
                  height: 230,
                  child: PageView.builder(
                    itemCount: gallery.length,
                    onPageChanged: (index) =>
                        setState(() => _imageIndex = index),
                    itemBuilder: (_, index) => ProductImage(
                      image: gallery[index],
                      height: 230,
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
                  top: 12,
                  left: 12,
                  child: Material(
                    color: brandRed,
                    shape: const CircleBorder(),
                    elevation: 6,
                    shadowColor: brandRed.withValues(alpha: .55),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {
                        setState(() => _fav = !_fav);
                        widget.onFavorite();
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(9),
                        child: Icon(
                          _fav
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    p.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: cs.onSurface),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: redGradient,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: brandRed.withValues(alpha: .45),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.local_offer_rounded,
                          color: Colors.white, size: 17),
                      const SizedBox(width: 6),
                      Text(
                        '$_unitPrice ج.م',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: brandGold.withValues(alpha: dark ? .14 : .18),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                        color: brandGold.withValues(alpha: .85), width: 1.1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.local_fire_department_rounded,
                          color: Color(0xFFFF8A00), size: 16),
                      const SizedBox(width: 5),
                      Text(
                        p.category,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: dark
                              ? const Color(0xFFF0D9A4)
                              : const Color(0xFF7A5A00),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: brandRed,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: brandRed.withValues(alpha: .38),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    'الوحدة الأساسية: ${p.unit}',
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              p.desc,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 13.5, height: 1.7, color: cs.onSurfaceVariant),
            ),
            if (p.ingredients.isNotEmpty ||
                p.allergens.isNotEmpty ||
                p.storageInstructions.isNotEmpty ||
                p.productionDate.isNotEmpty ||
                p.expiryDate.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: fieldBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: fieldBorder, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (p.ingredients.isNotEmpty)
                      Text('المكونات: ${p.ingredients}',
                          style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurface,
                              fontWeight: FontWeight.w600)),
                    if (p.allergens.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text('الحساسية: ${p.allergens}',
                          style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurface,
                              fontWeight: FontWeight.w600)),
                    ],
                    if (p.storageInstructions.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text('الحفظ: ${p.storageInstructions}',
                          style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurface,
                              fontWeight: FontWeight.w600)),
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
                        style: TextStyle(
                            fontSize: 12,
                            color: cs.onSurface,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            if (_soldByWeight) ...[
              _sectionTitle(context, 'اختر الوزن', Icons.scale_rounded),
              const SizedBox(height: 11),
              LayoutBuilder(
                builder: (context, constraints) {
                  const gap = 8.0;
                  final itemWidth = (constraints.maxWidth - gap * 2) / 3;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (var i = 0; i < _weights.length; i++)
                        SizedBox(
                          width: itemWidth,
                          child: _optionPill(
                            context,
                            label: _weights[i],
                            selected: _weightIdx == i,
                            fieldBg: fieldBg,
                            fieldBorder: fieldBorder,
                            onTap: () {
                              setState(() => _weightIdx = i);
                              _setQty(_qty == 0 ? 1 : _qty);
                            },
                          ),
                        ),
                      SizedBox(
                        width: itemWidth,
                        child: _optionPill(
                          context,
                          label: 'وزن مخصص +',
                          selected: _customWeightSelected,
                          fieldBg: fieldBg,
                          fieldBorder: fieldBorder,
                          onTap: () {
                            setState(() => _weightIdx = _weights.length);
                            _setQty(_qty == 0 ? 1 : _qty);
                          },
                        ),
                      ),
                    ],
                  );
                },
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
                  style: TextStyle(
                      color: cs.onSurface, fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    labelText: 'اكتب الوزن الذي تريده',
                    hintText: 'مثال: 1.5',
                    suffixText: 'كجم',
                    prefixIcon: const Icon(Icons.scale_outlined),
                    helperText: 'من ٠٫٠٠١ إلى ١٠٠ كجم',
                    errorText: _customWeightError,
                    filled: true,
                    fillColor: fieldBg,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: fieldBorder, width: 1.1),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                          color: dark ? brandRedLight : brandRed, width: 1.4),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline_rounded,
                      size: 14, color: cs.onSurfaceVariant),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      'المتاح في السلة ${_formatWeight(widget.remainingOrderWeightKg)} كجم · الحد الأقصى للطلب ${_formatWeight(maxOrderWeightKg)} كجم',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ] else
              Text(
                'اختر الكمية · الحد الأقصى ${maxOrderUnits.toString()} باقة أو وحدة',
                style: TextStyle(
                  fontSize: 11,
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            const SizedBox(height: 18),
            _sectionTitle(
                context, 'التقطيع والتجهيز', Icons.restaurant_rounded),
            const SizedBox(height: 11),
            LayoutBuilder(
              builder: (context, constraints) {
                const gap = 8.0;
                final itemWidth = (constraints.maxWidth - gap) / 2;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (var i = 0; i < preps.length; i++)
                      SizedBox(
                        width: itemWidth,
                        child: _prepPill(
                          context,
                          preps[i],
                          _prepIdx == i,
                          fieldBg: fieldBg,
                          fieldBorder: fieldBorder,
                          onTap: () => setState(() => _prepIdx = i),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'ملاحظات خاصة',
                  style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      color: cs.onSurface),
                ),
                const SizedBox(width: 7),
                const Icon(Icons.chat_bubble_outline_rounded,
                    color: brandRed, size: 20),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              textAlign: TextAlign.right,
              style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 13,
                  fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                hintText: 'أضف ملاحظة (اختياري)...',
                hintStyle:
                    TextStyle(color: cs.onSurfaceVariant, fontSize: 12.5),
                filled: true,
                fillColor: fieldBg,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: fieldBorder, width: 1.1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(
                      color: dark ? brandRedLight : brandRed, width: 1.5),
                ),
                suffixIcon: Icon(Icons.edit_rounded,
                    color: cs.onSurfaceVariant, size: 18),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: fieldBorder, width: 1.1),
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الإجمالي',
                        style: TextStyle(
                            fontSize: 11.5,
                            color: cs.onSurfaceVariant,
                            fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '$total ج.م',
                        style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: dark ? brandRedLight : brandRed),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: dark ? const Color(0xFF1C1011) : creamCard,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                          color: brandRed.withValues(alpha: .85), width: 1.4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _stepButton(
                          context,
                          Icons.remove_rounded,
                          _qty <= 1 ? null : () => _setQty(_qty - 1),
                        ),
                        SizedBox(
                          width: 54,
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
                                  vertical: 10, horizontal: 4),
                              border: InputBorder.none,
                            ),
                            style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 17,
                                color: cs.onSurface),
                          ),
                        ),
                        _stepButton(
                          context,
                          Icons.add_rounded,
                          _qty >= _maxQty ? null : () => _setQty(_qty + 1),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: brandRed.withValues(alpha: .45),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: FilledButton.icon(
                onPressed: _qty < 1 || _maxQty == 0
                    ? null
                    : () {
                        final note = _noteController.text.trim();
                        final opt = _soldByWeight
                            ? '$_selectedWeightLabel · ${preps[_prepIdx]}'
                            : preps[_prepIdx];
                        final fullOption =
                            note.isEmpty ? opt : '$opt · ملاحظة: $note';
                        widget.onAdd(p,
                            qty: _qty,
                            option: fullOption,
                            unitPrice: _unitPrice);
                        Navigator.pop(context);
                      },
                icon: const Icon(Icons.shopping_bag_outlined, size: 21),
                label: Text('إضافة للسلة · $total ج.م'),
                style: FilledButton.styleFrom(
                  backgroundColor: brandRed,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: brandRed.withValues(alpha: .35),
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  textStyle: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (!widget.fullScreen) return content;

    return Scaffold(
      backgroundColor: pageBg,
      body: Stack(
        children: [
          const Positioned.fill(child: MenuBackdrop()),
          Column(
            children: [
              MenuHeader(
                title: p.name,
                cartCount: widget.cartCount,
                onBack: () => Navigator.of(context).pop(),
                onCart: widget.onCart ?? () {},
                onFavorites: () {
                  setState(() => _fav = !_fav);
                  widget.onFavorite();
                },
              ),
              Expanded(child: SafeArea(top: false, child: content)),
              const _ProductWaveFooter(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title, IconData icon) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
              color: brandRed, borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
                fontSize: 17, fontWeight: FontWeight.w900, color: cs.onSurface),
          ),
        ),
        Icon(icon, color: brandRed, size: 22),
      ],
    );
  }

  Widget _optionPill(
    BuildContext context, {
    required String label,
    required bool selected,
    required Color fieldBg,
    required Color fieldBorder,
    required VoidCallback onTap,
  }) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          height: 46,
          decoration: BoxDecoration(
            color: selected ? brandRed : fieldBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? brandRedLight : fieldBorder,
              width: 1.2,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: brandRed.withValues(alpha: dark ? .55 : .30),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                const Icon(Icons.check_rounded, color: Colors.white, size: 17),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : cs.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _prepPill(
    BuildContext context,
    String label,
    bool selected, {
    required Color fieldBg,
    required Color fieldBorder,
    required VoidCallback onTap,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          height: 46,
          decoration: BoxDecoration(
            color: selected ? brandGold : fieldBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? const Color(0xFFE9C062) : fieldBorder,
              width: 1.2,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: brandGold.withValues(alpha: .35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                const Icon(Icons.check_rounded, color: charcoal, size: 17),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: selected ? charcoal : cs.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepButton(
      BuildContext context, IconData icon, VoidCallback? onPressed) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      color: dark ? brandRedLight : brandRed,
      disabledColor: brandRed.withValues(alpha: .30),
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
    );
  }
}

class _ProductWaveFooter extends StatelessWidget {
  const _ProductWaveFooter();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 42,
      width: double.infinity,
      child: CustomPaint(painter: _ProductWavePainter(dark: dark)),
    );
  }
}

class _ProductWavePainter extends CustomPainter {
  final bool dark;
  const _ProductWavePainter({required this.dark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final back = Path()
      ..moveTo(0, h * .58)
      ..quadraticBezierTo(w * .28, h * .12, w * .58, h * .40)
      ..quadraticBezierTo(w * .82, h * .64, w, h * .42)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(back, Paint()..color = brandRedDeep);
    final front = Path()
      ..moveTo(0, h * .80)
      ..quadraticBezierTo(w * .30, h * .42, w * .62, h * .68)
      ..quadraticBezierTo(w * .84, h * .86, w, h * .62)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(front, Paint()..color = brandRed);
  }

  @override
  bool shouldRepaint(covariant _ProductWavePainter old) => old.dark != dark;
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

  /// When true the phone number is locked to the customer's account:
  /// each account can hold exactly one number, and it cannot be swapped
  /// for another one here.
  final bool lockPhone;

  /// Optional server-side availability check used when the phone field is
  /// editable, so a signed-in customer cannot claim a number that already
  /// belongs to a different account. Returns false when the number is taken.
  final Future<bool> Function(String phone)? validatePhone;

  const DeliverySetupSheet({
    super.key,
    required this.customerName,
    required this.customerPhone,
    required this.address,
    required this.selectedSlot,
    required this.slots,
    required this.onSave,
    this.lockPhone = false,
    this.validatePhone,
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
  String? _errorText;
  bool _checkingPhone = false;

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
              child:
                  Text('إلغاء', style: TextStyle(color: cs.onSurfaceVariant)),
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

  Future<void> _continue() async {
    setState(() => _errorText = null);
    if (_name.text.trim().isEmpty) {
      setState(() => _errorText = 'اكتب الاسم');
      return;
    }
    if (_address.text.trim().isEmpty) {
      setState(() => _errorText = 'اكتب العنوان بالتفصيل');
      return;
    }
    if (!widget.lockPhone &&
        widget.validatePhone != null &&
        _phone.text.trim() != widget.customerPhone) {
      setState(() => _checkingPhone = true);
      final available = await widget.validatePhone!(_phone.text.trim());
      if (!mounted) return;
      setState(() => _checkingPhone = false);
      if (!available) {
        setState(() => _errorText =
            'رقم الموبايل ده مسجل بالفعل على حساب تاني. كل حساب لازم يكون له رقم موبايل مختلف.');
        return;
      }
    }
    widget.onSave(
      customerName: _name.text.trim(),
      customerPhone: _phone.text.trim(),
      address: _address.text.trim(),
      selectedSlot:
          _isCustom && _customSlot.text.trim().isEmpty ? 'أقرب وقت' : _slot,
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
                color: dark ? const Color(0xFFE21B23) : const Color(0xFFF1C7C7),
                width: 1.4,
              ),
              boxShadow: dark
                  ? [
                      BoxShadow(
                        color: const Color(0xFFE21B23).withValues(alpha: .3),
                        blurRadius: 18,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        dark ? Colors.white : cs.primary.withValues(alpha: .08),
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
        ? (_customSlot.text.trim().isEmpty
            ? 'أقرب وقت'
            : _customSlot.text.trim())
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
            onTap: widget.lockPhone
                ? () => setState(() => _errorText =
                    'الرقم مرتبط بحسابك ولا يمكن تغييره من هنا')
                : () => _editText(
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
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
          if (_errorText != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFE4141C).withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: const Color(0xFFE4141C).withValues(alpha: .35)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline,
                        color: Color(0xFFE4141C), size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorText!,
                        style: const TextStyle(
                            color: Color(0xFFE4141C),
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
                  onPressed: _checkingPhone ? null : _continue,
                  child: _checkingPhone
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.4),
                        )
                      : const Row(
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

  /// When true the phone number is locked to the customer's account during
  /// checkout: one account, one phone number.
  final bool lockPhone;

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
    this.lockPhone = false,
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
  final TextEditingController _couponCtrl = TextEditingController();
  final TextEditingController _note = TextEditingController();
  Coupon? _appliedCoupon;
  String? _errorText;

  void _fail(String message) {
    if (!mounted) return;
    setState(() => _errorText = message);
  }

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.customerName);
    _phone = TextEditingController(text: widget.customerPhone);
    _address = TextEditingController(text: widget.address);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(
          color: dark ? const Color(0xFFE21B23) : const Color(0xFFF1C7C7),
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
      _fail('الكود غير صالح أو منتهي');
      return;
    }
    setState(() => _appliedCoupon = found);
  }

  String _chosenSlot() => 'أقرب وقت';

  Future<void> _confirmInApp() async {
    setState(() => _errorText = null);
    if (_address.text.trim().isEmpty) {
      _fail('اكتب عنوان التوصيل أولاً');
      return;
    }
    if (_name.text.trim().isEmpty || _phone.text.trim().isEmpty) {
      _fail('اكتب الاسم ورقم الموبايل للتوصيل');
      return;
    }
    if (widget.lockPhone && _phone.text.trim() != widget.customerPhone) {
      // One account holds exactly one phone number: ignore any local edit.
      _phone.text = widget.customerPhone;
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
      // No zones published on the server either: place_order_v2 falls back
      // to the branch's active zone, so still try instead of blocking.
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
          zoneId: '',
          slotId: '',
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
          note: slot.isNotEmpty
              ? '${_note.text.trim()} | ميعاد التوصيل: $slot'.trim()
              : _note.text.trim(),
        );
        if (!isConfirmedServerOrder(serverOrderId)) {
          throw StateError('server_order_not_confirmed');
        }
      } catch (error) {
        _fail(orderErrorText(error));
        return;
      }
    } else {
      final zone = widget.catalog.deliveryZones.first;
      DeliveryOption? selectedOption;
      selectedOption = widget.catalog.deliveryOptions.firstWhere(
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
          _fail(orderErrorText(error));
          return;
        }
      } else {
        _fail('تعذر تحديد منطقة التوصيل. لم يتم إرسال الطلب');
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
      // Server order ids may be shorter than 8 chars (e.g. numeric ids);
      // substring(0, 8) would throw and silently kill the whole confirm
      // flow right after the order was placed on the server.
      final shortId = serverOrderId.length > 8
          ? serverOrderId.substring(0, 8)
          : serverOrderId;
      order = order.copyWith(id: '#${shortId.toUpperCase()}');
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The confirm button lives BELOW the scroll area (pinned
          // footer): when the content is taller than the screen, the
          // scrolled column pushed the button under the viewport clip
          // where taps missed it entirely (seen on real devices).
          // Keeping it outside the scroll view keeps it tappable.
          Flexible(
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
                            onPressed: widget.onClear,
                            child: const Text('تفريغ')),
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
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 9),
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
                              color:
                                  remainingForFree == 0 ? successGreen : gold,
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
                            color: dark ? const Color(0xFF1B0F0F) : creamCard,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: dark
                                  ? const Color(0xFFE21B23)
                                      .withValues(alpha: .75)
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
                                          fontSize: 10.5,
                                          color: cs.onSurfaceVariant),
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
                            onPressed: _applyCoupon,
                            child: const Text('تطبيق')),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Icon(Icons.star_rounded, color: gold, size: 17),
                        const SizedBox(width: 5),
                        Text('بيانات التوصيل',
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
                            decoration: _cartField('الاسم',
                                icon: Icons.person_outline, dark: dark),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _phone,
                            keyboardType: TextInputType.phone,
                            textDirection: TextDirection.ltr,
                            readOnly: widget.lockPhone,
                            decoration: _cartField(
                              widget.lockPhone
                                  ? 'رقم حسابك (ثابت)'
                                  : 'رقم الموبايل',
                              icon: widget.lockPhone
                                  ? Icons.lock_outline_rounded
                                  : Icons.phone_outlined,
                              dark: dark,
                            ),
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
                    goldBanner(context,
                        text: 'مميزات أبو ستّه', gold: gold, dark: dark),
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
                            value: _deliveryFee == 0
                                ? 'مجاني'
                                : '$_deliveryFee ج.م',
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
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15)),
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
                  ],
                ],
              ),
            ),
          ),
          if (widget.lines.isNotEmpty) ...[
            if (_errorText != null) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFE4141C).withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: const Color(0xFFE4141C).withValues(alpha: .35)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline,
                        color: Color(0xFFE4141C), size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorText!,
                        style: const TextStyle(
                            color: Color(0xFFE4141C),
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(99),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFE21B23).withValues(alpha: .45),
                    blurRadius: 22,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: FilledButton.icon(
                onPressed: _confirmInApp,
                icon:
                    const Icon(Icons.check_circle_outline, color: Colors.white),
                label: Text(
                  'تأكيد الطلب داخل التطبيق · $_finalTotal ج.م',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFE4141C),
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
          ],
        ],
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
