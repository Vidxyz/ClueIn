import 'package:cluein_app/src/models/settings/game_settings.dart';
import 'package:cluein_app/src/utils/constant_utils.dart';
import 'package:cluein_app/src/utils/screen_utils.dart';
import 'package:cluein_app/src/utils/widget_utils.dart';
import 'package:cluein_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MakeAnAccusation extends StatelessWidget {
  final GameSettings gameSettings;

  const MakeAnAccusation({super.key, required this.gameSettings});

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
                  'Step 2: Make an accusation',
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
              _p(primary, 'If you moved to a new room (by entering it or using a trapdoor), you may make an accusation.'),
              const SizedBox(height: 16),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  text: 'An accusation has the form: ',
                  style: GoogleFonts.plusJakartaSans(color: primary, fontSize: 15, fontWeight: FontWeight.w500, height: 1.4),
                  children: [
                    TextSpan(text: '"I accuse ', style: GoogleFonts.plusJakartaSans(color: ColorConstants.errorMain, fontSize: 15)),
                    TextSpan(text: '<Character>', style: GoogleFonts.plusJakartaSans(color: ColorConstants.errorMain, fontSize: 15, fontWeight: FontWeight.w600)),
                    TextSpan(text: ' of committing the crime in the ', style: GoogleFonts.plusJakartaSans(color: ColorConstants.errorMain, fontSize: 15)),
                    TextSpan(text: '<Room>', style: GoogleFonts.plusJakartaSans(color: ColorConstants.errorMain, fontSize: 15, fontWeight: FontWeight.w600)),
                    TextSpan(text: ' with the ', style: GoogleFonts.plusJakartaSans(color: ColorConstants.errorMain, fontSize: 15)),
                    TextSpan(text: '<Weapon>."', style: GoogleFonts.plusJakartaSans(color: ColorConstants.errorMain, fontSize: 15, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  text: 'For example: I accuse ',
                  style: GoogleFonts.plusJakartaSans(color: primary, fontSize: 15, fontWeight: FontWeight.w500, height: 1.4),
                  children: [
                    TextSpan(text: 'Mr. Green', style: GoogleFonts.plusJakartaSans(color: primary, fontSize: 15, fontWeight: FontWeight.w600)),
                    TextSpan(text: ' of committing the crime in the ', style: GoogleFonts.plusJakartaSans(color: primary, fontSize: 15)),
                    TextSpan(text: 'Hall', style: GoogleFonts.plusJakartaSans(color: primary, fontSize: 15, fontWeight: FontWeight.w600)),
                    TextSpan(text: ' with the ', style: GoogleFonts.plusJakartaSans(color: primary, fontSize: 15)),
                    TextSpan(text: 'Dagger.', style: GoogleFonts.plusJakartaSans(color: primary, fontSize: 15, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _p(primary, 'Other players then try to disprove your accusation by secretly showing you one of the mentioned cards, if they have it.'),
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
