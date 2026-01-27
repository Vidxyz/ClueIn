import 'package:cluein_app/src/infrastructure/repo/sembast_repository.dart';
import 'package:cluein_app/src/models/settings/game_settings.dart';
import 'package:cluein_app/src/utils/constant_utils.dart';
import 'package:cluein_app/src/utils/route_utils.dart';
import 'package:cluein_app/src/utils/screen_utils.dart';
import 'package:cluein_app/src/utils/widget_utils.dart';
import 'package:cluein_app/src/views/settings/bloc/settings_bloc.dart';
import 'package:cluein_app/src/views/settings/bloc/settings_event.dart';
import 'package:cluein_app/src/views/settings/bloc/settings_state.dart';
import 'package:cluein_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:google_fonts/google_fonts.dart';

class SettingsView extends StatefulWidget {
  static const String routeName = 'settings';

  final GameSettings gameSettings;

  const SettingsView({super.key, required this.gameSettings});

  static Route<GameSettings> route(GameSettings gameSettings) =>
      RouteUtils.slideFromRight<GameSettings>(
        MultiBlocProvider(
          providers: [
            BlocProvider<SettingsBloc>(
              create: (context) => SettingsBloc(
                sembast: RepositoryProvider.of<SembastRepository>(context),
              ),
            ),
          ],
          child: SettingsView(gameSettings: gameSettings),
        ),
      );

  @override
  State<SettingsView> createState() => SettingsViewState();
}

class SettingsViewState extends State<SettingsView> {
  late SettingsBloc settingsGameBloc;

  int primaryAppColorSettingsValue = ConstantUtils.primaryAppColor.value;
  bool selectMultipleMarkingsAtOnceSettingsValue = false;
  ClueVersion clueVersionSettingsValue = ConstantUtils.defaultClueVersion;
  Color lastSelectedColorValue = ConstantUtils.primaryAppColor;

  @override
  void initState() {
    super.initState();
    settingsGameBloc = context.read<SettingsBloc>();
    settingsGameBloc.add(const FetchSettings());
  }

  Color get _primaryColor => Color(primaryAppColorSettingsValue);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC),
      appBar: AppBar(
        title: Text(
          'Settings',
          style: GoogleFonts.plusJakartaSans(
            color: _primaryColor,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        iconTheme: IconThemeData(color: _primaryColor, size: 24),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          Navigator.pop(
            context,
            GameSettings(
              primaryColorSetting: _primaryColor,
              selectMultipleMarkingsAtOnceSetting:
                  selectMultipleMarkingsAtOnceSettingsValue,
              hasMandatoryTutorialBeenShown:
                  widget.gameSettings.hasMandatoryTutorialBeenShown,
              clueVersionSetting: clueVersionSettingsValue,
            ),
          );
        },
        child: BlocListener<SettingsBloc, SettingsState>(
          listener: (context, state) {
            if (state is SettingsFetched) {
              primaryAppColorSettingsValue = state.primaryColor;
              clueVersionSettingsValue = state.clueVersion;
              selectMultipleMarkingsAtOnceSettingsValue =
                  state.selectMultipleMarkingsAtOnce;
            }
          },
          child: BlocBuilder<SettingsBloc, SettingsState>(
            builder: (context, state) {
              if (state is SettingsFetched) {
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: _settingsList(state),
                );
              }
              return KeyedSubtree(
                key: const ValueKey('settings-loading'),
                child: WidgetUtils.progressIndicator(_primaryColor),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _settingsList(SettingsFetched state) {
    return ListView(
      key: const ValueKey('settings-list'),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        _settingsCard(
          child: Column(
            children: [
              _settingsTile(
                title: 'Primary color',
                onTap: _showColorPickerDialog,
                trailing: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: _primaryColor,
                    borderRadius: radiusSmall,
                    border: Border.all(
                      color: ColorConstants.border,
                      width: 1,
                    ),
                  ),
                ),
              ),
              _divider(),
              _settingsTile(
                title: 'Select multiple markings at once',
                subtitle:
                    'If enabled, the dialog will not be dismissed after tapping on the first marking',
                onTap: () {
                  setState(() {
                    selectMultipleMarkingsAtOnceSettingsValue =
                        !selectMultipleMarkingsAtOnceSettingsValue;
                  });
                  _updateBlocState();
                },
                trailing: Checkbox(
                  value: selectMultipleMarkingsAtOnceSettingsValue,
                  onChanged: (v) {
                    setState(() {
                      selectMultipleMarkingsAtOnceSettingsValue = v ?? false;
                    });
                    _updateBlocState();
                  },
                  fillColor: MaterialStateProperty.resolveWith<Color>((s) {
                    if (s.contains(MaterialState.disabled)) {
                      return _primaryColor.withOpacity(0.32);
                    }
                    return _primaryColor;
                  }),
                  checkColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              _divider(),
              _settingsTile(
                title: 'Clue version',
                onTap: _showClueVersionSelectDialog,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        ConstantUtils
                            .clueVersionSettingDisplayNameMap[
                                clueVersionSettingsValue]!,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _primaryColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: ColorConstants.textDarkSecondary,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _settingsCard({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: radius,
        border: Border.all(color: const Color(0xFFEEEEF0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  Widget _settingsTile({
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    required Widget trailing,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: ColorConstants.textDarkPrimary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: ColorConstants.textDarkSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _divider() {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 20,
      endIndent: 20,
      color: const Color(0xFFEEEEF0),
    );
  }

  void _showClueVersionSelectDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState2) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: radiusLarge),
              title: Text(
                'Select version',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w700,
                  color: _primaryColor,
                ),
              ),
              content: SizedBox(
                width: ScreenUtils.getScreenWidth(context) * 0.7,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: ConstantUtils.clueVersionOptions.length,
                  itemBuilder: (context, index) {
                    final v = ConstantUtils.clueVersionOptions[index];
                    final selected =
                        clueVersionSettingsValue.name == v.name;
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      leading: Checkbox(
                        value: selected,
                        onChanged: (val) {
                          if (val == true) {
                            setState(() => clueVersionSettingsValue = v);
                            setState2(() {});
                            _updateBlocState();
                          }
                        },
                        fillColor: MaterialStateProperty.resolveWith<Color>(
                            (s) => _primaryColor),
                        checkColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      title: Text(
                        ConstantUtils.clueVersionSettingDisplayNameMap[v]!,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w500,
                          fontSize: 15,
                        ),
                      ),
                      onTap: () {
                        setState(() => clueVersionSettingsValue = v);
                        setState2(() {});
                        _updateBlocState();
                      },
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Done',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w600,
                      color: _primaryColor,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showColorPickerDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: radiusLarge),
          title: Text(
            'Select color',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700,
              color: _primaryColor,
            ),
          ),
          content: SingleChildScrollView(
            child: ColorPicker(
              pickerColor: _primaryColor,
              onColorChanged: (c) => lastSelectedColorValue = c,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  primaryAppColorSettingsValue =
                      ConstantUtils.primaryAppColor.value;
                });
                _updateBlocState();
                Navigator.of(context).pop();
              },
              child: Text(
                'Reset to default',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _primaryColor,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  primaryAppColorSettingsValue = lastSelectedColorValue.value;
                });
                _updateBlocState();
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _updateBlocState() {
    settingsGameBloc.add(
      SettingsUpdated(
        primaryColor: primaryAppColorSettingsValue,
        selectMultipleMarkingsAtOnce: selectMultipleMarkingsAtOnceSettingsValue,
        selectedClueVersion: clueVersionSettingsValue,
      ),
    );
  }
}
