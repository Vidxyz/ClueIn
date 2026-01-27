import 'package:cluein_app/src/infrastructure/repo/sembast_repository.dart';
import 'package:cluein_app/src/models/settings/game_settings.dart';
import 'package:cluein_app/src/utils/constant_utils.dart';
import 'package:cluein_app/src/utils/widget_utils.dart';
import 'package:cluein_app/src/views/about/about_page.dart';
import 'package:cluein_app/src/views/create_new_game/create_new_game.dart';
import 'package:cluein_app/src/views/home_page/bloc/home_page_bloc.dart';
import 'package:cluein_app/src/views/home_page/bloc/home_page_event.dart';
import 'package:cluein_app/src/views/home_page/bloc/home_page_state.dart';
import 'package:cluein_app/src/views/how_to_play/how_to_play.dart';
import 'package:cluein_app/src/views/load_game/load_game.dart';
import 'package:cluein_app/src/views/settings/settings_view.dart';
import 'package:cluein_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc';
import 'package:google_fonts/google_fonts.dart';

class HomePageView extends StatefulWidget {
  const HomePageView({super.key});

  static Route route() {
    return MaterialPageRoute<void>(builder: (_) => withBloc());
  }

  static Widget withBloc() => MultiBlocProvider(
        providers: [
          BlocProvider<HomePageBloc>(
            create: (context) => HomePageBloc(
              sembast: RepositoryProvider.of<SembastRepository>(context),
            ),
          ),
        ],
        child: const HomePageView(),
      );

  @override
  State<HomePageView> createState() => HomePageViewState();
}

class HomePageViewState extends State<HomePageView> {
  GameSettings? gameSettings;
  int numberOfPreviouslySavedGamesState = 0;

  late HomePageBloc homePageBloc;

  @override
  void initState() {
    super.initState();
    homePageBloc = BlocProvider.of<HomePageBloc>(context);
    _fetchHomePageSettings();
  }

  void _fetchHomePageSettings() {
    homePageBloc.add(const FetchHomePageSettings());
  }

  @override
  Widget build(BuildContext context) {
    final primary = gameSettings?.primaryColorSetting ?? ConstantUtils.primaryAppColor;
    return Scaffold(
      body: BlocListener<HomePageBloc, HomePageState>(
        listener: (context, state) {},
        child: BlocBuilder<HomePageBloc, HomePageState>(
          builder: (context, state) {
            if (state is HomePageSettingsFetched) {
              gameSettings = state.gameSettings;
              numberOfPreviouslySavedGamesState = state.numberOfPreviouslySavedGames;
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: _buildContent(primary),
              );
            }
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: KeyedSubtree(
                key: const ValueKey('home-loading'),
                child: WidgetUtils.progressIndicator(primary),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(Color primary) {
    final padding = MediaQuery.of(context).padding;
    final width = MediaQuery.of(context).size.width;
    final maxW = width > 500 ? 420.0 : (width - 48);
    return Container(
      key: const ValueKey('home-content'),
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFF8F7FC),
            primary.withOpacity(0.04),
            const Color(0xFFF5F4F9),
          ],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24, padding.top + 16, 24, padding.bottom + 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxW),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _appIcon(primary),
                  const SizedBox(height: 32),
                  _actionCard(
                    title: 'New Game',
                    icon: Icons.add_circle_outline,
                    primary: primary,
                    onTap: _goToCreateNewGamePage,
                  ),
                  const SizedBox(height: 10),
                  _actionCard(
                    title: 'Load Game',
                    icon: Icons.folder_open_outlined,
                    primary: primary,
                    onTap: _goToLoadGamePage,
                  ),
                  const SizedBox(height: 10),
                  _actionCard(
                    title: 'Settings',
                    icon: Icons.settings_outlined,
                    primary: primary,
                    onTap: _goToSettingsPage,
                  ),
                  const SizedBox(height: 10),
                  _actionCard(
                    title: 'How To Play',
                    icon: Icons.menu_book_outlined,
                    primary: primary,
                    onTap: _goToHowToPlayPage,
                  ),
                  const SizedBox(height: 10),
                  _actionCard(
                    title: 'About',
                    icon: Icons.info_outline,
                    primary: primary,
                    onTap: _goToAboutPage,
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _appIcon(Color primary) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.2),
            blurRadius: 24,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/icon.png',
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _actionCard({
    required String title,
    required IconData icon,
    required Color primary,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: radius,
      elevation: 0,
      shadowColor: Colors.black.withOpacity(0.06),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: const Color(0xFFEEEEF0), width: 1),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: primary.withOpacity(0.1),
                  borderRadius: radiusSmall,
                ),
                child: Icon(icon, color: primary, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: ColorConstants.textDarkPrimary,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: ColorConstants.textDarkSecondary, size: 22),
            ],
          ),
        ),
      ),
    );
  }

  void _goToCreateNewGamePage() {
    Navigator.push(
      context,
      CreateNewGameView.route(gameSettings!, numberOfPreviouslySavedGamesState),
    ).then((_) => _fetchHomePageSettings());
  }

  void _goToLoadGamePage() {
    Navigator.push(context, LoadGameView.route(gameSettings!))
        .then((_) => _fetchHomePageSettings());
  }

  void _goToSettingsPage() {
    Navigator.push(context, SettingsView.route(gameSettings!))
        .then((_) => _fetchHomePageSettings());
  }

  void _goToAboutPage() {
    Navigator.push(
      context,
      AboutPage.route(gameSettings!.primaryColorSetting),
    ).then((_) => _fetchHomePageSettings());
  }

  void _goToHowToPlayPage() {
    Navigator.push(context, HowToPlay.route(gameSettings!))
        .then((_) => _fetchHomePageSettings());
  }
}
