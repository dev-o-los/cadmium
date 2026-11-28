import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../constants/apple_typography.dart';
import '../providers/player_provider.dart';
import '../screens/player_screen.dart' show currentSongBestColorProvider;
import '../services/artwork_color_service.dart';
import '../utils/playback_utils.dart';
import 'animated_cupertino_icon.dart';
import 'apple_pressable.dart';
import 'explicit_badge.dart';
import 'smooth_player_loader.dart';
import 'wavify_cached_image.dart';

/// Authentic Apple iOS 26 Liquid Glass preset for the mini player:
/// Matches the bottom navigation dock with native paraxial rim refraction,
/// subtle glassy frost cloudiness (blur: 10, frost: 0.14), and crisp specular highlights.
const kMiniPlayerGlassSettings = LiquidGlassSettings(
  thickness: 32,
  blur: 10.0,
  frost: 0.14,
  chromaticAberration: 0.35,
  lightIntensity: 1.4,
  refractiveIndex: 1.24,
  lensModel: GlassLensModel.paraxial,
  fresnelStrength: 1.25,
  rimLight: 0.45,
  ambientStrength: 0.8,
  ambientRim: 0.25,
  saturation: 1.15,
  lightAngle: 0.75 * math.pi,
  glassColor: Color(0x28FFFFFF),
  specularSharpness: GlassSpecularSharpness.sharp,
);

/// Floating Liquid Glass Mini Player inspired by Apple Music.
/// Uses Riverpod for reactive playback state management, Cupertino icons, and zero-lag controls.
/// Adapts seamlessly between expanded floating mini-player and inline capsule inside
/// [GlassTabBar.minimizable] dock when scrolling.
class PlayerControls extends ConsumerWidget {
  final VoidCallback? onTap;

  const PlayerControls({super.key, this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSong = ref.watch(playerProvider.select((s) => s.currentSong));
    ref.watch(playerProvider.select((s) => s.currentSong?.thumbnailUrl));

    if (currentSong == null) {
      return const SizedBox.shrink();
    }

    final isPlaying = ref.watch(playerProvider.select((s) => s.isPlaying));
    final isLoading = ref.watch(playerIsLoadingProvider);

    final effectiveArt =
        currentSong.highResThumbnailUrl ?? currentSong.resolvedThumbnailUrl;
    final thumbArt =
        currentSong.resolvedThumbnailUrl ?? currentSong.thumbnailUrl;

    final hasVideo = ref.watch(
      playerProvider.select(
        (s) => s.animatedArtworkUrl != null && s.animatedArtworkUrl!.isNotEmpty,
      ),
    );
    final animatedArtworkUrl = ref.watch(
      playerProvider.select((s) => s.animatedArtworkUrl),
    );

    final colorUrl = ArtworkColorService.extractEffectiveColorUrl(
      highResUrl: effectiveArt,
      resolvedUrl: thumbArt,
      thumbnailUrl: thumbArt,
      animatedArtworkUrl: animatedArtworkUrl,
      songId: currentSong.id,
      preferVideo: hasVideo,
    );

    final bestColorAsync = ref.watch(currentSongBestColorProvider);
    final dynamicColor =
        bestColorAsync.asData?.value ??
        (colorUrl != null
            ? (ArtworkColorService.instance.getCachedBestColor(colorUrl) ??
                  ArtworkColorService.instance.getCachedColor(colorUrl))
            : null);

    // Detect whether we are rendering inline inside minimized GlassTabBar or expanded
    final placement = GlassTabBarAccessoryPlacementScope.of(context);
    final isInline = placement == GlassTabBarAccessoryPlacement.inline;

    if (isInline) {
      return _buildInlinePlayer(
        context: context,
        ref: ref,
        title: currentSong.title,
        artist: currentSong.artist,
        highResArt: effectiveArt,
        thumbArt: thumbArt,
        songId: currentSong.id,
        isPlaying: isPlaying,
        isLoading: isLoading,
        dynamicColor: dynamicColor,
        isExplicit: currentSong.isExplicit || currentSong.hasExplicitContent,
      );
    }

    return _buildExpandedPlayer(
      context: context,
      ref: ref,
      title: currentSong.title,
      artist: currentSong.artist,
      highResArt: effectiveArt,
      thumbArt: thumbArt,
      songId: currentSong.id,
      isPlaying: isPlaying,
      isLoading: isLoading,
      dynamicColor: dynamicColor,
      isExplicit: currentSong.isExplicit || currentSong.hasExplicitContent,
    );
  }

  /// Compact inline music player capsule fitting between collapsed tab circle and search pill
  /// matching the exact reference layout in the liquid_glass_widgets specifications.
  Widget _buildInlinePlayer({
    required BuildContext context,
    required WidgetRef ref,
    required String title,
    required String artist,
    required String? highResArt,
    required String? thumbArt,
    required String? songId,
    required bool isPlaying,
    required bool isLoading,
    Color? dynamicColor,
    bool isExplicit = false,
  }) {
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(
        begin: Colors.white.withValues(alpha: 0.08),
        end: dynamicColor != null
            ? dynamicColor.withValues(alpha: 0.14)
            : Colors.white.withValues(alpha: 0.08),
      ),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      builder: (context, animatedColor, child) {
        return GlassContainer(
          useOwnLayer: true,
          margin: const EdgeInsets.symmetric(horizontal: 6.0),
          height: 52,
          shape: const LiquidRoundedRectangle(borderRadius: 26),
          color: animatedColor,
          settings: kMiniPlayerGlassSettings,
          child: child!,
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(left: 18, right: 12, top: 4, bottom: 4),
        child: Row(
          children: [
            // Album Artwork (Apple Music spec: 31x31 with 6px rounded corners)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: onTap,
                behavior: HitTestBehavior.opaque,
                child: Hero(
                  tag: 'player_album_art_$songId',
                  flightShuttleBuilder: playerHeroFlightShuttleBuilder,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Animate(
                      key: ValueKey('mini_art_inline_$songId'),
                      effects: const [
                        FadeEffect(duration: Duration(milliseconds: 300)),
                        ScaleEffect(
                          begin: Offset(0.9, 0.9),
                          end: Offset(1.0, 1.0),
                          duration: Duration(milliseconds: 350),
                          curve: Curves.easeOutCubic,
                        ),
                      ],
                      child: WavifyCachedImage(
                        imageUrl: highResArt ?? thumbArt,
                        placeholderImageUrl: thumbArt,
                        songId: songId,
                        width: 31,
                        height: 31,
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.medium,
                        errorWidget: _fallbackArtwork(size: 31),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Tappable Title & Artist metadata
            Expanded(
              child: GestureDetector(
                onTap: onTap,
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (isExplicit)
                          const ExplicitBadge(
                            size: 11,
                            margin: EdgeInsets.only(right: 4),
                          ),
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppleTypography.miniPlayerInlineTitle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppleSpacing.titleToSubtitle),
                    Text(
                      artist.isNotEmpty ? artist : 'Unknown Artist',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppleTypography.miniPlayerInlineArtist,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(width: 4),

            // Play / Pause Button with responsive spring physics & smooth loading indicator
            ApplePressable(
              onTap: () {
                HapticFeedback.lightImpact();
                ref.read(playerProvider.notifier).togglePlayPause();
              },
              pressedScale: 0.88,
              child: Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.78, end: 1.0).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutBack,
                          ),
                        ),
                        child: child,
                      ),
                    );
                  },
                  child:
                      (isLoading &&
                          !Platform.environment.containsKey('FLUTTER_TEST'))
                      ? const SmoothPlayerLoader(radius: 9)
                      : AnimatedCupertinoIcon(
                          key: ValueKey('mini_inline_play_pause_$isPlaying'),
                          icon: isPlaying
                              ? CupertinoIcons.pause_fill
                              : CupertinoIcons.play_fill,
                          color: Colors.white,
                          size: 20,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Full-width floating mini player resting above the bottom tab bar (matching bottom nav bar)
  Widget _buildExpandedPlayer({
    required BuildContext context,
    required WidgetRef ref,
    required String title,
    required String artist,
    required String? highResArt,
    required String? thumbArt,
    required String? songId,
    required bool isPlaying,
    required bool isLoading,
    Color? dynamicColor,
    bool isExplicit = false,
  }) {
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(
        begin: Colors.white.withValues(alpha: 0.08),
        end: dynamicColor != null
            ? dynamicColor.withValues(alpha: 0.14)
            : Colors.white.withValues(alpha: 0.08),
      ),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (context, animatedColor, child) {
        return GlassContainer(
          useOwnLayer: true,
          height: 52,
          shape: const LiquidRoundedRectangle(borderRadius: 26),
          color: animatedColor,
          settings: kMiniPlayerGlassSettings,
          child: child!,
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(left: 18, right: 10),
        child: Row(
          children: [
            // Tappable song info (Artwork + Title + Artist) to open full player screen
            Expanded(
              child: GestureDetector(
                onTap: onTap,
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    // Album Artwork (Apple Music spec: 31x31 with 6px rounded corners)
                    Padding(
                      padding: const EdgeInsets.only(right: 9),
                      child: Hero(
                        tag: 'player_album_art_$songId',
                        flightShuttleBuilder: playerHeroFlightShuttleBuilder,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Animate(
                            key: ValueKey('mini_art_expanded_$songId'),
                            effects: const [
                              FadeEffect(duration: Duration(milliseconds: 300)),
                              ScaleEffect(
                                begin: Offset(0.9, 0.9),
                                end: Offset(1.0, 1.0),
                                duration: Duration(milliseconds: 350),
                                curve: Curves.easeOutCubic,
                              ),
                            ],
                            child: WavifyCachedImage(
                              imageUrl: highResArt ?? thumbArt,
                              placeholderImageUrl: thumbArt,
                              songId: songId,
                              width: 31,
                              height: 31,
                              fit: BoxFit.cover,
                              filterQuality: FilterQuality.medium,
                              errorWidget: _fallbackArtwork(size: 31),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Song Title & Artist
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (isExplicit)
                                const ExplicitBadge(
                                  size: 11,
                                  margin: EdgeInsets.only(right: 4),
                                ),
                              Expanded(
                                child: Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppleTypography.miniPlayerTitle,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppleSpacing.titleToSubtitle),
                          Text(
                            artist.isNotEmpty ? artist : 'Unknown Artist',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppleTypography.miniPlayerArtist,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(width: 4),

            // Play / Pause Button with responsive spring physics & smooth loading indicator
            ApplePressable(
              onTap: () {
                HapticFeedback.lightImpact();
                ref.read(playerProvider.notifier).togglePlayPause();
              },
              pressedScale: 0.88,
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.78, end: 1.0).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutBack,
                          ),
                        ),
                        child: child,
                      ),
                    );
                  },
                  child:
                      (isLoading &&
                          !Platform.environment.containsKey('FLUTTER_TEST'))
                      ? const SmoothPlayerLoader(radius: 11)
                      : AnimatedCupertinoIcon(
                          key: ValueKey('mini_expanded_play_pause_$isPlaying'),
                          icon: isPlaying
                              ? CupertinoIcons.pause_fill
                              : CupertinoIcons.play_fill,
                          color: Colors.white,
                          size: 29,
                        ),
                ),
              ),
            ),
            const SizedBox(width: 4),

            // Skip Next Button (Fast Forward - Apple Music spec: 40x40 touch target, 22pt glyph, 70% white)
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                ref.read(playerProvider.notifier).skipNext();
              },
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                child: const AnimatedCupertinoIcon(
                  icon: CupertinoIcons.forward_fill,
                  color: Color(0xB3FFFFFF),
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fallbackArtwork({double size = 31}) {
    return Container(
      width: size,
      height: size,
      color: const Color(0xFF2C2C2E),
      child: Center(
        child: Icon(
          CupertinoIcons.music_note,
          color: Colors.white38,
          size: size * 0.5,
        ),
      ),
    );
  }
}
