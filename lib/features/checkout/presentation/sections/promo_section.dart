import 'package:falik/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:falik/features/checkout/presentation/mappers/checkout_message_mapper.dart';
import 'package:falik/features/checkout/presentation/widgets/promo_code_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

typedef _PromoView = ({
  String? appliedCode,
  int discountMinor,
  String? errorText,
  bool isValidating,
});

_PromoView _viewOf(CheckoutState state) => (
  appliedCode: state.cart.promo?.code,
  discountMinor: state.cart.discountMinor,
  errorText: switch (state.promoStatus) {
    PromoStatus.rejected => state.promoFailure?.toMessage(),
    PromoStatus.idle || PromoStatus.validating || PromoStatus.applied => null,
  },
  isValidating: state.promoStatus == PromoStatus.validating,
);

/// Connects the promo form to the Bloc. The text controller is owned by the
/// screen so typed text survives a switch between one and two columns.
class PromoSection extends StatefulWidget {
  const PromoSection({super.key, required this.controller});

  final TextEditingController controller;

  @override
  State<PromoSection> createState() => _PromoSectionState();
}

class _PromoSectionState extends State<PromoSection> {
  int _rejections = 0;

  void _apply() {
    final code = widget.controller.text.trim();
    if (code.isEmpty) return;
    FocusScope.of(context).unfocus();
    context.read<CheckoutBloc>().add(PromoCodeSubmitted(code));
  }

  void _remove() {
    widget.controller.clear();
    context.read<CheckoutBloc>().add(const PromoCodeCleared());
  }

  /// Editing a rejected code removes its error.
  void _edited() {
    final bloc = context.read<CheckoutBloc>();
    if (bloc.state.promoStatus == PromoStatus.rejected) {
      bloc.add(const PromoErrorDismissed());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CheckoutBloc, CheckoutState>(
      listenWhen: (previous, current) =>
          previous.promoStatus != current.promoStatus &&
          current.promoStatus == PromoStatus.rejected,
      listener: (_, _) => setState(() => _rejections++),
      child: BlocSelector<CheckoutBloc, CheckoutState, _PromoView>(
        selector: _viewOf,
        builder: (context, view) => PromoCodeSection(
          controller: widget.controller,
          appliedCode: view.appliedCode,
          discountMinor: view.discountMinor,
          errorText: view.errorText,
          isValidating: view.isValidating,
          errorCount: _rejections,
          onApply: _apply,
          onRemove: _remove,
          onChanged: _edited,
        ),
      ),
    );
  }
}
