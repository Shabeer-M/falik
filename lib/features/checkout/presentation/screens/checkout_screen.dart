import 'dart:async';

import 'package:flutter/material.dart';

import 'package:falik/features/checkout/domain/value_objects/checkout_limits.dart';

import '../../../../core/constants/app_breakpoints.dart';
import '../../../../core/constants/app_motion.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/models/product_view_data.dart';
import '../../../../core/navigation/fade_slide_route.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../models/order_totals.dart';
import '../models/promo.dart';
import '../widgets/basket_header.dart';
import '../widgets/checkout_app_bar.dart';
import '../widgets/checkout_bottom_bar.dart';
import '../widgets/checkout_error_view.dart';
import '../widgets/checkout_step_indicator.dart';
import '../widgets/empty_basket_view.dart';
import '../widgets/order_summary.dart';
import '../widgets/product_list.dart';
import '../widgets/product_skeleton.dart';
import '../widgets/promo_code_section.dart';
import '../widgets/remove_item_sheet.dart';
import 'order_confirmation_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    this.initialLines = dummyBasket,
    this.onLinesChanged,
    this.initialPromoCode,
    this.showStockErrors = false,
    this.showNetworkError = false,
    this.isLoading = false,
    this.isProcessing = false,
  });

  final List<BasketLine> initialLines;
  final ValueChanged<List<BasketLine>>? onLinesChanged;
  final String? initialPromoCode;
  final bool showStockErrors;
  final bool showNetworkError;
  final bool isLoading;
  final bool isProcessing;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const Duration _promoDelay = Duration(milliseconds: 600);
  static const Duration _orderDelay = Duration(milliseconds: 1400);

  late List<BasketLine> _lines = [...widget.initialLines];
  final Set<String> _removingIds = {};
  late final TextEditingController _promoController = TextEditingController(
    text: widget.initialPromoCode,
  );
  final ScrollController _scrollController = ScrollController();

  late PromoStatus _promoStatus = widget.initialPromoCode == null
      ? PromoStatus.none
      : lookUpPromo(widget.initialPromoCode!);
  late bool _showStockErrors = widget.showStockErrors;
  late bool _showNetworkError = widget.showNetworkError;
  late bool _isProcessing = widget.isProcessing;
  bool _isApplyingPromo = false;
  int _promoErrorCount = 0;

  Timer? _promoTimer;
  Timer? _orderTimer;

  int get _itemCount => _lines.fold(0, (sum, line) => sum + line.quantity);

  OrderTotals get _totals => OrderTotals.of(
    _lines,
    discountPercent: _promoStatus == PromoStatus.applied
        ? promoPercent(_promoController.text)
        : 0,
  );

  @override
  void dispose() {
    _promoTimer?.cancel();
    _orderTimer?.cancel();
    _promoController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _updateLines(List<BasketLine> lines) {
    setState(() => _lines = lines);
    widget.onLinesChanged?.call(lines);
  }

  void _setQuantity(BasketLine target, int quantity) => _updateLines([
    for (final line in _lines)
      line.product.id == target.product.id
          ? line.copyWith(quantity: quantity)
          : line,
  ]);

  Future<void> _confirmRemove(BasketLine line) async {
    final confirmed = await confirmRemoveItem(context, line.product.name);
    if (!confirmed || !mounted) return;
    setState(() => _removingIds.add(line.product.id));
  }

  void _finishRemove(String id) {
    if (!mounted) return;
    _removingIds.remove(id);
    _updateLines(_lines.where((line) => line.product.id != id).toList());
  }

  void _applyPromo() {
    final code = _promoController.text;
    if (code.isEmpty || _isApplyingPromo) return;
    FocusScope.of(context).unfocus();
    setState(() => _isApplyingPromo = true);

    _promoTimer = Timer(_promoDelay, () {
      setState(() {
        _isApplyingPromo = false;
        _promoStatus = lookUpPromo(code);
        if (_promoStatus != PromoStatus.applied) _promoErrorCount++;
      });
    });
  }

  void _clearPromo() {
    _promoController.clear();
    setState(() => _promoStatus = PromoStatus.none);
  }

  void _onPromoEdited() {
    _promoTimer?.cancel();
    setState(() {
      _isApplyingPromo = false;
      _promoStatus = PromoStatus.none;
    });
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    final duration = AppMotion.of(context, AppMotion.slow);
    if (duration == Duration.zero) {
      _scrollController.jumpTo(0);
    } else {
      _scrollController.animateTo(
        0,
        duration: duration,
        curve: AppMotion.curve,
      );
    }
  }

  void _placeOrder() {
    if (_isProcessing || _removingIds.isNotEmpty) return;
    FocusScope.of(context).unfocus();

    if (_lines.any((line) => line.quantity > line.product.stock)) {
      setState(() => _showStockErrors = true);
      _scrollToTop();
      return;
    }

    setState(() {
      _showNetworkError = false;
      _isProcessing = true;
    });
    _orderTimer = Timer(_orderDelay, _showConfirmation);
  }

  void _showConfirmation() {
    final confirmation = OrderConfirmationScreen(
      lines: _lines,
      total: _totals.total,
    );
    widget.onLinesChanged?.call(const []);
    Navigator.of(context)
        .pushReplacement(fadeSlideRoute<void>(context, confirmation));
  }

  @override
  Widget build(BuildContext context) {
    final isEmpty = !widget.isLoading && _lines.isEmpty;

    return PopScope(
      // Stay on the screen while the order is being sent.
      canPop: !_isProcessing,
      child: Scaffold(
        appBar: CheckoutAppBar(itemCount: _itemCount, onBagTap: _scrollToTop),
        body: SafeArea(
          bottom: false,
          child: isEmpty
              ? EmptyBasketView(
                  onContinue: () => Navigator.of(context).maybePop(),
                )
              : AbsorbPointer(absorbing: _isProcessing, child: _buildBody()),
        ),
        bottomNavigationBar: isEmpty
            ? null
            : CheckoutBottomBar(
                total: widget.isLoading ? null : _totals.total,
                isProcessing: _isProcessing || widget.isLoading,
                onPlaceOrder: _placeOrder,
              ),
      ),
    );
  }

  Widget _buildBody() {
    final header = FadeSlideIn(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CheckoutStepIndicator(),
          const SizedBox(height: AppSpacing.lg),
          BasketHeader(productCount: _lines.length, itemCount: _itemCount),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= AppBreakpoints.wide;

        final basket = <Widget>[
          if (_showNetworkError) ...[
            CheckoutErrorView(onRetry: _placeOrder),
            const SizedBox(height: AppSpacing.lg),
          ],
          if (widget.isLoading)
            const CheckoutSkeleton()
          else
            ProductList(
              lines: _lines,
              removingIds: _removingIds,
              showStockErrors: _showStockErrors,
              canAddMore: _itemCount < CheckoutLimits.maxTotalItems,
              onQuantityChanged: _setQuantity,
              onRemove: _confirmRemove,
              onRemoved: _finishRemove,
            ),
        ];

        final summary = <Widget>[
          if (!widget.isLoading)
            FadeSlideIn(
              index: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.sm),
                  PromoCodeSection(
                    controller: _promoController,
                    status: _promoStatus,
                    isApplying: _isApplyingPromo,
                    discount: _totals.discount,
                    errorCount: _promoErrorCount,
                    onApply: _applyPromo,
                    onRemove: _clearPromo,
                    onChanged: _onPromoEdited,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OrderSummary(totals: _totals),
                ],
              ),
            ),
        ];

        return SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppBreakpoints.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header,
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: Column(children: basket)),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(flex: 2, child: Column(children: summary)),
                      ],
                    )
                  else ...[
                    ...basket,
                    ...summary,
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
