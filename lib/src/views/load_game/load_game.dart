import 'package:cluein_app/src/infrastructure/repo/sembast_repository.dart';
import 'package:cluein_app/src/models/save/game_definition.dart';
import 'package:cluein_app/src/models/settings/game_settings.dart';
import 'package:cluein_app/src/utils/constant_utils.dart';
import 'package:cluein_app/src/utils/route_utils.dart';
import 'package:cluein_app/src/utils/widget_utils.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cluein_app/src/views/create_new_game/create_new_game.dart';
import 'package:cluein_app/src/views/load_game/bloc/load_game_bloc.dart';
import 'package:cluein_app/src/views/load_game/bloc/load_game_event.dart';
import 'package:cluein_app/src/views/load_game/bloc/load_game_state.dart';
import 'package:cluein_app/src/views/main_game/main_game_view.dart';
import 'package:cluein_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:timeago/timeago.dart' as timeago;

class LoadGameView extends StatefulWidget {
  final GameSettings gameSettings;

  static const String routeName = 'load-game';

  const LoadGameView({super.key, required this.gameSettings});

  static Route<bool> route(GameSettings gameSettings) =>
      RouteUtils.slideFromRight<bool>(
        MultiBlocProvider(
          providers: [
            BlocProvider<LoadGameBloc>(
              create: (context) => LoadGameBloc(
                sembast: SembastRepository(),
              ),
            ),
          ],
          child: LoadGameView(gameSettings: gameSettings),
        ),
      );

  @override
  State<LoadGameView> createState() => LoadGameViewState();
}

class LoadGameViewState extends State<LoadGameView> {
  late LoadGameBloc loadGameBloc;

  @override
  void initState() {
    super.initState();
    loadGameBloc = context.read<LoadGameBloc>();
    loadGameBloc.add(const FetchSavedGames());
  }

  @override
  Widget build(BuildContext context) {
    final primary = widget.gameSettings.primaryColorSetting;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC),
      appBar: AppBar(
        title: Text(
          'Load game',
          style: GoogleFonts.plusJakartaSans(
            color: primary,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        iconTheme: IconThemeData(color: primary, size: 24),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'LoadGameView_fab',
        onPressed: _goToCreateNewGamePage,
        backgroundColor: primary,
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 26),
      ),
      body: BlocBuilder<LoadGameBloc, LoadGameState>(
        builder: (context, state) {
          if (state is SavedGamesFetched) {
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: _buildBody(state, primary),
            );
          }
          return KeyedSubtree(
            key: const ValueKey('load-loading'),
            child: WidgetUtils.progressIndicator(primary),
          );
        },
      ),
    );
  }

  Widget _buildBody(SavedGamesFetched state, Color primary) {
    if (state.savedGames.isEmpty) {
      return KeyedSubtree(
        key: const ValueKey('load-empty'),
        child: _buildEmptyState(primary),
      );
    }
    return KeyedSubtree(
      key: const ValueKey('load-list'),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        itemCount: state.savedGames.length,
        itemBuilder: (context, index) {
          final game = state.savedGames[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _buildGameCard(game, state, primary, index),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(Color primary) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.folder_open_rounded,
              size: 64,
              color: primary.withOpacity(0.4),
            ),
            const SizedBox(height: 16),
            Text(
              'No saved games',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: ColorConstants.textDarkPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Get started by creating one!',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: ColorConstants.textDarkSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameCard(
    GameDefinition game,
    SavedGamesFetched state,
    Color primary,
    int index,
  ) {
    return Dismissible(
      key: Key(game.gameId),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) => _confirmDelete(game.gameId, primary),
      onDismissed: (direction) {
        if (direction == DismissDirection.endToStart) {
          _deleteCurrentGame(game.gameId);
        }
      },
      background: WidgetUtils.viewUnderDismissibleListTile(),
      child: Material(
        color: Colors.white,
        borderRadius: radius,
        elevation: 0,
        child: InkWell(
          onTap: () => _openSavedGame(game),
          borderRadius: radius,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: const Color(0xFFEEEEF0)),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.1),
                    borderRadius: radiusSmall,
                  ),
                  child: Icon(
                    Icons.sports_esports_rounded,
                    color: primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        game.gameName,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: ColorConstants.textDarkPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        timeago.format(game.lastSaved),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: ColorConstants.textDarkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: ColorConstants.textDarkSecondary,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmDelete(String gameId, Color primary) async {
    return (await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: radiusLarge),
            title: Text(
              'Delete saved game?',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
            content: Text(
              'This action cannot be undone.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: ColorConstants.textDarkSecondary,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text('Cancel', style: TextStyle(color: primary, fontWeight: FontWeight.w600)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFE53935),
                ),
                child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        )) ??
        false;
  }

  void _goToCreateNewGamePage() {
    final state = loadGameBloc.state;
    if (state is SavedGamesFetched) {
      Navigator.pushReplacement(
        context,
        CreateNewGameView.route(
          widget.gameSettings,
          state.savedGames.length,
        ),
      );
    }
  }

  void _openSavedGame(GameDefinition gameDefinition) {
    Navigator.push(
      context,
      MainGameView.route(
        gameDefinition: gameDefinition,
        gameSettings: widget.gameSettings,
      ),
    ).then((_) => Navigator.pop(context));
  }

  void _deleteCurrentGame(String gameId) {
    loadGameBloc.add(DeleteSavedGame(gameId: gameId));
  }
}
