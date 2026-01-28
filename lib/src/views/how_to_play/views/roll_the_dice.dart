import 'package:cluein_app/src/models/settings/game_settings.dart';
import 'package:cluein_app/src/utils/screen_utils.dart';
import 'package:cluein_app/src/utils/widget_utils.dart';
import 'package:cluein_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RollTheDice extends StatelessWidget {
  final GameSettings gameSettings;

  const RollTheDice({super.key, required this.gameSettings});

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
                  'Step 1: Roll the dice',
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
              Text(
                'Roll a pair of dice and note the number. That\'s the maximum number of squares your character can move this turn.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  color: primary,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  text: 'Move into a room of your choice to make an accusation. ',
                  style: GoogleFonts.plusJakartaSans(
                    color: primary,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                  children: [
                    TextSpan(
                      text: 'If you can\'t reach a room, your turn ends.',
                      style: GoogleFonts.plusJakartaSans(
                        color: ColorConstants.errorMain,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  text: 'Some rooms have trapdoors to other rooms. ',
                  style: GoogleFonts.plusJakartaSans(
                    color: primary,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                  children: [
                    TextSpan(
                      text: 'You may use a trapdoor only once per room visit, before rolling the dice.',
                      style: GoogleFonts.plusJakartaSans(
                        color: ColorConstants.errorMain,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              WidgetUtils.divider(primary),
            ],
          ),
        ),
      ),
    );
  }
}