import 'package:falik/core/constants/app_breakpoints.dart';
import 'package:falik/core/constants/app_spacing.dart';
import 'package:falik/core/utils/money_formatter.dart';
import 'package:falik/core/widgets/product_image.dart';
import 'package:falik/core/widgets/stock_status_badge.dart';
import 'package:falik/features/checkout/domain/entities/product.dart';
import 'package:falik/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:falik/features/checkout/presentation/mappers/product_visuals.dart';
import 'package:falik/features/checkout/presentation/sections/quantity_notice_listener.dart';
import 'package:falik/features/products/presentation/widgets/basket_bar.dart';
import 'package:falik/features/products/presentation/widgets/cart_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    // Follows the catalogue, so a stock change shows here too.
    return BlocSelector<CheckoutBloc, CheckoutState, Product>(
      selector: (state) => state.products.firstWhere(
        (candidate) => candidate.id == product.id,
        orElse: () => product,
      ),
      builder: _page,
    );
  }

  Widget _page(BuildContext context, Product product) {
    final theme = Theme.of(context);

    return QuantityNoticeListener(
      child: Scaffold(
        appBar: AppBar(title: const Text('Product')),
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.page),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppBreakpoints.maxContentWidth / 2,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Gallery(product: product),
                    const SizedBox(height: AppSpacing.lg),
                    Text(product.name, style: theme.textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      formatMoney(product.unitPriceMinor),
                      style: theme.textTheme.titleMedium,
                    ),
                    StockStatusBadge(stock: product.stock),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      product.description,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Align(
                      alignment: Alignment.centerRight,
                      child: CartControl(product: product),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: const BasketBar(),
      ),
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({required this.product});

  final Product product;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final urls = widget.product.imageUrls;
    final icon = productIcon(widget.product.id);

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: AspectRatio(
            aspectRatio: 1,
            child: urls.isEmpty
                ? ProductImage(icon: icon)
                : PageView.builder(
                    itemCount: urls.length,
                    onPageChanged: (page) => setState(() => _page = page),
                    itemBuilder: (_, index) =>
                        ProductImage(icon: icon, url: urls[index]),
                  ),
          ),
        ),
        if (urls.length > 1) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${_page + 1} / ${urls.length}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}
