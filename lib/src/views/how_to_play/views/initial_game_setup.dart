import 'package:cluein_app/src/models/settings/game_settings.dart';
import 'package:cluein_app/src/utils/constant_utils.dart';
import 'package:cluein_app/src/utils/screen_utils.dart';
import 'package:cluein_app/src/utils/widget_utils.dart';
import 'package:cluein_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class InitialGameSetup extends StatelessWidget {
  final GameSettings gameSettings;

  const InitialGameSetup({super.key, required this.gameSettings});

  @override
  Widget build(BuildContext context) {
    final primary = gameSettings.primaryColorSetting;
    final pad = MediaQuery.of(context).padding;
    final horizontal = 24.0 + (MediaQuery.of(context).size.width > 400 ? 8.0 : 0.0);
    return SizedBox(
      height: ScreenUtils.getScreenHeight(context),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(horizontal, pad.top + 16, horizontal, pad.bottom + 100),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: radiusLarge,
            border: Border.all(color: primary.withOpacity(0.3)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              WidgetUtils.divider(primary),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'Initial Setup',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: primary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              WidgetUtils.divider(primary),
              const SizedBox(height: 20),
              _paragraph(
                "There's been a murder at the Clue mansion, and everyone is a suspect! It is up to you to figure out who did what where!",
                primary,
                bold: true,
              ),
              const SizedBox(height: 16),
              _paragraph(
                'Set aside 3 cards, one from each category — Characters, Weapons and Rooms.',
                primary,
              ),
              const SizedBox(height: 12),
              _paragraph(
                'Shuffle the rest of the cards and distribute them evenly. If the cards don\'t divide evenly, flip open the extra cards for all to see.',
                primary,
              ),
              const SizedBox(height: 12),
              _paragraph(
                'Select a character and note where on the board you start. That\'s the piece you use to move around.',
                primary,
              ),
              const SizedBox(height: 12),
              _paragraph(
                'Players take turns rolling the dice and making accusations, moving clockwise.',
                primary,
              ),
              const SizedBox(height: 12),
              _paragraph('Anyone can start the game.', primary),
              const SizedBox(height: 16),
              WidgetUtils.divider(primary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _paragraph(String text, Color primary, {bool bold = false}) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: bold ? FontWeight.w600 : FontWeight.w500,
        color: primary,
        height: 1.4,
      ),
    );
  }
}