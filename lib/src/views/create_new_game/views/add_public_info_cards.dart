import 'package:cluein_app/src/models/game_card.dart';
import 'package:cluein_app/src/models/settings/game_settings.dart';
import 'package:cluein_app/src/utils/constant_utils.dart';
import 'package:cluein_app/src/utils/widget_utils.dart';
import 'package:cluein_app/src/views/create_new_game/bloc/create_new_game_bloc.dart';
import 'package:cluein_app/src/views/create_new_game/bloc/create_new_game_event.dart';
import 'package:cluein_app/src/views/create_new_game/bloc/create_new_game_state.dart';
import 'package:cluein_app/src/views/main_game/main_game_view.dart';
import 'package:cluein_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';


class AddPublicInfoCardsView extends StatefulWidget {
  final int maxCardsPublicInfo;
  final GameSettings gameSettings;

  const AddPublicInfoCardsView({
    super.key,
    required this.maxCardsPublicInfo,
    required this.gameSettings,
  });

  @override
  State<StatefulWidget> createState() {
    return AddPublicInfoCardsViewState();
  }
}

class AddPublicInfoCardsViewState extends State<AddPublicInfoCardsView> with WidgetsBindingObserver {


  Map<String, bool> characterNameToBoolMap = {};
  Map<String, bool> weaponNameToBoolMap = {};
  Map<String, bool> roomNameToBoolMap = {};

  bool isPersonSectionExpanded = true;
  bool isWeaponSectionExpanded = true;
  bool isRoomSectionExpanded = true;

  final TextEditingController nameTextFieldController = TextEditingController();
  final TextEditingController personCountTextFieldController = TextEditingController();

  late CreateNewGameBloc _createNewGameBloc;

  bool hasHintTutorialBeenShown = false;
  Map<String, String> cardDisplayNameMap = {};

  @override
  void initState() {
    super.initState();

    _createNewGameBloc = BlocProvider.of<CreateNewGameBloc>(context);
    final currentState = _createNewGameBloc.state;
    if (currentState is NewGameDetailsModified) {
      setState(() {
        nameTextFieldController.text = currentState.gameName;
        personCountTextFieldController.text = currentState.totalPlayers.toString();
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (!hasHintTutorialBeenShown) {
        hasHintTutorialBeenShown = true;
      }
    });

    if (currentState is NewGameDetailsModified) {
      characterNameToBoolMap = {};
      weaponNameToBoolMap = {};
      roomNameToBoolMap = {};
      _createNewGameBloc.add(
          NewGameDetailedChanged(
              gameName: currentState.gameName,
              totalPlayers: currentState.totalPlayers,
              playerNames: currentState.playerNames,
              initialCards: currentState.initialCards,
              publicInfoCards: []
          )
      );
    }

    cardDisplayNameMap = ConstantUtils.clueVersionToDisplayNameMap[widget.gameSettings.clueVersionSetting]!;
  }


  @override
  Widget build(BuildContext context) {
    return BlocListener<CreateNewGameBloc, CreateNewGameState>(
      listener: (context, state) {
        if (state is NewGameDetailsModified) {
          setState(() {
            nameTextFieldController.text = state.gameName;
            personCountTextFieldController.text = state.totalPlayers.toString();
          });
        }
      },
      child: BlocBuilder<CreateNewGameBloc, CreateNewGameState>(
          builder: (context, state) {
            if (state is NewGameDetailsModified) {
              final cardNames = state.publicInfoCards.map((e) => e.cardName()).toList();
              cardNames.forEach((element) {
                if (ConstantUtils.characterList.contains(element)) {
                  characterNameToBoolMap[element] = true;
                }
                else if (ConstantUtils.weaponList.contains(element)) {
                  weaponNameToBoolMap[element] = true;
                }
                else  {
                  roomNameToBoolMap[element] = true;
                }
              });

              final pad = MediaQuery.of(context).padding;
              final horizontal = 20.0 + (MediaQuery.of(context).size.width > 400 ? 12.0 : 0.0);
              return ScrollConfiguration(
                behavior: const ScrollBehavior(),
                child: GlowingOverscrollIndicator(
                  axisDirection: AxisDirection.down,
                  color: widget.gameSettings.primaryColorSetting,
                  child: SingleChildScrollView(
                    physics: const ScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(horizontal, pad.top + 8, horizontal, pad.bottom + 100),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: WidgetUtils.skipNulls([
                          WidgetUtils.divider(widget.gameSettings.primaryColorSetting),
                          const SizedBox(height: 12),
                          _renderGameNameView(state),
                          const SizedBox(height: 12),
                          _renderTotalPlayers(state),
                          const SizedBox(height: 12),
                          _renderSelectNumberOfCardsHintText(),
                          const SizedBox(height: 12),
                          _renderAllPersonCards(state),
                          const SizedBox(height: 12),
                          _renderAllWeaponsCards(state),
                          const SizedBox(height: 12),
                          _renderAllRoomsCards(state),
                        ]),
                      ),
                    ),
                  ),
                ),
              );
            }
            else {
              return WidgetUtils.progressIndicator(widget.gameSettings.primaryColorSetting);
            }
          }),
    );
  }

  _renderSelectNumberOfCardsHintText() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(
          'Select the ${widget.maxCardsPublicInfo} card(s) set aside for everyone to see.',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            color: widget.gameSettings.primaryColorSetting,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  _renderAllPersonCards(NewGameDetailsModified state) {
    return Column(
      children: [
        ExpansionPanelList(
          expansionCallback: (index, isExpanded) {
            setState(() {
              isPersonSectionExpanded = !isExpanded;
            });
          },
          children: [
            ExpansionPanel(
              headerBuilder: (BuildContext context, bool isExpanded) {
                return ListTile(
                  onTap: () {
                    setState(() {
                      isPersonSectionExpanded = !isExpanded;
                    });
                  },
                  title: Text(
                    'Characters',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      color: widget.gameSettings.primaryColorSetting,
                    ),
                  ),
                );
              },
              body: _renderCharacters(state),
              isExpanded: isPersonSectionExpanded,
            )
          ],
        ),
      ],
    );
  }

  _renderAllWeaponsCards(NewGameDetailsModified state) {
    return Column(
      children: [
        ExpansionPanelList(
          expansionCallback: (index, isExpanded) {
            setState(() {
              isWeaponSectionExpanded = !isExpanded;
            });
          },
          children: [
            ExpansionPanel(
              headerBuilder: (BuildContext context, bool isExpanded) {
                return ListTile(
                  onTap: () {
                    setState(() {
                      isWeaponSectionExpanded = !isExpanded;
                    });
                  },
                  title: Text(
                    'Weapons',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      color: widget.gameSettings.primaryColorSetting,
                    ),
                  ),
                );
              },
              body: _renderWeapons(state),
              isExpanded: isWeaponSectionExpanded,
            )
          ],
        ),
      ],
    );
  }

  _renderAllRoomsCards(NewGameDetailsModified state) {
    return Column(
      children: [
        ExpansionPanelList(
          expansionCallback: (index, isExpanded) {
            setState(() {
              isRoomSectionExpanded = !isExpanded;
            });
          },
          children: [
            ExpansionPanel(
              headerBuilder: (BuildContext context, bool isExpanded) {
                return ListTile(
                  onTap: () {
                    setState(() {
                      isRoomSectionExpanded = !isExpanded;
                    });
                  },
                  title: Text(
                    'Rooms',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      color: widget.gameSettings.primaryColorSetting,
                    ),
                  ),
                );
              },
              body: _renderRooms(state),
              isExpanded: isRoomSectionExpanded,
            )
          ],
        ),
      ],
    );
  }

  _renderCharacters(NewGameDetailsModified state) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: ConstantUtils.characterList.length,
          itemBuilder: (context, index) {
            final isDisabled = state.initialCards.map((e) => e.cardName()).contains(ConstantUtils.characterList[index]);
            return _renderInitialCardSelectViewForEntity(
                EntityType.Character,
                ConstantUtils.characterList[index],
                cardDisplayNameMap[ConstantUtils.characterList[index]]!,
                _checkBoxPersons(ConstantUtils.characterList[index], isDisabled: isDisabled),
                isDisabled: isDisabled
            );
          }
      ),
    );
  }

  _renderWeapons(NewGameDetailsModified state) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: ConstantUtils.weaponList.length,
          itemBuilder: (context, index) {
            final isDisabled = state.initialCards.map((e) => e.cardName()).contains(ConstantUtils.weaponList[index]);
            return _renderInitialCardSelectViewForEntity(
                EntityType.Weapon,
                ConstantUtils.weaponList[index],
                cardDisplayNameMap[ConstantUtils.weaponList[index]]!,
                _checkBoxWeapons(ConstantUtils.weaponList[index], isDisabled: isDisabled),
                isDisabled: isDisabled
            );
          }
      ),
    );
  }

  _renderRooms(NewGameDetailsModified state) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: ConstantUtils.roomList.length,
          itemBuilder: (context, index) {
            final isDisabled = state.initialCards.map((e) => e.cardName()).contains(ConstantUtils.roomList[index]);
            return _renderInitialCardSelectViewForEntity(
                EntityType.Room,
                ConstantUtils.roomList[index],
                cardDisplayNameMap[ConstantUtils.roomList[index]]!,
                _checkBoxRooms(ConstantUtils.roomList[index], isDisabled: isDisabled),
                isDisabled: isDisabled
            );
          }
      ),
    );
  }

  _renderInitialCardSelectViewForEntity(
      EntityType entityType,
      String entityName,
      String entityDisplayName,
      Widget child,
      {bool isDisabled = false}
      ) {
    return Row(
      children: [
        Expanded(
            flex: 2,
            child: child
        ),
        Expanded(
            flex: 8,
            child: InkWell(
              onTap: () {
                if (!isDisabled) {
                  if (entityType == EntityType.Room) {
                    setState(() {
                      roomNameToBoolMap[entityName] = !(roomNameToBoolMap[entityName] ?? false);
                    });
                    _updateBlocState(entityName, roomNameToBoolMap[entityName]);
                  }
                  else if (entityType == EntityType.Weapon) {
                    setState(() {
                      weaponNameToBoolMap[entityName] = !(weaponNameToBoolMap[entityName] ?? false);
                    });
                    _updateBlocState(entityName, weaponNameToBoolMap[entityName]);
                  }
                  else {
                    setState(() {
                      characterNameToBoolMap[entityName] = !(characterNameToBoolMap[entityName] ?? false);
                    });
                    _updateBlocState(entityName, characterNameToBoolMap[entityName]);
                  }
                }
              },
              child: Text(
                entityDisplayName,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDisabled ? Colors.grey : null
                ),
              ),
            )
        ),
      ],
    );
  }

  _checkBoxPersons(String characterName, {bool isDisabled = false}) {
    return Transform.scale(
      scale: 1.25,
      child: Checkbox(
        checkColor: Colors.white,
        fillColor: MaterialStateProperty.resolveWith<Color>((Set<MaterialState> states) {
          final c = widget.gameSettings.primaryColorSetting;
          if (states.contains(MaterialState.disabled)) {
            return c.withOpacity(.32);
          }
          return c;
        }),
        value: characterNameToBoolMap[characterName] ?? false,
        shape: const CircleBorder(),
        onChanged: (bool? value) {
          if (!isDisabled) {
            setState(() {
              characterNameToBoolMap[characterName] = value!;
            });
            _updateBlocState(characterName, value);
          }
        },
      ),
    );
  }

  _updateBlocState(String entityName, bool? value) {
    final currentState = _createNewGameBloc.state;
    if (currentState is NewGameDetailsModified) {
      if (value!) {
        _createNewGameBloc.add(
            NewGameDetailedChanged(
                gameName: currentState.gameName,
                totalPlayers: currentState.totalPlayers,
                playerNames: currentState.playerNames,
                initialCards: currentState.initialCards,
                publicInfoCards: {...currentState.publicInfoCards.map((e) => e.cardName()).toSet(), entityName}
                    .map((e) => GameCard.fromString(e))
                    .toList()
            )
        );
      }
      else {
        _createNewGameBloc.add(
            NewGameDetailedChanged(
                gameName: currentState.gameName,
                totalPlayers: currentState.totalPlayers,
                playerNames: currentState.playerNames,
                initialCards: currentState.initialCards,
                publicInfoCards: currentState.publicInfoCards.where((element) => element.cardName() != entityName).toList()
            )
        );
      }
    }
  }

  _checkBoxWeapons(String weaponName, {bool isDisabled = false}) {
    return Transform.scale(
      scale: 1.25,
      child: Checkbox(
        checkColor: Colors.white,
        fillColor: MaterialStateProperty.resolveWith<Color>((Set<MaterialState> states) {
          final c = widget.gameSettings.primaryColorSetting;
          if (states.contains(MaterialState.disabled)) {
            return c.withOpacity(.32);
          }
          return c;
        }),
        value: weaponNameToBoolMap[weaponName] ?? false,
        shape: const CircleBorder(),
        onChanged: (bool? value) {
          if (!isDisabled) {
            setState(() {
              weaponNameToBoolMap[weaponName] = value!;
            });
            _updateBlocState(weaponName, value);
          }
        },
      ),
    );
  }

  _checkBoxRooms(String roomName, {bool isDisabled = false}) {
    return Transform.scale(
      scale: 1.25,
      child: Checkbox(
        checkColor: Colors.white,
        fillColor: MaterialStateProperty.resolveWith<Color>((Set<MaterialState> states) {
          final c = widget.gameSettings.primaryColorSetting;
          if (states.contains(MaterialState.disabled)) {
            return c.withOpacity(.32);
          }
          return c;
        }),
        value: roomNameToBoolMap[roomName] ?? false,
        shape: const CircleBorder(),
        onChanged: (bool? value) {
          if (!isDisabled) {
            setState(() {
              roomNameToBoolMap[roomName] = value!;
            });
            _updateBlocState(roomName, value);
          }
        },
      ),
    );
  }


  _renderTotalPlayers(NewGameDetailsModified state) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        children: [
          const Expanded(
              flex: 5,
              child: Text(
                "Total Players",
                style: TextStyle(fontWeight: FontWeight.bold),
              )
          ),
          Expanded(
              flex: 8,
              child: TextField(
                controller: personCountTextFieldController,
                enabled: false,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintStyle: const TextStyle(color: Colors.grey),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: widget.gameSettings.primaryColorSetting,
                    ),
                  ),
                ),
              )
          ),
        ],
      ),
    );
  }

  _renderGameNameView(NewGameDetailsModified state) {
    return Column(
      children: [
        const Text("Game name", style: TextStyle(fontSize: 16),),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: TextField(
            controller: nameTextFieldController,
            textCapitalization: TextCapitalization.words,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
            enabled: false,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'Enter game name',
              hintStyle: TextStyle(color: Colors.grey, fontWeight: FontWeight.normal),
            ),
          ),
        )
      ],
    );
  }

}