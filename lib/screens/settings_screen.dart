import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/app_colors.dart';
import '../constants/apple_typography.dart';
import '../providers/auth_provider.dart';
import '../providers/navigation_provider.dart';
import '../providers/player_provider.dart';
import '../providers/update_provider.dart';
import '../services/app_update_service.dart';
import '../utils/playback_utils.dart';
import '../widgets/apple_pressable.dart';
import '../widgets/app_update_sheet.dart';
import '../widgets/liquid_glass_bottom_bar.dart';
import '../widgets/player_controls.dart';
import '../widgets/top_status_bar_blur.dart';
import '../widgets/wavify_cached_image.dart';
import 'google_signin_screen.dart';

const LiquidGlassSettings _kSettingsGlassSettings = LiquidGlassSettings(
  glassColor: Color(0x28FFFFFF),
  thickness: 32,
  blur: 10.0,
  frost: 0.14,
  refractiveIndex: 1.24,
  lensModel: GlassLensModel.paraxial,
  lightIntensity: 1.4,
  specularSharpness: GlassSpecularSharpness.sharp,
  fresnelStrength: 1.25,
  rimLight: 0.45,
  ambientStrength: 0.8,
  ambientRim: 0.25,
  saturation: 1.15,
  lightAngle: 0.75 * math.pi,
  chromaticAberration: 0.35,
);

/// The Apple Music-style Settings screen for Wavify / Cadmium.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _highQualityAudio = true;
  bool _wifiOnly = false;
  bool _gaplessPlayback = true;
  String _appVersion = '1.0.6';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    try {
      final fullVersion = await AppUpdateService.instance.getFullVersionString();
      if (mounted) {
        setState(() {
          _appVersion = fullVersion;
        });
      }
    } catch (_) {}
  }

  Future<void> _openExternalUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        showWavifySnackBar(context, 'Could not open link');
      }
    } catch (_) {
      if (mounted) {
        showWavifySnackBar(context, 'Could not open link');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(authProvider);
    final currentSong = ref.watch(playerProvider.select((s) => s.currentSong));
    final currentTabIndex = ref.watch(currentTabProvider);
    final updateState = ref.watch(updateProvider);
    final topPadding = MediaQuery.of(context).padding.top;

    // Open sheet when a manual check finds a new release
    ref.listen<AppUpdateState>(updateProvider, (previous, next) {
      if (next.userInitiated &&
          next.hasUpdate &&
          previous?.status != UpdateStatus.updateAvailable) {
        showAppUpdateSheet(context);
      }
    });

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              // Top padding clearing the floating back button
              SliverToBoxAdapter(
                child: SizedBox(height: topPadding + 62),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(left: 2),
                        child: Text('Settings', style: AppleTypography.largeTitle),
                      ),
                      const SizedBox(height: 22),

                      // Account Section
                      _buildSectionHeader('ACCOUNT'),
                      _buildSettingsGroup(
                        children: [
                          if (account != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.22),
                                        width: 1,
                                      ),
                                    ),
                                    child: CircleAvatar(
                                      radius: 26,
                                      backgroundColor: Colors.white.withValues(alpha: 0.12),
                                      child: ClipOval(
                                        child: (account.avatarUrl != null &&
                                                account.avatarUrl!.isNotEmpty)
                                            ? WavifyCachedImage(
                                                imageUrl: account.avatarUrl!,
                                                width: 52,
                                                height: 52,
                                                fit: BoxFit.cover,
                                                errorWidget: Center(
                                                  child: Text(
                                                    account.initials,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 18,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              )
                                            : Center(
                                                child: Text(
                                                  account.initials,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          account.displayName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 17,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: -0.3,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          account.email.isNotEmpty
                                              ? account.email
                                              : 'YouTube Music Connected',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: Colors.white.withValues(alpha: 0.55),
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            _buildSettingsTile(
                              icon: CupertinoIcons.person_crop_circle,
                              title: 'Sign In to Cadmium',
                              subtitle: 'Sync YouTube Music library & likes',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const GoogleSignInScreen(),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 26),

                      // Software Update Section
                      _buildSectionHeader('SOFTWARE UPDATE'),
                      _buildSettingsGroup(
                        children: [
                          _buildUpdateTile(updateState),
                        ],
                      ),
                      const SizedBox(height: 26),

                      // Playback & Audio
                      _buildSectionHeader('PLAYBACK & AUDIO'),
                      _buildSettingsGroup(
                        children: [
                          _buildSwitchTile(
                            icon: CupertinoIcons.hifispeaker,
                            title: 'High Quality Audio',
                            subtitle: '256 kbps AAC / Opus streaming',
                            value: _highQualityAudio,
                            onChanged: (val) => setState(() => _highQualityAudio = val),
                          ),
                          _buildDivider(),
                          _buildSwitchTile(
                            icon: CupertinoIcons.wifi,
                            title: 'Stream over Wi-Fi Only',
                            value: _wifiOnly,
                            onChanged: (val) => setState(() => _wifiOnly = val),
                          ),
                          _buildDivider(),
                          _buildSwitchTile(
                            icon: CupertinoIcons.infinite,
                            title: 'Gapless Playback',
                            value: _gaplessPlayback,
                            onChanged: (val) => setState(() => _gaplessPlayback = val),
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),

                      // Support the Project
                      _buildSectionHeader('SUPPORT'),
                      _buildSettingsGroup(
                        children: [
                          _buildSettingsTile(
                            icon: CupertinoIcons.heart,
                            iconWidget: FaIcon(
                              FontAwesomeIcons.mugHot,
                              color: Colors.white.withValues(alpha: 0.88),
                              size: 17,
                            ),
                            title: 'Support via Kulhad',
                            subtitle: 'UPI, Google Pay, PhonePe & Cards',
                            trailing: Icon(
                              CupertinoIcons.arrow_up_right,
                              color: Colors.white.withValues(alpha: 0.35),
                              size: 16,
                            ),
                            onTap: () => _openExternalUrl(
                              'https://kulhad.co/dev-o-los',
                            ),
                          ),
                          _buildDivider(),
                          _buildSettingsTile(
                            icon: CupertinoIcons.creditcard,
                            title: 'Donate via Dodo Payments',
                            subtitle: 'International Cards, Apple Pay & Google Pay',
                            trailing: Icon(
                              CupertinoIcons.arrow_up_right,
                              color: Colors.white.withValues(alpha: 0.35),
                              size: 16,
                            ),
                            onTap: () => _openExternalUrl(
                              'https://checkout.dodopayments.com/buy/pdt_0NrTW9aQdCEh8sKInIuN5?quantity=1',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),

                      // About & Build
                      _buildSectionHeader('ABOUT'),
                      _buildSettingsGroup(
                        children: [
                          _buildSettingsTile(
                            icon: CupertinoIcons.info_circle,
                            title: 'Version',
                            trailing: Text(
                              _appVersion,
                              style: AppleTypography.cardSubtitle.copyWith(
                                fontSize: 15,
                              ),
                            ),
                          ),
                          _buildDivider(),
                          _buildSettingsTile(
                            icon: CupertinoIcons.chevron_left_slash_chevron_right,
                            iconWidget: FaIcon(
                              FontAwesomeIcons.github,
                              color: Colors.white.withValues(alpha: 0.88),
                              size: 18,
                            ),
                            title: 'GitHub',
                            subtitle: 'github.com/dev-o-los/cadmium',
                            trailing: Icon(
                              CupertinoIcons.arrow_up_right,
                              color: Colors.white.withValues(alpha: 0.35),
                              size: 16,
                            ),
                            onTap: () => _openExternalUrl(
                              'https://github.com/dev-o-los/cadmium',
                            ),
                          ),
                        ],
                      ),

                      if (account != null) ...[
                        const SizedBox(height: 22),
                        _buildSettingsGroup(
                          children: [
                            ApplePressable(
                              onTap: () {
                                ref.read(authProvider.notifier).signOut();
                                Navigator.pop(context);
                              },
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      CupertinoIcons.square_arrow_right,
                                      color: CupertinoColors.destructiveRed,
                                      size: 18,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Sign Out',
                                      style: TextStyle(
                                        color: CupertinoColors.destructiveRed,
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w500,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 150),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Top Status Bar Blur
          const TopStatusBarBlur(),

          // Floating Top Bar with Liquid Glass Circular Back Button (Matches AlbumScreen)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: GlassIconButton(
                    icon: const Icon(
                      CupertinoIcons.chevron_back,
                      color: Colors.white,
                      size: 22,
                    ),
                    onPressed: () => Navigator.maybePop(context),
                    size: 44,
                    iconSize: 22,
                    shape: GlassIconButtonShape.circle,
                    useOwnLayer: true,
                    settings: _kSettingsGlassSettings,
                  ),
                ),
              ),
            ),
          ),

          // Floating Liquid Glass Bottom Navigation Dock / Mini Player
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: LiquidGlassBottomBar(
                currentIndex: currentTabIndex,
                isCrawled: false,
                onTabSelected: (index) {
                  ref.read(currentTabProvider.notifier).state = index;
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                onExpand: () {},
                bottomAccessory: currentSong != null
                    ? PlayerControls(
                        onTap: () => openPlayerScreen(context),
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpdateTile(AppUpdateState updateState) {
    IconData icon;
    String subtitle;
    Widget? trailing;

    if (updateState.isChecking) {
      icon = CupertinoIcons.arrow_2_circlepath;
      subtitle = 'Checking for updates…';
      trailing = const CupertinoActivityIndicator(radius: 8);
    } else if (updateState.isDownloading) {
      icon = CupertinoIcons.arrow_down_to_line;
      subtitle = 'Downloading… ${(updateState.progress * 100).toInt()}%';
      trailing = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              value: updateState.progress > 0 ? updateState.progress : null,
              strokeWidth: 2,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              backgroundColor: Colors.white24,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${(updateState.progress * 100).toInt()}%',
            style: const TextStyle(
              color: AppColors.appleSecondaryText,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    } else if (updateState.isReadyToInstall) {
      icon = CupertinoIcons.arrow_down_doc_fill;
      subtitle = 'Ready to install';
      trailing = _buildActionPill('INSTALL');
    } else if (updateState.hasUpdate) {
      icon = CupertinoIcons.arrow_down_circle_fill;
      final tag = updateState.updateInfo?.tagName ?? 'New';
      subtitle = '$tag available';
      trailing = _buildActionPill('UPDATE');
    } else if (updateState.isUpToDate) {
      icon = CupertinoIcons.checkmark_seal_fill;
      subtitle = 'Up to date';
      trailing = const Icon(
        CupertinoIcons.checkmark_alt,
        color: AppColors.appleSecondaryText,
        size: 18,
      );
    } else if (updateState.hasError) {
      icon = CupertinoIcons.exclamationmark_triangle_fill;
      subtitle = 'Unable to check for updates';
      trailing = const Icon(
        CupertinoIcons.chevron_forward,
        color: Colors.white38,
        size: 16,
      );
    } else {
      icon = CupertinoIcons.arrow_2_circlepath;
      subtitle = 'Check for updates';
      trailing = const Icon(
        CupertinoIcons.chevron_forward,
        color: Colors.white38,
        size: 16,
      );
    }

    return ApplePressable(
      onTap: () {
        if (updateState.hasUpdate ||
            updateState.isDownloading ||
            updateState.isReadyToInstall ||
            (updateState.updateInfo != null && updateState.isUpToDate)) {
          showAppUpdateSheet(context);
        } else {
          ref.read(updateProvider.notifier).checkForUpdate(userInitiated: true);
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            _buildIconSlot(icon),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Software Update',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w400,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppleTypography.cardSubtitle.copyWith(fontSize: 12.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildActionPill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _buildIconSlot(
    IconData icon, {
    double iconSize = 20,
    Widget? iconWidget,
  }) {
    return SizedBox(
      width: 28,
      height: 28,
      child: Center(
        child: iconWidget ??
            Icon(
              icon,
              color: Colors.white.withValues(alpha: 0.88),
              size: iconSize,
            ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 8),
      child: Text(title, style: AppleTypography.eyebrow),
    );
  }

  Widget _buildSettingsGroup({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.appleDarkSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 0.5,
      thickness: 0.5,
      color: Colors.white.withValues(alpha: 0.10),
      indent: 58,
      endIndent: 0,
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    double iconSize = 20,
    Widget? iconWidget,
    required String title,
    Color titleColor = Colors.white,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ApplePressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            _buildIconSlot(
              icon,
              iconSize: iconSize,
              iconWidget: iconWidget,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w400,
                      letterSpacing: -0.2,
                    ),
                  ),
                  if (subtitle != null && subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppleTypography.cardSubtitle.copyWith(fontSize: 12.5),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null)
              trailing
            else if (onTap != null)
              Icon(
                CupertinoIcons.chevron_forward,
                color: Colors.white.withValues(alpha: 0.30),
                size: 15,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          _buildIconSlot(icon),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.2,
                  ),
                ),
                if (subtitle != null && subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppleTypography.cardSubtitle.copyWith(fontSize: 12.5),
                  ),
                ],
              ],
            ),
          ),
          Transform.scale(
            scale: 0.88,
            alignment: Alignment.centerRight,
            child: CupertinoSwitch(
              value: value,
              activeTrackColor: Colors.white,
              inactiveTrackColor: Colors.white.withValues(alpha: 0.16),
              thumbColor: value ? Colors.black : Colors.white,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
