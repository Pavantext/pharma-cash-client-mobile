import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/api/pharmacash_api_client.dart';
import 'package:pharmacash_mobile/app/auth/session_controller.dart';
import 'package:pharmacash_mobile/app/data/app_session.dart';
import 'package:pharmacash_mobile/bloc/counter_wallet/counter_wallet_cubit.dart';
import 'package:pharmacash_mobile/bloc/money/money_cubit.dart';
import 'package:pharmacash_mobile/bloc/owner_overview/owner_overview_cubit.dart';
import 'package:pharmacash_mobile/data/counter_repository.dart';
import 'package:pharmacash_mobile/data/money_repository.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/session_context.dart';
import 'package:pharmacash_mobile/routing/app_routes.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/ui/core/scaffold/page_scaffolds.dart';
import 'package:pharmacash_mobile/ui/screens/home/counter_section.dart';
import 'package:pharmacash_mobile/ui/screens/home/on_duty_section.dart';
import 'package:pharmacash_mobile/ui/screens/home/owner_sections.dart';
import 'package:pharmacash_mobile/utils/people.dart';
import 'package:provider/single_child_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <SingleChildWidget>[
        BlocProvider<OwnerOverviewCubit>(
          create: (BuildContext context) {
            final OwnerOverviewCubit cubit = OwnerOverviewCubit(
              api: context.read<PharmaCashApiClient>(),
            );
            final bool isAdmin =
                context.read<AppSession>().context?.user.isAdmin ?? false;
            if (isAdmin) unawaited(cubit.load());
            return cubit;
          },
        ),
        BlocProvider<CounterWalletCubit>(
          create: (BuildContext context) {
            final CounterWalletCubit cubit = CounterWalletCubit(
              repository: context.read<CounterRepository>(),
            );
            unawaited(cubit.load());
            return cubit;
          },
        ),
        // Lazy: only created when the owner's money summary is on screen.
        BlocProvider<MoneyCubit>(
          create: (BuildContext context) {
            final MoneyCubit cubit = MoneyCubit(
              repository: context.read<MoneyRepository>(),
            );
            unawaited(cubit.loadSummary());
            return cubit;
          },
        ),
      ],
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  Future<void> _refresh(BuildContext context) async {
    final OwnerOverviewCubit overview = context.read<OwnerOverviewCubit>();
    final CounterWalletCubit wallet = context.read<CounterWalletCubit>();
    final bool isAdmin =
        context.read<AppSession>().context?.user.isAdmin ?? false;
    final MoneyCubit? money = isAdmin ? context.read<MoneyCubit>() : null;
    try {
      await context.read<SessionController>().reload();
    } on ApiException {
      // The cards below show their own errors; keep the page usable.
    }
    await Future.wait<void>(<Future<void>>[
      wallet.load(),
      if (isAdmin) overview.load(),
      if (money != null) money.loadSummary(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final AppSession session = context.read<AppSession>();
    return ListenableBuilder(
      listenable: session,
      builder: (BuildContext context, Widget? _) {
        final SessionContext? current = session.context;
        if (current == null) return const SizedBox.shrink();
        final AppLocalizations l = context.l10n;
        final DateTime now = DateTime.now();
        final String greeting = switch (greetingPeriod(now)) {
          GreetingPeriod.morning => l.homeGreetingMorning,
          GreetingPeriod.afternoon => l.homeGreetingAfternoon,
          GreetingPeriod.evening => l.homeGreetingEvening,
        };
        return PageScroll(
          onRefresh: () => _refresh(context),
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Eyebrow(AppDates.longDate(now, context.languageCode)),
                      const SizedBox(height: AppSpacing.xs),
                      Semantics(
                        header: true,
                        child: Text.rich(
                          TextSpan(
                            children: <InlineSpan>[
                              TextSpan(text: '$greeting,\n'),
                              TextSpan(
                                text: firstName(current.user.fullName),
                                style: AppTypography.display(
                                  color: AppColors.inkGreen,
                                ),
                              ),
                            ],
                          ),
                          style: AppTypography.display(),
                        ),
                      ),
                    ],
                  ),
                ),
                Semantics(
                  button: true,
                  label: l.navMe,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => context.go(AppRoute.me.path),
                    child: StaffAvatar(
                      id: current.user.id,
                      name: current.user.fullName,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            SlideIn(child: OnDutySection(session: current)),
            const SizedBox(height: AppSpacing.md),
            SlideIn(index: 1, child: CounterSection(session: current)),
            if (current.user.isAdmin) ...<Widget>[
              const SizedBox(height: AppSpacing.xl),
              SectionLabel(l.moneyTitle),
              const SlideIn(index: 2, child: HomeMoneySummary()),
              const SizedBox(height: AppSpacing.xl),
              SectionLabel(l.homeSetupTitle),
              SlideIn(index: 2, child: OwnerSetupSection(me: current.user)),
              const SizedBox(height: AppSpacing.xl),
              SectionLabel(l.homeTeamTitle),
              const SlideIn(index: 3, child: TeamGlanceSection()),
            ],
          ],
        );
      },
    );
  }
}
