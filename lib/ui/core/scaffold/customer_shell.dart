import 'package:flutter/material.dart';
import 'package:pharmacash_mobile/routing/app_routes.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/ui/core/scaffold/app_shell.dart';

/// The signed-in customer frame: Wallet, Pay, Me.
class CustomerShell extends StatelessWidget {
  const CustomerShell({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return TabScaffold(
      location: location,
      tabs: <ShellTab>[
        ShellTab(
          AppRoute.customerWallet,
          Icons.account_balance_wallet_outlined,
          Icons.account_balance_wallet,
          l.navWallet,
        ),
        ShellTab(
          AppRoute.customerPay,
          Icons.qr_code_2_outlined,
          Icons.qr_code_2,
          l.navPay,
        ),
        ShellTab(
          AppRoute.customerMe,
          Icons.person_outline,
          Icons.person,
          l.navMe,
        ),
      ],
      child: child,
    );
  }
}
