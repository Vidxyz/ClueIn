import 'dart:math';

import 'package:cluein_app/src/utils/constant_utils.dart';
import 'package:cluein_app/src/utils/keyboard_utils.dart';
import 'package:cluein_app/src/utils/widget_utils.dart';
import 'package:cluein_app/src/views/create_new_game/bloc/create_new_game_bloc.dart';
import 'package:cluein_app/src/views/create_new_game/bloc/create_new_game_event.dart';
import 'package:cluein_app/src/views/create_new_game/bloc/create_new_game_state.dart';
import 'package:cluein_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:numberpicker/numberpicker.dart';

class AddBasicGameDetailsView extends StatefulWidget {
  final Color primaryAppColorFromSetting;
  final int numberOfPreviouslySavedGames;
  
  const AddBasicGameDetailsView({super.key,
    required this.primaryAppColorFromSetting,
    required this.numberOfPreviouslySavedGames,
  });


  @override
  State<StatefulWidget> createState() {
    return AddBasicGameDetailsViewState();
  }
}

class AddBasicGameDetailsViewState extends State<AddBasicGameDetailsView> with AutomaticKeepAliveClientMixin, WidgetsBindingObserver  {
  @override
  bool get wantKeepAlive => true;

  final List<String> playerNamesHint = ["Me", "P2", "P3", "P4", "P5", "P6"];

  int totalPlayerCountState = 6;

  late CreateNewGameBloc _createNewGameBloc;

  TextEditingController gameNameController = TextEditingController();

  List<TextEditingController> playerNameControllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];
  bool shouldGameNameBeReset = true;
  bool shouldPlayerNamesBeReset = true;

  @override
  void initState() {
    super.initState();

    _createNewGameBloc = BlocProvider.of<CreateNewGameBloc>(context);

    if (shouldGameNameBeReset) {
      gameNameController.text = "Game ${widget.numberOfPreviouslySavedGames + 1}";
      shouldGameNameBeReset = false;
    }

    if (shouldPlayerNamesBeReset) {
      playerNameControllers.asMap().entries.forEach((element) {
        playerNameControllers[element.key].text = playerNamesHint[element.key];
      });
      shouldPlayerNamesBeReset = false;
    }

    final currentState = _createNewGameBloc.state;
    if (currentState is NewGameDetailsModified) {
      _createNewGameBloc.add(
          NewGameDetailedChanged(
              gameName: gameNameController.text,
              totalPlayers: currentState.totalPlayers,
              playerNames: {
                0: playerNameControllers[0].text,
                1: playerNameControllers[1].text,
                2: playerNameControllers[2].text,
                3: playerNameControllers[3].text,
                4: playerNameControllers[4].text,
                5: playerNameControllers[5].text,
              },
              initialCards: currentState.initialCards
          )
      );
    }

  }

  @override
  void dispose() {
    super.dispose();
    gameNameController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return  BlocListener<CreateNewGameBloc, CreateNewGameState>(
      listener: (context, state) {
        if (state is NewGameDetailsModified) {
          state.playerNames.entries.forEach((element) {
            playerNameControllers[element.key].text = element.value;
            playerNameControllers[element.key].selection = TextSelection.fromPosition(TextPosition(offset: element.value.length));
          });
        }
      },
      child: BlocBuilder<CreateNewGameBloc, CreateNewGameState>(
        builder: (context, state) {
          if (state is NewGameDetailsModified) {
            final pad = MediaQuery.of(context).padding;
            final horizontal = 20.0 + (MediaQuery.of(context).size.width > 400 ? 12.0 : 0.0);
            return ScrollConfiguration(
              behavior: const ScrollBehavior(),
              child: GlowingOverscrollIndicator(
                axisDirection: AxisDirection.down,
                color: widget.primaryAppColorFromSetting,
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(horizontal, pad.top + 16, horizontal, pad.bottom + 100),
                  child: Center(
                    child: GestureDetector(
                      onTap: () => KeyboardUtils.hideKeyboard(context),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: WidgetUtils.skipNulls([
                          _sectionCard(
                            child: _renderGameNameView(),
                          ),
                          const SizedBox(height: 16),
                          _sectionCard(
                            child: _renderTotalPlayers(),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'You are P1',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              color: widget.primaryAppColorFromSetting,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _sectionCard(
                            child: _renderParticipantsList(state),
                          ),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }
          else {
            return WidgetUtils.progressIndicator(widget.primaryAppColorFromSetting);
          }
        }),
      );
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: radius,
        border: Border.all(color: const Color(0xFFEEEEF0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  _renderParticipantsList(NewGameDetailsModified state) {
    return ListView.builder(
        shrinkWrap: true,
        itemCount: totalPlayerCountState,
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              children: [
                Expanded(
                    flex: 1,
                    child: Center(
                      child: Text(
                        'P${index + 1}',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: index == 0 ? widget.primaryAppColorFromSetting : ColorConstants.textDarkPrimary,
                        ),
                      ),
                    )
                ),
                Expanded(
                    flex: 7,
                    child: Column(
                      children: WidgetUtils.skipNulls([
                        TextFormField(
                         controller: playerNameControllers[index],
                          textCapitalization: TextCapitalization.words,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(ConstantUtils.maxPlayerNameCharacters),
                            ],
                          onChanged: (text) {
                            final currentState = _createNewGameBloc.state;
                            if (currentState is NewGameDetailsModified) {
                              Map<int, String> newList = Map.from(currentState.playerNames);
                              newList[index] = text.trim().capitalize();
                              _createNewGameBloc.add(
                                  NewGameDetailedChanged(
                                      gameName: currentState.gameName,
                                      totalPlayers: currentState.totalPlayers,
                                      playerNames: newList,
                                      initialCards: currentState.initialCards
                                  )
                              );
                            }
                          },
                          keyboardType: TextInputType.name,
                          decoration: InputDecoration(
                            hintText: playerNamesHint[index],
                            hintStyle: GoogleFonts.plusJakartaSans(color: ColorConstants.textDarkSecondary, fontSize: 14),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            filled: true,
                            fillColor: const Color(0xFFF8F7FC),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: radiusSmall,
                              borderSide: BorderSide(color: widget.primaryAppColorFromSetting.withOpacity(0.4)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: radiusSmall,
                              borderSide: BorderSide(color: widget.primaryAppColorFromSetting, width: 2),
                            ),
                            border: OutlineInputBorder(borderRadius: radiusSmall),
                            suffixIcon: IconButton(
                              onPressed: () {
                                playerNameControllers[index].clear();
                                final currentState = _createNewGameBloc.state;
                                if (currentState is NewGameDetailsModified) {
                                  final newList = Map<int, String>.from(currentState.playerNames);
                                  newList[index] = '';
                                  _createNewGameBloc.add(
                                    NewGameDetailedChanged(
                                      gameName: currentState.gameName,
                                      totalPlayers: currentState.totalPlayers,
                                      playerNames: newList,
                                      initialCards: currentState.initialCards,
                                    ),
                                  );
                                }
                              },
                              icon: Icon(Icons.clear_rounded, size: 20, color: ColorConstants.textDarkSecondary),
                            ),
                          ),
                        ),
                      ]),
                    )
                ),
              ],
            ),
          );
        }
    );
  }

  _renderTotalPlayers() {
    return Row(
      mainAxisSize: MainAxisSize.max,
      children: [
        Expanded(
          flex: 5,
          child: Center(
            child: Text(
              'Total Players',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: ColorConstants.textDarkPrimary,
              ),
            ),
          ),
        ),
        Expanded(
          flex: 8,
          child: NumberPicker(
            selectedTextStyle: GoogleFonts.plusJakartaSans(
              color: widget.primaryAppColorFromSetting,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
            textStyle: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              color: ColorConstants.textDarkSecondary,
            ),
            value: totalPlayerCountState,
            minValue: 2,
            maxValue: 6,
            onChanged: (value) {
              setState(() => totalPlayerCountState = max(min(value, 6), 2));
              final currentState = _createNewGameBloc.state;
              if (currentState is NewGameDetailsModified) {
                _createNewGameBloc.add(
                  NewGameDetailedChanged(
                    gameName: currentState.gameName,
                    totalPlayers: totalPlayerCountState,
                    playerNames: currentState.playerNames,
                    initialCards: currentState.initialCards,
                  ),
                );
              }
            },
          ),
        ),
      ],
    );
  }

  _renderGameNameView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Game name',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: ColorConstants.textDarkPrimary,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          textCapitalization: TextCapitalization.words,
          style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
          controller: gameNameController,
          onChanged: (text) {
            if (text.trim().isEmpty) gameNameController.clear();
            final currentState = _createNewGameBloc.state;
            if (currentState is NewGameDetailsModified) {
              _createNewGameBloc.add(
                NewGameDetailedChanged(
                  gameName: text.trim(),
                  totalPlayers: currentState.totalPlayers,
                  playerNames: currentState.playerNames,
                  initialCards: currentState.initialCards,
                ),
              );
            }
          },
          decoration: InputDecoration(
            hintText: 'Enter game name',
            hintStyle: GoogleFonts.plusJakartaSans(color: ColorConstants.textDarkSecondary, fontWeight: FontWeight.w500),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            filled: true,
            fillColor: const Color(0xFFF8F7FC),
            enabledBorder: OutlineInputBorder(
              borderRadius: radiusSmall,
              borderSide: BorderSide(color: widget.primaryAppColorFromSetting.withOpacity(0.4)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: radiusSmall,
              borderSide: BorderSide(color: widget.primaryAppColorFromSetting, width: 2),
            ),
            border: OutlineInputBorder(borderRadius: radiusSmall),
            suffixIcon: IconButton(
              onPressed: () {
                gameNameController.clear();
                final currentState = _createNewGameBloc.state;
                if (currentState is NewGameDetailsModified) {
                  _createNewGameBloc.add(
                    NewGameDetailedChanged(
                      gameName: '',
                      totalPlayers: currentState.totalPlayers,
                      playerNames: currentState.playerNames,
                      initialCards: currentState.initialCards,
                    ),
                  );
                }
              },
              icon: Icon(Icons.clear_rounded, size: 20, color: ColorConstants.textDarkSecondary),
            ),
          ),
        ),
      ],
    );
  }
}