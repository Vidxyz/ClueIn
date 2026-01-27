import 'package:cluein_app/src/utils/constant_utils.dart';
import 'package:cluein_app/src/utils/route_utils.dart';
import 'package:cluein_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutPage extends StatefulWidget {
  static const String routeName = 'about';

  final Color primaryAppColorSettingsValue;

  const AboutPage({
    super.key,
    required this.primaryAppColorSettingsValue,
  });

  static Route<bool> route(Color primaryAppColorSettingsValue) =>
      RouteUtils.slideFromRight<bool>(
        AboutPage(primaryAppColorSettingsValue: primaryAppColorSettingsValue),
      );

  @override
  State<AboutPage> createState() => AboutPageState();
}

class AboutPageState extends State<AboutPage> {
  @override
  Widget build(BuildContext context) {
    final primary = widget.primaryAppColorSettingsValue;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC),
      appBar: AppBar(
        title: Text(
          'About',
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
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        children: [
          const SizedBox(height: 24),
          _appIcon(primary),
          const SizedBox(height: 24),
          _bodyText('Designed and Created by Vidxyz'),
          const SizedBox(height: 12),
          _creatorIcon(),
          const SizedBox(height: 24),
          _bodyText('Developed using Flutter SDK for Android and iOS'),
          const SizedBox(height: 20),
          _link(
            ConstantUtils.githubIssuesUrl,
            'Feedback? Issues? Want to contribute? Click here for more',
            primary,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _appIcon(Color primary) {
    return Center(
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: primary.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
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
      ),
    );
  }

  Widget _creatorIcon() {
    return Center(
      child: GestureDetector(
        onTap: () async {
          final uri = Uri.parse(ConstantUtils.playStoreUrl);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri);
          } else {
            throw 'Could not launch $uri';
          }
        },
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFEEEEF0), width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipOval(
            child: Image.asset(
              ConstantUtils.creatorIconPath,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }

  Widget _bodyText(String text) {
    return Center(
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: ColorConstants.textDarkPrimary,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _link(String url, String label, Color primary) {
    return InkWell(
      onTap: () async {
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
        } else {
          throw 'Could not launch $uri';
        }
      },
      borderRadius: radius,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: primary,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
