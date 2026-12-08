import 'package:falik/core/di/injection.dart';
import 'package:falik/core/theme/app_theme.dart';
import 'package:falik/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:falik/features/products/presentation/screens/product_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CheckoutBloc>(
      create: (_) => sl<CheckoutBloc>()..add(const CheckoutStarted()),
      child: MaterialApp(
        title: 'Falik',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const ProductListScreen(),
      ),
    );
  }
}
