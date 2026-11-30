import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pharmacash_mobile/api/pharmacash_api_client.dart';
import 'package:pharmacash_mobile/app/app_theme.dart';
import 'package:pharmacash_mobile/app/auth/google_sign_in_service.dart';
import 'package:pharmacash_mobile/app/auth/session_controller.dart';
import 'package:pharmacash_mobile/app/data/app_session.dart';
import 'package:pharmacash_mobile/bloc/locale/locale_cubit.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/routing/app_router.dart';
import 'package:provider/provider.dart';

/// Root widget: provides the API client, session and language, and wires
/// the router.
class PharmaCashApp extends StatefulWidget {
  const PharmaCashApp({
    required this.api,
    required this.session,
    required this.sessionController,
    required this.localeCubit,
    super.key,
  });

  final PharmaCashApiClient api;
  final AppSession session;
  final SessionController sessionController;
  final LocaleCubit localeCubit;

  @override
  State<PharmaCashApp> createState() => _PharmaCashAppState();
}

class _PharmaCashAppState extends State<PharmaCashApp> {
  late final GoRouter _router = createAppRouter(session: widget.session);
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
      ],
      // AppSession is a ChangeNotifier, so it needs a listenable provider.
      child: ChangeNotifierProvider<AppSession>.value(
        value: widget.session,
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
