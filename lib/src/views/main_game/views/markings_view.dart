import 'package:cluein_app/src/utils/constant_utils.dart';
import 'package:cluein_app/src/utils/keyboard_utils.dart';
import 'package:cluein_app/src/utils/screen_utils.dart';
import 'package:cluein_app/src/utils/widget_utils.dart';
import 'package:cluein_app/src/views/main_game/main_game_view.dart';
import 'package:cluein_app/src/views/shared_components/ads/custom_markings_layout.dart';
import 'package:cluein_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

typedef CloseDialogAndSaveStateCallback = Function(EntityType entityType, String currentEntity, String currentPlayerName);
typedef CloseDialogAndResetCellCallback = Function(EntityType entityType, String currentEntity, String currentPlayerName);
typedef SetStateAndPopIfNeededCallback = Function(String text,
    EntityType entityType,
    String currentEntity,
    String currentPlayerName
);


class MarkingsView extends StatefulWidget {
  final Color primaryColorSetting;
  // final CloseDialogAndSaveStateCallback closeDialogCallback;
  final SetStateAndPopIfNeededCallback setStateAndPopIfNeededCallback;
  final CloseDialogAndResetCellCallback closeDialogAndResetCellCallback;

  final List<String> currentMarkings;
  final EntityType entityType;
  final String currentEntity;
  final String currentPlayerName;

  final bool selectMultipleMarkingsAtOnceSetting;

  const MarkingsView({
    super.key,
    required this.primaryColorSetting,

    // required this.closeDialogCallback,
    required this.closeDialogAndResetCellCallback,
    required this.setStateAndPopIfNeededCallback,

    required this.currentMarkings,
    required this.entityType,
    required this.currentEntity,
    required this.currentPlayerName,

    required this.selectMultipleMarkingsAtOnceSetting,
  });


  @override
  State<StatefulWidget> createState() {
    return MarkingsViewState();
  }

}

class MarkingsViewState extends State<MarkingsView> {

  List<String> selectedMarkingsFromDialogState = [];

  @override
  void initState() {
    super.initState();

    selectedMarkingsFromDialogState = widget.currentMarkings;
  }

  _resetCellButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: ElevatedButton(
        style: ButtonStyle(
          backgroundColor: MaterialStateProperty.all<Color>(widget.primaryColorSetting),
          minimumSize: MaterialStateProperty.all(const Size(0, 40)),
          padding: MaterialStateProperty.all(const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
        ),
        onPressed: () async {
          widget.closeDialogAndResetCellCallback(widget.entityType, widget.currentEntity, widget.currentPlayerName);
          Navigator.pop(context, true);
        },
        child: Text("Reset cell", style: GoogleFonts.plusJakartaSans(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w500)),
      ),
    );
  }

  _dismissDialogButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: ElevatedButton(
        style: ButtonStyle(
          backgroundColor: MaterialStateProperty.all<Color>(widget.primaryColorSetting),
          minimumSize: MaterialStateProperty.all(const Size(0, 40)),
          padding: MaterialStateProperty.all(const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
        ),
        onPressed: () async {
          Navigator.pop(context, false);
        },
        child: Text("Go back", style: GoogleFonts.plusJakartaSans(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w500)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: null,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Center(
                child: Text(
                  'Current markings',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: widget.primaryColorSetting,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: radiusLarge,
                side: BorderSide(color: widget.primaryColorSetting, width: 2),
              ),
              child: SizedBox(
                height: 88,
                child: widget.currentMarkings.isEmpty ? Container() : CustomMarkingsLayout(
                  isPartOfDialog: true,
                  children: widget.currentMarkings.map((marking) {
                    return _maybeMarkerVanilla(marking, () {
                      setStateAndPopIfNeededCallback(marking,  widget.entityType, widget.currentEntity, widget.currentPlayerName);
                    });
                  }).toList(),
                ),
              ),
            ),
            WidgetUtils.spacer(2.5),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Center(
                child: Text(
                  'Select a marker for ${widget.entityType.name} / ${widget.currentPlayerName.split(ConstantUtils.UNIQUE_NAME_DELIMITER).firstOrNull ?? widget.currentPlayerName}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: widget.primaryColorSetting,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _divider(),
            Text(
              'Symbols',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: widget.primaryColorSetting,
              ),
            ),
            WidgetUtils.spacer(2.5),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _symbolButton(Colors.teal, Icons.check, ConstantUtils.tick),
                  const SizedBox(width: 10),
                  _symbolButton(Colors.amber, Icons.warning, ConstantUtils.questionMark),
                  const SizedBox(width: 10),
                  _symbolButton(Colors.redAccent, Icons.close, ConstantUtils.cross),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _divider(),
            Text(
              'Numbers',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: widget.primaryColorSetting,
              ),
            ),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: ScreenUtils.isPortraitOrientation(context) ? 6 : 12,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 1.15,
              children: [
                _maybeMarker("1", selectedMarkingsFromDialogState.contains("1"), () {
                  setStateAndPopIfNeededCallback("1", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("2", selectedMarkingsFromDialogState.contains("2"), () {
                  setStateAndPopIfNeededCallback("2", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("3", selectedMarkingsFromDialogState.contains("3"),  () {
                  setStateAndPopIfNeededCallback("3", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("4", selectedMarkingsFromDialogState.contains("4"), () {
                  setStateAndPopIfNeededCallback("4", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("5", selectedMarkingsFromDialogState.contains("5"),  () {
                  setStateAndPopIfNeededCallback("5", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("6", selectedMarkingsFromDialogState.contains("6"),  () {
                  setStateAndPopIfNeededCallback("6", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("7", selectedMarkingsFromDialogState.contains("7"),  () {
                  setStateAndPopIfNeededCallback("7", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("8", selectedMarkingsFromDialogState.contains("8"),  () {
                  setStateAndPopIfNeededCallback("8", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("9", selectedMarkingsFromDialogState.contains("9"),  () {
                  setStateAndPopIfNeededCallback("9", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("10", selectedMarkingsFromDialogState.contains("10"),  () {
                  setStateAndPopIfNeededCallback("10", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("11", selectedMarkingsFromDialogState.contains("11"),  () {
                  setStateAndPopIfNeededCallback("11", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("12", selectedMarkingsFromDialogState.contains("12"),  () {
                  setStateAndPopIfNeededCallback("12", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
              ],
            ),
            const SizedBox(height: 12),
            _divider(),
            Text(
              'Letters',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: widget.primaryColorSetting,
              ),
            ),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: ScreenUtils.isPortraitOrientation(context) ? 6 : 12,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 1.15,
              children: [
                _maybeMarker("A", selectedMarkingsFromDialogState.contains("A"), () {
                  setStateAndPopIfNeededCallback("A", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("B", selectedMarkingsFromDialogState.contains("B"), () {
                  setStateAndPopIfNeededCallback("B", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("C", selectedMarkingsFromDialogState.contains("C"),  () {
                  setStateAndPopIfNeededCallback("C", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("D", selectedMarkingsFromDialogState.contains("D"), () {
                  setStateAndPopIfNeededCallback("D", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("E", selectedMarkingsFromDialogState.contains("E"),  () {
                  setStateAndPopIfNeededCallback("E", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("F", selectedMarkingsFromDialogState.contains("F"),  () {
                  setStateAndPopIfNeededCallback("F", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("G", selectedMarkingsFromDialogState.contains("G"),  () {
                  setStateAndPopIfNeededCallback("G", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("H", selectedMarkingsFromDialogState.contains("H"),  () {
                  setStateAndPopIfNeededCallback("H", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("I", selectedMarkingsFromDialogState.contains("I"),  () {
                  setStateAndPopIfNeededCallback("I", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("J", selectedMarkingsFromDialogState.contains("J"),  () {
                  setStateAndPopIfNeededCallback("J", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("K", selectedMarkingsFromDialogState.contains("K"),  () {
                  setStateAndPopIfNeededCallback("K", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
                _maybeMarker("L", selectedMarkingsFromDialogState.contains("L"),  () {
                  setStateAndPopIfNeededCallback("L", widget.entityType, widget.currentEntity, widget.currentPlayerName);
                }),
              ],
            ),
            WidgetUtils.spacer(2.5),
            _divider(),
          ],
        ),
      ),
      bottomNavigationBar: Row(
        children: [
          Expanded(
            child: _dismissDialogButton(),
          ),
          Expanded(
            child: _resetCellButton(),
          ),
        ],
      ),
    );
  }

  setStateAndPopIfNeededCallback(String currentMarking, EntityType entityType, String currentEntity, String currentPlayerName) {
    KeyboardUtils.mediumImpact();
    setState(() {
      if (selectedMarkingsFromDialogState.contains(currentMarking)) {
        selectedMarkingsFromDialogState.remove(currentMarking);
      }
      else {
        selectedMarkingsFromDialogState.add(currentMarking);
      }
    });
    widget.setStateAndPopIfNeededCallback(currentMarking, widget.entityType, widget.currentEntity, widget.currentPlayerName);
  }
  
  _divider() {
    return Divider(
      height: ConstantUtils.HORIZONTAL_DIVIDER_SIZE_DEFAULT.toDouble(),
      thickness: 5,
      endIndent: 0,
      color: widget.primaryColorSetting,
    );
  }

  static const double _symbolButtonSize = 36;
  static const double _symbolIconSize = 16;

  Widget _symbolButton(Color bg, IconData icon, String marker) {
    return SizedBox(
      width: _symbolButtonSize,
      height: _symbolButtonSize,
      child: GestureDetector(
        onTap: () {
          setState(() {
            if (selectedMarkingsFromDialogState.contains(marker)) {
              selectedMarkingsFromDialogState.remove(marker);
            } else {
              selectedMarkingsFromDialogState.add(marker);
            }
          });
          widget.setStateAndPopIfNeededCallback(marker, widget.entityType, widget.currentEntity, widget.currentPlayerName);
        },
        child: CircleAvatar(
          backgroundColor: bg,
          child: Icon(icon, size: _symbolIconSize, color: Colors.white),
        ),
      ),
    );
  }

  static const double _vanillaSize = 40;
  static const double _vanillaPadding = 6;
  static const double _vanillaIconSize = 20;
  static const double _vanillaFontSize = 16;

  Widget _maybeMarkerVanilla(String text, VoidCallback onTap) {
    if (text == ConstantUtils.tick) {
      return SizedBox(
        width: _vanillaSize,
        child: Padding(
          padding: const EdgeInsets.all(_vanillaPadding),
          child: GestureDetector(
            onTap: onTap,
            child: const CircleAvatar(
              backgroundColor: Colors.teal,
              child: Icon(Icons.check, color: Colors.white, size: _vanillaIconSize),
            ),
          ),
        ),
      );
    }
    if (text == ConstantUtils.cross) {
      return SizedBox(
        width: _vanillaSize,
        child: Padding(
          padding: const EdgeInsets.all(_vanillaPadding),
          child: GestureDetector(
            onTap: onTap,
            child: const CircleAvatar(
              backgroundColor: Colors.redAccent,
              child: Icon(Icons.close, size: _vanillaIconSize, color: Colors.white),
            ),
          ),
        ),
      );
    }
    if (text == ConstantUtils.questionMark) {
      return SizedBox(
        width: _vanillaSize,
        child: Padding(
          padding: const EdgeInsets.all(_vanillaPadding),
          child: GestureDetector(
            onTap: onTap,
            child: const CircleAvatar(
              backgroundColor: Colors.amber,
              child: Icon(Icons.warning, size: _vanillaIconSize, color: Colors.white),
            ),
          ),
        ),
      );
    }
    return SizedBox(
      width: _vanillaSize,
      child: Padding(
        padding: const EdgeInsets.all(_vanillaPadding),
        child: GestureDetector(
          onTap: onTap,
          child: CircleAvatar(
            backgroundColor: Colors.transparent,
            child: Text(
              text,
              style: GoogleFonts.plusJakartaSans(
                fontSize: _vanillaFontSize,
                fontWeight: FontWeight.w800,
                color: widget.primaryColorSetting,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _maybeMarker(String text, bool isSelectedAlready, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: GestureDetector(
        onTap: onTap,
        child: CircleAvatar(
          backgroundColor: isSelectedAlready ? Colors.redAccent : widget.primaryColorSetting,
          child: Text(
            text,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}