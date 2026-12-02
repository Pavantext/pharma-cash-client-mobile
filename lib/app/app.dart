import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pharmacash_mobile/api/customer_api_client.dart';
import 'package:pharmacash_mobile/api/pharmacash_api_client.dart';
import 'package:pharmacash_mobile/app/app_theme.dart';
import 'package:pharmacash_mobile/app/auth/customer_session_controller.dart';
import 'package:pharmacash_mobile/app/auth/google_sign_in_service.dart';
import 'package:pharmacash_mobile/app/auth/session_controller.dart';
import 'package:pharmacash_mobile/app/data/app_mode.dart';
import 'package:pharmacash_mobile/app/data/app_session.dart';
import 'package:pharmacash_mobile/app/data/customer_session.dart';
import 'package:pharmacash_mobile/bloc/locale/locale_cubit.dart';
import 'package:pharmacash_mobile/data/counter_repository.dart';
import 'package:pharmacash_mobile/data/money_repository.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/routing/app_router.dart';
import 'package:provider/provider.dart';

/// Root widget: provides both API clients and sessions (staff counter and
/// customer wallet), the chosen side, language, and wires the router.
class PharmaCashApp extends StatefulWidget {
  const PharmaCashApp({
    required this.modeStore,
    required this.api,
    required this.session,
    required this.sessionController,
    required this.customerApi,
    required this.customerSession,
    required this.customerController,
    required this.localeCubit,
    super.key,
  });

  final AppModeStore modeStore;
  final PharmaCashApiClient api;
  final AppSession session;
  final SessionController sessionController;
  final CustomerApiClient customerApi;
  final CustomerSession customerSession;
  final CustomerSessionController customerController;
  final LocaleCubit localeCubit;

  @override
  State<PharmaCashApp> createState() => _PharmaCashAppState();
}

class _PharmaCashAppState extends State<PharmaCashApp> {
  late final GoRouter _router = createAppRouter(
    modeStore: widget.modeStore,
    session: widget.session,
    customerSession: widget.customerSession,
  );
  late final CounterRepository _counter = ApiCounterRepository(widget.api);
  late final MoneyRepository _money = ApiMoneyRepository(widget.api);
  final GoogleSignInService _google = GoogleSignInService();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: <RepositoryProvider<Object>>[
        RepositoryProvider<PharmaCashApiClient>.value(value: widget.api),
        RepositoryProvider<SessionController>.value(
          value: widget.sessionController,
        ),
        RepositoryProvider<GoogleSignInService>.value(value: _google),
        RepositoryProvider<CounterRepository>.value(value: _counter),
        RepositoryProvider<MoneyRepository>.value(value: _money),
        RepositoryProvider<CustomerApiClient>.value(value: widget.customerApi),
        RepositoryProvider<CustomerSessionController>.value(
          value: widget.customerController,
        ),
      ],
      // Sessions and the mode are ChangeNotifiers: listenable providers.
      child: MultiProvider(
        providers: <ChangeNotifierProvider<ChangeNotifier>>[
          ChangeNotifierProvider<AppModeStore>.value(value: widget.modeStore),
          ChangeNotifierProvider<AppSession>.value(value: widget.session),
          ChangeNotifierProvider<CustomerSession>.value(
            value: widget.customerSession,
          ),
        ],
        child: BlocProvider<LocaleCubit>.value(
          value: widget.localeCubit,
          child: BlocBuilder<LocaleCubit, Locale>(
            builder: (BuildContext context, Locale locale) {
              return MaterialApp.router(
                title: 'PharmaCash',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light(),
                locale: locale,
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                routerConfig: _router,
              );
            },
          ),
        ),
      ),
    );
  }
}
