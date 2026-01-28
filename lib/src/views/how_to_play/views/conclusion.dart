import 'package:cluein_app/src/models/settings/game_settings.dart';
import 'package:cluein_app/src/utils/screen_utils.dart';
import 'package:cluein_app/src/utils/widget_utils.dart';
import 'package:cluein_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Conclusion extends StatelessWidget {
  final GameSettings gameSettings;

  const Conclusion({super.key, required this.gameSettings});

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
                  'Conclusion',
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
              _p(primary, 'Pay attention to others\' accusations and who shows cards to whom.'),
              const SizedBox(height: 12),
              _p(primary, 'Whenever you see a player show another player a card after an accusation, note it in the app.'),
              const SizedBox(height: 12),
              _p(primary, 'With enough observations, you can infer the missing cards and solve the crime.'),
              const SizedBox(height: 12),
              _p(primary, 'For more on using ClueIn, tap "Help" in the game menu.'),
              const SizedBox(height: 16),
              WidgetUtils.divider(primary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _p(Color primary, String text) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: GoogleFonts.plusJakartaSans(color: primary, fontSize: 15, fontWeight: FontWeight.w500, height: 1.4),
    );
  }
}
