import 'package:flutter/material.dart';

import 'core/navigation/fade_slide_route.dart';
import 'core/theme/app_theme.dart';
import 'features/checkout/presentation/screens/checkout_screen.dart';
import 'features/products/presentation/screens/product_list_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Falik',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: Builder(
        builder: (context) => ProductListScreen(
          onViewBasket: (lines, onChanged) => Navigator.of(context).push(
            fadeSlideRoute<void>(
              context,
              CheckoutScreen(initialLines: lines, onLinesChanged: onChanged),
            ),
          ),
        ),
      ),
    );
  }
}
