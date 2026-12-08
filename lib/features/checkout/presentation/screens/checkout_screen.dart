import 'package:falik/core/constants/app_breakpoints.dart';
import 'package:falik/core/constants/app_motion.dart';
import 'package:falik/core/constants/app_spacing.dart';
import 'package:falik/core/debug/mock_scenario_menu.dart';
import 'package:falik/core/navigation/fade_slide_route.dart';
import 'package:falik/core/widgets/fade_slide_in.dart';
import 'package:falik/features/checkout/domain/entities/cart.dart';
import 'package:falik/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:falik/features/checkout/presentation/screens/order_confirmation_screen.dart';
import 'package:falik/features/checkout/presentation/sections/basket_section.dart';
import 'package:falik/features/checkout/presentation/sections/order_bar_section.dart';
import 'package:falik/features/checkout/presentation/sections/promo_section.dart';
import 'package:falik/features/checkout/presentation/sections/quantity_notice_listener.dart';
import 'package:falik/features/checkout/presentation/sections/stock_notice_section.dart';
import 'package:falik/features/checkout/presentation/widgets/basket_header.dart';
import 'package:falik/features/checkout/presentation/widgets/checkout_app_bar.dart';
import 'package:falik/features/checkout/presentation/widgets/checkout_step_indicator.dart';
import 'package:falik/features/checkout/presentation/widgets/empty_basket_view.dart';
import 'package:falik/features/checkout/presentation/widgets/order_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Stateful only for its scroll and text controllers; all checkout data
/// lives in [CheckoutBloc].
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _promoController = TextEditingController();

  @override
  void dispose() {
    _scrollController.dispose();
    _promoController.dispose();
    super.dispose();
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

  void _showConfirmation(BuildContext context, CheckoutState state) {
    final order = state.placedOrder;
    if (order == null) return;

    final navigator = Navigator.of(context);
    // Close anything opened above checkout, so that is what gets replaced.
    final checkoutRoute = ModalRoute.of(context);
    navigator.popUntil((route) => route == checkoutRoute);
    navigator.pushReplacement(
      fadeSlideRoute<void>(
        context,
        OrderConfirmationScreen(order: order, items: state.cart.items),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return QuantityNoticeListener(
      child: MultiBlocListener(
        listeners: [
          BlocListener<CheckoutBloc, CheckoutState>(
            listenWhen: (previous, current) =>
                previous.submissionStatus != current.submissionStatus &&
                current.submissionStatus == SubmissionStatus.success,
            listener: _showConfirmation,
          ),
          BlocListener<CheckoutBloc, CheckoutState>(
            listenWhen: (previous, current) =>
                previous.submissionStatus != current.submissionStatus &&
                current.submissionStatus == SubmissionStatus.failure,
            listener: (_, _) => _scrollToTop(),
          ),
        ],
        child: BlocSelector<CheckoutBloc, CheckoutState, bool>(
          selector: (state) => state.isSubmitting,
          builder: (context, isSubmitting) => PopScope(
            canPop: !isSubmitting,
            child: Scaffold(
              appBar: _AppBar(onBagTap: _scrollToTop),
              body: SafeArea(
                bottom: false,
                child: AbsorbPointer(
                  absorbing: isSubmitting,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const StockNoticeSection(),
                      Expanded(
                        child: _Body(
                          scrollController: _scrollController,
                          promoController: _promoController,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              bottomNavigationBar: const OrderBarSection(),
            ),
          ),
        ),
      ),
    );
  }
}

class _AppBar extends StatelessWidget implements PreferredSizeWidget {
  const _AppBar({required this.onBagTap});

  final VoidCallback onBagTap;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return BlocSelector<CheckoutBloc, CheckoutState, int>(
      selector: (state) => state.cart.totalQuantity,
      builder: (context, count) => CheckoutAppBar(
        itemCount: count,
        onBagTap: onBagTap,
        actions: const [MockScenarioMenu()],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.scrollController, required this.promoController});

  final ScrollController scrollController;
  final TextEditingController promoController;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<CheckoutBloc, CheckoutState, bool>(
      selector: (state) => state.cart.isEmpty,
      // A cross-fade rather than a swap: the basket stays long enough for its
      // last row to animate out.
      builder: (context, isEmpty) => AnimatedSwitcher(
        duration: AppMotion.of(context, AppMotion.normal * 2),
        switchInCurve: const Interval(0.5, 1),
        switchOutCurve: const Interval(0, 0.5),
        layoutBuilder: (current, previous) =>
            Stack(fit: StackFit.expand, children: [...previous, ?current]),
        child: isEmpty
            ? EmptyBasketView(
                key: const ValueKey('empty'),
                onContinue: () => Navigator.of(context).maybePop(),
              )
            : SingleChildScrollView(
                key: const ValueKey('basket'),
                controller: scrollController,
                padding: const EdgeInsets.all(AppSpacing.page),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppBreakpoints.maxContentWidth,
                    ),
                    child: _Columns(promoController: promoController),
                  ),
                ),
              ),
      ),
    );
  }
}

/// One column on phones, basket and summary side by side when wide.
class _Columns extends StatelessWidget {
  const _Columns({required this.promoController});

  final TextEditingController promoController;

  @override
  Widget build(BuildContext context) {
    final summary = _Summary(promoController: promoController);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= AppBreakpoints.wide;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Header(),
            if (isWide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(flex: 3, child: BasketSection()),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(flex: 2, child: summary),
                ],
              )
            else ...[
              const BasketSection(),
              summary,
            ],
          ],
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return FadeSlideIn(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CheckoutStepIndicator(),
          const SizedBox(height: AppSpacing.lg),
          BlocSelector<CheckoutBloc, CheckoutState, (int, int)>(
            selector: (state) =>
                (state.cart.items.length, state.cart.totalQuantity),
            builder: (context, counts) =>
                BasketHeader(productCount: counts.$1, itemCount: counts.$2),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.promoController});

  final TextEditingController promoController;

  @override
  Widget build(BuildContext context) {
    return FadeSlideIn(
      index: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.sm),
          PromoSection(controller: promoController),
          const SizedBox(height: AppSpacing.md),
          BlocSelector<CheckoutBloc, CheckoutState, Cart>(
            selector: (state) => state.cart,
            builder: (context, cart) => OrderSummary(cart: cart),
          ),
        ],
      ),
    );
  }
}
