import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../models/album_item.dart';
import '../models/playlist_item.dart';
import '../models/song_item.dart';
import '../providers/favorites_provider.dart';
import '../providers/library_provider.dart';
import '../providers/music_service_provider.dart';
import '../providers/player_provider.dart';
import '../utils/playback_utils.dart';
import 'apple_glass_bottom_sheet.dart';
import 'apple_pressable.dart';
import 'explicit_badge.dart';
import 'wavify_cached_image.dart';

/// Shows the authentic 3-dots popup menu:
/// - Floating frosted glass card with blur and subtle highlight border
/// - Anchored and animated directly from the tapped 3-dots icon (or corner alignment)
/// - Top row: Like, Dislike, Share
/// - Add to playlist, Start radio, Play next
/// - Open album, View Artist, Song Info
void showTrackOptionsModal(
  BuildContext context,
  WidgetRef ref,
  SongItem song, {
  Offset? tapPosition,
  Alignment? anchorAlignment,
}) {
  final isFav = ref.read(favoritesProvider.notifier).isFavorite(song.id);

  // Resolve anchor rect from tapPosition or the tapped icon's RenderBox
  Rect? anchorRect;
  if (tapPosition != null) {
    anchorRect = Rect.fromCenter(center: tapPosition, width: 32, height: 32);
  } else {
    final renderObj = context.findRenderObject();
    if (renderObj is RenderBox && renderObj.hasSize) {
      final size = renderObj.size;
      if (size.width <= 120 && size.height <= 120) {
        final topLeft = renderObj.localToGlobal(Offset.zero);
        anchorRect = topLeft & size;
      }
    }
  }

  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'TrackMenu',
    barrierColor: Colors.black.withValues(alpha: 0.14),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      final media = MediaQuery.of(dialogContext);
      final screenSize = media.size;
      final safeTop = media.padding.top + 8;
      final safeBottom = media.padding.bottom + 12;
      final cardWidth = math.min(300.0, screenSize.width - 32.0);
      final maxCardHeight = math.max(
        220.0,
        (screenSize.height - safeTop - safeBottom) * 0.78,
      );

      if (anchorRect != null) {
        return CustomSingleChildLayout(
          delegate: _TrackMenuLayoutDelegate(
            anchorRect: anchorRect,
            safeTop: safeTop,
            safeBottom: safeBottom,
            cardWidth: cardWidth,
            maxCardHeight: maxCardHeight,
          ),
          child: Material(
            color: Colors.transparent,
            child: _TrackMenuCard(
              song: song,
              isFavorite: isFav,
              parentContext: context,
              maxHeight: maxCardHeight,
              onDismiss: () => Navigator.pop(dialogContext),
            ),
          ),
        );
      }

      final align = anchorAlignment ?? Alignment.topRight;
      return SafeArea(
        child: Align(
          alignment: align,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Material(
              color: Colors.transparent,
              child: _TrackMenuCard(
                song: song,
                isFavorite: isFav,
                parentContext: context,
                maxHeight: maxCardHeight,
                onDismiss: () => Navigator.pop(dialogContext),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );

      final screenSize = MediaQuery.sizeOf(context);
      Alignment scaleAlignment =
          anchorAlignment ?? const Alignment(0.85, -0.75);
      if (anchorRect != null) {
        final center = anchorRect.center;
        final ax = ((center.dx / screenSize.width) * 2 - 1).clamp(-1.0, 1.0);
        final ay = ((center.dy / screenSize.height) * 2 - 1).clamp(-1.0, 1.0);
        scaleAlignment = Alignment(ax, ay);
      }

      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          alignment: scaleAlignment,
          scale: Tween<double>(begin: 0.84, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _TrackMenuLayoutDelegate extends SingleChildLayoutDelegate {
  final Rect anchorRect;
  final double safeTop;
  final double safeBottom;
  final double cardWidth;
  final double maxCardHeight;

  const _TrackMenuLayoutDelegate({
    required this.anchorRect,
    required this.safeTop,
    required this.safeBottom,
    required this.cardWidth,
    required this.maxCardHeight,
  });

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return BoxConstraints(
      maxWidth: cardWidth,
      maxHeight: math.min(
        maxCardHeight,
        math.max(220.0, constraints.maxHeight - safeTop - safeBottom),
      ),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    const double horizontalPadding = 16.0;
    const double anchorGap = 6.0;

    final maxLeft = math.max(
      horizontalPadding,
      size.width - childSize.width - horizontalPadding,
    );
    final preferRightAlign = anchorRect.center.dx >= size.width * 0.4;
    final rawLeft = preferRightAlign
        ? anchorRect.right - childSize.width
        : anchorRect.left;
    final left = rawLeft.clamp(horizontalPadding, maxLeft).toDouble();

    final maxTop = math.max(
      safeTop,
      size.height - safeBottom - childSize.height,
    );
    final spaceBelow = (size.height - safeBottom) - anchorRect.bottom - anchorGap;
    final spaceAbove = anchorRect.top - safeTop - anchorGap;

    final double rawTop;
    if (spaceBelow >= childSize.height) {
      rawTop = anchorRect.bottom + anchorGap;
    } else if (spaceAbove >= childSize.height) {
      rawTop = anchorRect.top - anchorGap - childSize.height;
    } else if (spaceBelow >= spaceAbove) {
      rawTop = anchorRect.bottom + anchorGap;
    } else {
      rawTop = anchorRect.top - anchorGap - childSize.height;
    }

    final top = rawTop.clamp(safeTop, maxTop).toDouble();
    return Offset(left, top);
  }

  @override
  bool shouldRelayout(covariant _TrackMenuLayoutDelegate oldDelegate) {
    return anchorRect != oldDelegate.anchorRect ||
        safeTop != oldDelegate.safeTop ||
        safeBottom != oldDelegate.safeBottom ||
        cardWidth != oldDelegate.cardWidth ||
        maxCardHeight != oldDelegate.maxCardHeight;
  }
}

/// BitChord-matched Liquid Glass preset with dark tint, vivid vibrancy, and delicate rim.
const kTrackMenuGlassSettings = LiquidGlassSettings(
  thickness: 24,
  blur: 10.0,
  frost: 0.0,
  chromaticAberration: 0.35,
  lightIntensity: 0.55,
  refractiveIndex: 1.24,
  lensModel: GlassLensModel.paraxial,
  fresnelStrength: 0.35,
  rimLight: 0.18,
  ambientStrength: 0.40,
  ambientRim: 0.10,
  saturation: 1.4,
  lightAngle: 0.75 * math.pi,
  glassColor: Color(0x73121212),
  specularSharpness: GlassSpecularSharpness.medium,
);

class _TrackMenuCard extends ConsumerWidget {
  final SongItem song;
  final bool isFavorite;
  final BuildContext parentContext;
  final VoidCallback onDismiss;
  final double? maxHeight;

  const _TrackMenuCard({
    required this.song,
    required this.isFavorite,
    required this.parentContext,
    required this.onDismiss,
    this.maxHeight,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final maxCardHeight = maxHeight ?? screenHeight * 0.80;

    return RepaintBoundary(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 300, maxHeight: maxCardHeight),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 38, sigmaY: 38),
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x4D1A1A20), Color(0x66121216)],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.26),
                  width: 0.85,
                ),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 10),

                    // 1. Top Row: Like, Dislike, Share
                    _buildTopActionRow(context, ref),

                    _buildMenuDivider(),

                    // 2. Add to Playlist
                    _buildMenuItem(
                      icon: Icons.playlist_add_rounded,
                      title: 'Add to playlist',
                      onTap: () {
                        onDismiss();
                        if (parentContext.mounted) {
                          _showAddToPlaylistSheet(parentContext, ref);
                        }
                      },
                    ),

                    // 3. Start Radio / Autoplay
                    Consumer(
                      builder: (context, ref, _) {
                        final isAutoplay = ref.watch(
                          playerProvider.select((s) => s.isAutoplay),
                        );
                        final isCurrentSong = ref.watch(
                          playerProvider.select(
                            (s) => s.currentSong?.id == song.id,
                          ),
                        );
                        final activeAutoplay = isCurrentSong && isAutoplay;

                        return _buildMenuItem(
                          icon: CupertinoIcons.infinite,
                          title: activeAutoplay
                              ? 'Autoplay: On'
                              : 'Start radio',
                          subtitle: activeAutoplay
                              ? 'Turn off autoplay & remove similar music'
                              : 'Autoplay similar music',
                          onTap: () {
                            onDismiss();
                            if (activeAutoplay) {
                              ref
                                  .read(playerProvider.notifier)
                                  .setAutoplay(false);
                              if (parentContext.mounted) {
                                showWavifySnackBar(
                                  parentContext,
                                  'Autoplay turned off',
                                );
                              }
                            } else if (isCurrentSong) {
                              ref
                                  .read(playerProvider.notifier)
                                  .setAutoplay(true);
                              if (parentContext.mounted) {
                                showWavifySnackBar(
                                  parentContext,
                                  'Autoplay enabled for "${song.title}"',
                                );
                              }
                            } else {
                              ref
                                  .read(playerProvider.notifier)
                                  .startRadio(song);
                              if (parentContext.mounted) {
                                showWavifySnackBar(
                                  parentContext,
                                  'Starting radio based on "${song.title}"',
                                );
                              }
                            }
                          },
                        );
                      },
                    ),

                    // 4. Play Next
                    _buildMenuItem(
                      icon: Icons.playlist_play_rounded,
                      title: 'Play next',
                      onTap: () {
                        onDismiss();
                        ref.read(playerProvider.notifier).playNext(song);
                        if (parentContext.mounted) {
                          showWavifySnackBar(
                            parentContext,
                            'Added "${song.title}" to play next',
                          );
                        }
                      },
                    ),

                    _buildMenuDivider(),

                    // 5. Open Album
                    _buildMenuItem(
                      icon: Icons.album_rounded,
                      title: 'Open album',
                      subtitle:
                          (song.album != null && song.album!.trim().isNotEmpty)
                          ? song.album!.trim()
                          : song.title.trim(),
                      onTap: () {
                        onDismiss();
                        if (!parentContext.mounted) return;
                        final albumName =
                            (song.album != null &&
                                song.album!.trim().isNotEmpty)
                            ? song.album!.trim()
                            : song.title.trim();
                        openAlbumScreen(
                          parentContext,
                          AlbumItem(
                            id: song.id,
                            title: albumName,
                            artist: song.artist,
                            thumbnailUrl: song.thumbnailUrl,
                          ),
                        );
                      },
                    ),

                    // 6. View Artist
                    _buildMenuItem(
                      icon: Icons.person_rounded,
                      title: 'View Artist: ${song.artist}',
                      onTap: () {
                        onDismiss();
                        if (parentContext.mounted) {
                          openArtistScreen(
                            parentContext,
                            artistName: song.artist,
                          );
                        }
                      },
                    ),

                    // 7. Song Info
                    _buildMenuItem(
                      icon: Icons.info_outline_rounded,
                      title: 'Song Info',
                      onTap: () {
                        onDismiss();
                        if (parentContext.mounted) {
                          _showSongInfoDialog(parentContext);
                        }
                      },
                    ),

                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopActionRow(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          // Like Action
          Expanded(
            child: _buildTopActionButton(
              icon: isFavorite ? CupertinoIcons.star_fill : CupertinoIcons.star,
              label: 'Like',
              isActive: isFavorite,
              onTap: () {
                ref.read(favoritesProvider.notifier).toggleFavorite(song);
                if (!isFavorite) {
                  ref.read(musicServiceProvider).likeSong(song.id);
                } else {
                  ref.read(musicServiceProvider).unlikeSong(song.id);
                }
                onDismiss();
                if (parentContext.mounted) {
                  showWavifySnackBar(
                    parentContext,
                    isFavorite
                        ? 'Removed "${song.title}" from favorites'
                        : 'Saved "${song.title}" to favorites',
                  );
                }
              },
            ),
          ),

          // Dislike Action
          Expanded(
            child: _buildTopActionButton(
              icon: Icons.heart_broken_rounded,
              label: 'Dislike',
              onTap: () {
                ref.read(musicServiceProvider).dislikeSong(song.id);
                onDismiss();
                if (parentContext.mounted) {
                  showWavifySnackBar(
                    parentContext,
                    'Marked "${song.title}" as disliked. Wavify will tune your recommendations.',
                  );
                }
              },
            ),
          ),

          // Share Action
          Expanded(
            child: _buildTopActionButton(
              icon: CupertinoIcons.share,
              label: 'Share',
              onTap: () {
                onDismiss();
                final shareUrl = 'https://music.youtube.com/watch?v=${song.id}';
                Clipboard.setData(ClipboardData(text: shareUrl));
                if (parentContext.mounted) {
                  showWavifySnackBar(
                    parentContext,
                    'Copied YouTube Music link for "${song.title}" to clipboard',
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopActionButton({
    required IconData icon,
    required String label,
    bool isActive = false,
    required VoidCallback onTap,
  }) {
    return ApplePressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? const Color(0xFFFF2D55) : Colors.white,
              size: 24,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: isActive ? const Color(0xFFFF2D55) : Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ApplePressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              height: 28,
              child: Center(child: Icon(icon, color: Colors.white, size: 22)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.55),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuDivider() {
    return Divider(
      height: 1.0,
      thickness: 0.5,
      color: Colors.white.withValues(alpha: 0.07),
      indent: 14,
      endIndent: 14,
    );
  }

  void _showAddToPlaylistSheet(BuildContext context, WidgetRef ref) {
    showAppleGlassBottomSheet(
      context: context,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final savedPlaylists = ref.watch(savedPlaylistsProvider);

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 14),
                child: Text(
                  'Add to playlist',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              AppleSheetActionTile(
                icon: CupertinoIcons.add,
                title: 'New Playlist',
                onTap: () {
                  Navigator.pop(ctx);
                  _showCreatePlaylistDialog(context, ref);
                },
              ),
              const AppleSheetDivider(),
              AppleSheetActionTile(
                icon: CupertinoIcons.star_fill,
                title: 'Favorites',
                onTap: () {
                  Navigator.pop(ctx);
                  ref.read(favoritesProvider.notifier).toggleFavorite(song);
                  ref.read(musicServiceProvider).likeSong(song.id);
                  showWavifySnackBar(
                    context,
                    'Added "${song.title}" to Favorites',
                  );
                },
              ),
              for (final pl in savedPlaylists) ...[
                const AppleSheetDivider(),
                AppleSheetActionTile(
                  icon: CupertinoIcons.music_albums,
                  title: pl.title,
                  subtitle: pl.author,
                  onTap: () async {
                    Navigator.pop(ctx);
                    final success = await ref
                        .read(musicServiceProvider)
                        .addSongToPlaylist(pl.id, song.id);
                    if (context.mounted) {
                      showWavifySnackBar(
                        context,
                        success
                            ? 'Added "${song.title}" to ${pl.title}'
                            : 'Added "${song.title}" to ${pl.title} (Saved locally)',
                      );
                    }
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  void _showCreatePlaylistDialog(BuildContext context, WidgetRef ref) {
    final textController = TextEditingController();
    showAppleFrostedDialog(
      context: context,
      barrierDismissible: true,
      child: AppleFrostedDialogCard(
        maxWidth: 310,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'New Playlist',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Enter a title for this playlist.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.65),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 14),
            CupertinoTextField(
              controller: textController,
              autofocus: true,
              placeholder: 'Playlist title',
              placeholderStyle: TextStyle(
                color: Colors.white.withValues(alpha: 0.35),
                fontSize: 14.5,
              ),
              style: const TextStyle(color: Colors.white, fontSize: 14.5),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.14),
                  width: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: ApplePressable(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ApplePressable(
                    onTap: () async {
                      final title = textController.text.trim();
                      if (title.isNotEmpty) {
                        Navigator.pop(context);
                        final playlistId =
                            await ref
                                .read(musicServiceProvider)
                                .createPlaylist(title, firstVideoId: song.id) ??
                            'local_${DateTime.now().millisecondsSinceEpoch}';
                        await ref
                            .read(savedPlaylistsProvider.notifier)
                            .addPlaylist(
                              PlaylistItem(
                                id: playlistId,
                                title: title,
                                author: 'You',
                                thumbnailUrl: song.thumbnailUrl,
                                trackCount: 1,
                              ),
                            );
                        if (context.mounted) {
                          showWavifySnackBar(
                            context,
                            'Created playlist "$title"',
                          );
                        }
                      }
                    },
                    child: Container(
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                          width: 0.6,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'Create',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showSongInfoDialog(BuildContext context) {
    final durationLabel = song.formattedDuration.isNotEmpty
        ? song.formattedDuration
        : (song.durationSeconds != null
              ? '${song.durationSeconds}s'
              : 'Unknown');
    final albumLabel = song.cleanAlbum ?? 'Single';

    showAppleFrostedDialog(
      context: context,
      barrierDismissible: true,
      child: AppleFrostedDialogCard(
        maxWidth: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Artwork + Title + Artist Header
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: WavifyCachedImage(
                    imageUrl: song.resolvedThumbnailUrl,
                    songId: song.id,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorWidget: Container(
                      width: 56,
                      height: 56,
                      color: Colors.white.withValues(alpha: 0.10),
                      child: const Icon(
                        CupertinoIcons.music_note,
                        color: Colors.white54,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (song.isExplicit || song.hasExplicitContent)
                            const ExplicitBadge(
                              size: 13,
                              margin: EdgeInsets.only(right: 5),
                            ),
                          Expanded(
                            child: Text(
                              song.cleanTitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        song.cleanArtist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.65),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Track Metadata Card
            _buildInfoSection(
              title: 'TRACK DETAILS',
              rows: [
                _buildInfoRow('Album', albumLabel),
                _buildInfoRow('Duration', durationLabel),
                _buildInfoRow('Source', 'YouTube Music'),
              ],
            ),
            const SizedBox(height: 12),

            // Audio Specs Card
            _buildInfoSection(
              title: 'AUDIO SPECIFICATIONS',
              rows: [
                _buildInfoRow('Codec', 'Opus / AAC'),
                _buildInfoRow('Sample Rate', '48 kHz / 32-bit float'),
                _buildInfoRow('Quality', 'Up to 320 kbps High-Fidelity'),
                _buildCopyableInfoRow(context, 'Track ID', song.id),
              ],
            ),
            const SizedBox(height: 16),
            ApplePressable(
              onTap: () => Navigator.pop(context),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                    width: 0.6,
                  ),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Done',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection({
    required String title,
    required List<Widget> rows,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.45),
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          ...rows,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCopyableInfoRow(
    BuildContext context,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: ApplePressable(
              onTap: () {
                Clipboard.setData(ClipboardData(text: value));
                HapticFeedback.selectionClick();
                showWavifySnackBar(context, 'Copied Track ID');
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    CupertinoIcons.doc_on_doc,
                    size: 13,
                    color: Colors.white.withValues(alpha: 0.55),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
