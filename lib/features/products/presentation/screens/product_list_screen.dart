import 'package:falik/core/constants/app_breakpoints.dart';
import 'package:falik/core/constants/app_spacing.dart';
import 'package:falik/core/debug/mock_scenario_menu.dart';
import 'package:falik/core/navigation/fade_slide_route.dart';
import 'package:falik/core/widgets/fade_slide_in.dart';
import 'package:falik/core/widgets/status_view.dart';
import 'package:falik/features/checkout/domain/entities/product.dart';
import 'package:falik/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:falik/features/checkout/presentation/mappers/checkout_message_mapper.dart';
import 'package:falik/features/checkout/presentation/sections/quantity_notice_listener.dart';
import 'package:falik/features/checkout/presentation/widgets/product_skeleton.dart';
import 'package:falik/features/products/presentation/screens/product_detail_screen.dart';
import 'package:falik/features/products/presentation/widgets/basket_bar.dart';
import 'package:falik/features/products/presentation/widgets/product_grid_card.dart';
import 'package:falik/features/products/presentation/widgets/product_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Stateful only to remember whether the user picked list or grid.
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  bool _isGrid = false;

  @override
  Widget build(BuildContext context) {
    return QuantityNoticeListener(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Shop'),
          actions: [
            IconButton(
              tooltip: _isGrid ? 'Show as list' : 'Show as grid',
              icon: Icon(
                _isGrid ? Icons.view_list_outlined : Icons.grid_view_outlined,
              ),
              onPressed: () => setState(() => _isGrid = !_isGrid),
            ),
            const MockScenarioMenu(),
          ],
        ),
        body: SafeArea(bottom: false, child: _Catalogue(isGrid: _isGrid)),
        bottomNavigationBar: const BasketBar(),
      ),
    );
  }
}

class _Catalogue extends StatelessWidget {
  const _Catalogue({required this.isGrid});

  final bool isGrid;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CheckoutBloc, CheckoutState>(
      buildWhen: (previous, current) =>
          previous.catalogStatus != current.catalogStatus ||
          previous.products != current.products,
      builder: (context, state) => switch (state.catalogStatus) {
        CatalogStatus.initial ||
        CatalogStatus.loading => const SingleChildScrollView(
          padding: EdgeInsets.all(AppSpacing.page),
          child: CheckoutSkeleton(),
        ),
        CatalogStatus.failure => StatusView(
          icon: Icons.cloud_off_outlined,
          title: "Couldn't load products",
          message: state.catalogFailure?.toMessage() ?? '',
          actionLabel: 'Retry',
          onAction: () =>
              context.read<CheckoutBloc>().add(const CheckoutStarted()),
        ),
        CatalogStatus.ready => _Products(
          products: state.products,
          isGrid: isGrid,
        ),
      },
    );
  }
}

/// The loaded products. Only rows near the screen are built, and the next page
/// is requested as the end gets close.
class _Products extends StatelessWidget {
  const _Products({required this.products, required this.isGrid});

  static const double _prefetchExtent = 600;
  static const double _gridCellWidth = 220;
  static const double _gridPhotoHeight = 130;
  static const double _gridDetailsHeight = 170;
  static const int _animatedItems = 6;

  final List<Product> products;
  final bool isGrid;

  bool _loadMoreIfNearEnd(BuildContext context, ScrollMetrics metrics) {
    final bloc = context.read<CheckoutBloc>();
    // After a failure only the Retry button asks again.
    if (metrics.extentAfter < _prefetchExtent &&
        bloc.state.pageStatus == PageStatus.idle &&
        bloc.state.hasMoreProducts) {
      bloc.add(const NextProductsRequested());
    }
    return false;
  }

  Widget _item(BuildContext context, int index) {
    final product = products[index];
    void open() => Navigator.of(context).push(
      fadeSlideRoute<void>(context, ProductDetailScreen(product: product)),
    );
    final item = isGrid
        ? ProductGridCard(product: product, onTap: open)
        : ProductTile(product: product, onTap: open);

    return KeyedSubtree(
      key: ValueKey(product.id),
      child: index < _animatedItems
          ? FadeSlideIn(index: index, child: item)
          : item,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Covers screens tall enough that the first page needs no scrolling.
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => _loadMoreIfNearEnd(context, n.metrics),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (n) => _loadMoreIfNearEnd(context, n.metrics),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppBreakpoints.maxContentWidth,
            ),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  sliver: isGrid
                      ? SliverGrid.builder(
                          gridDelegate:
                              SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: _gridCellWidth,
                                crossAxisSpacing: AppSpacing.radius,
                                mainAxisSpacing: AppSpacing.lg,
                                // Grows with the user's text size.
                                mainAxisExtent:
                                    _gridPhotoHeight +
                                    MediaQuery.textScalerOf(context)
                                        .scale(_gridDetailsHeight),
                              ),
                          itemCount: products.length,
                          itemBuilder: _item,
                        )
                      : SliverList.separated(
                          itemCount: products.length,
                          separatorBuilder: (_, _) => const Divider(),
                          itemBuilder: _item,
                        ),
                ),
                const SliverToBoxAdapter(child: _PageFooter()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Spinner, retry or end-of-list note under the products.
class _PageFooter extends StatelessWidget {
  const _PageFooter();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return BlocSelector<CheckoutBloc, CheckoutState, (PageStatus, bool, int)>(
      selector: (state) =>
          (state.pageStatus, state.hasMoreProducts, state.products.length),
      builder: (context, selected) {
        final (status, hasMore, count) = selected;

        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: Center(
            child: switch (status) {
              PageStatus.failure => TextButton.icon(
                onPressed: () => context.read<CheckoutBloc>().add(
                  const NextProductsRequested(),
                ),
                icon: const Icon(Icons.refresh),
                label: const Text("Couldn't load more. Retry"),
              ),
              PageStatus.loading => const CircularProgressIndicator(),
              // Nothing to say until the end of the list comes close.
              _ when hasMore => const SizedBox.shrink(),
              _ => Text(
                'All $count products shown',
                style: textTheme.bodySmall,
              ),
            },
          ),
        );
      },
    );
  }
}
