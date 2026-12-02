import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Central Apple-style Shimmer wrapper for Aurum.
/// Defaults to Apple Dark surface colors with smooth metallic shimmer sweeping.
class AppShimmer extends StatelessWidget {
  final Widget child;
  final Color? baseColor;
  final Color? highlightColor;
  final Duration period;
  final ShimmerDirection direction;
  final bool? enabled;

  const AppShimmer({
    super.key,
    required this.child,
    this.baseColor,
    this.highlightColor,
    this.period = const Duration(milliseconds: 1500),
    this.direction = ShimmerDirection.ltr,
    this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    final isTest = Platform.environment.containsKey('FLUTTER_TEST');

    return Shimmer.fromColors(
      baseColor: baseColor ?? Colors.white.withValues(alpha: 0.12),
      highlightColor: highlightColor ?? Colors.white.withValues(alpha: 0.26),
      period: period,
      direction: direction,
      enabled: enabled ?? !isTest,
      child: child,
    );
  }
}

/// A basic atomic placeholder element used inside [AppShimmer].
class ShimmerBox extends StatelessWidget {
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final BoxShape shape;

  const ShimmerBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
  });

  const ShimmerBox.circle({
    super.key,
    required double size,
  })  : width = size,
        height = size,
        borderRadius = null,
        shape = BoxShape.circle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: shape,
        borderRadius: shape == BoxShape.rectangle
            ? (borderRadius ?? BorderRadius.circular(8))
            : null,
      ),
    );
  }
}

/// Proper Skeleton for the Home Feed Screen matching the live UI layout.
class HomeScreenSkeleton extends StatelessWidget {
  const HomeScreenSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final screenWidth = MediaQuery.of(context).size.width;
    final heroCardWidth = (screenWidth * 0.58).clamp(215.0, 240.0);
    const heroCardHeight = 305.0;

    return AppShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(0, topPadding + 6, 0, 160),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Logo placeholder
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 20),
              child: ShimmerBox(
                width: 56,
                height: 56,
                borderRadius: BorderRadius.all(Radius.circular(14)),
              ),
            ),

            // 1. Top Picks for You Section
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: ShimmerBox(width: 155, height: 18),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: heroCardHeight,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 3,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) => Container(
                  width: heroCardWidth,
                  height: heroCardHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: const Color(0xFF18181A),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                      width: 0.8,
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Center(
                          child: index == 0
                              ? ShimmerBox(
                                  width: heroCardWidth * 0.56,
                                  height: heroCardWidth * 0.56,
                                  shape: BoxShape.circle,
                                )
                              : ShimmerBox(
                                  width: heroCardWidth * 0.68,
                                  height: heroCardWidth * 0.68,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const ShimmerBox(width: 74, height: 11),
                      const SizedBox(height: 6),
                      const ShimmerBox(width: 156, height: 16),
                      const SizedBox(height: 5),
                      const ShimmerBox(width: 108, height: 12),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 26),

            // 2. Recents Section (4 vertical items column)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ShimmerBox(width: 96, height: 18),
                  ShimmerBox(width: 54, height: 13),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: List.generate(
                  4,
                  (index) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        const ShimmerBox(
                          width: 48,
                          height: 48,
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ShimmerBox(
                                width: 145.0 + (index * 17) % 45,
                                height: 14,
                              ),
                              const SizedBox(height: 6),
                              ShimmerBox(
                                width: 92.0 + (index * 13) % 30,
                                height: 11,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        const ShimmerBox.circle(size: 18),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 26),

            // 3. Find Your Mood Section
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ShimmerBox(width: 142, height: 18),
                  ShimmerBox(width: 54, height: 13),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 184,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 4,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) => Container(
                  width: 156,
                  height: 184,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: const Color(0xFF18181A),
                  ),
                  padding: const EdgeInsets.all(14),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ShimmerBox(width: 95, height: 15),
                      SizedBox(height: 6),
                      ShimmerBox(width: 68, height: 11),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 26),

            // 4. Albums & Singles Section
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: ShimmerBox(width: 145, height: 18),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 198,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 4,
                separatorBuilder: (context, index) => const SizedBox(width: 14),
                itemBuilder: (context, index) => const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(
                      width: 145,
                      height: 145,
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    SizedBox(height: 8),
                    ShimmerBox(width: 112, height: 13),
                    SizedBox(height: 5),
                    ShimmerBox(width: 72, height: 11),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Proper Skeleton for Search Results matching the active category layout.
class SearchScreenSkeleton extends StatelessWidget {
  final int itemCount;
  final EdgeInsetsGeometry padding;
  final String category;

  const SearchScreenSkeleton({
    super.key,
    this.itemCount = 8,
    this.padding = const EdgeInsets.fromLTRB(7, 10, 7, 160),
    this.category = 'All',
  });

  @override
  Widget build(BuildContext context) {
    if (category == 'All') {
      return AppShimmer(
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: padding,
          children: [
            const ShimmerBox(width: 92, height: 16),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF18181A),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  ShimmerBox(
                    width: 56,
                    height: 56,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShimmerBox(width: 155, height: 15),
                        SizedBox(height: 6),
                        ShimmerBox(width: 105, height: 12),
                      ],
                    ),
                  ),
                  ShimmerBox(
                    width: 48,
                    height: 22,
                    borderRadius: BorderRadius.all(Radius.circular(11)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const ShimmerBox(width: 64, height: 16),
            const SizedBox(height: 12),
            ...List.generate(
              4,
              (index) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildRow(index, isArtist: false, isVideo: false),
              ),
            ),
            const SizedBox(height: 12),
            const ShimmerBox(width: 68, height: 16),
            const SizedBox(height: 12),
            ...List.generate(
              2,
              (index) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildRow(index, isArtist: true, isVideo: false),
              ),
            ),
          ],
        ),
      );
    }

    final isArtist = category == 'Artists';
    final isVideo = category == 'Videos';

    return AppShimmer(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: padding,
        itemCount: itemCount,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) =>
            _buildRow(index, isArtist: isArtist, isVideo: isVideo),
      ),
    );
  }

  Widget _buildRow(
    int index, {
    required bool isArtist,
    required bool isVideo,
  }) {
    return Row(
      children: [
        if (isArtist)
          const ShimmerBox.circle(size: 48)
        else if (isVideo)
          ShimmerBox(
            width: 88,
            height: 50,
            borderRadius: BorderRadius.circular(8),
          )
        else
          ShimmerBox(
            width: 48,
            height: 48,
            borderRadius: BorderRadius.circular(8),
          ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerBox(
                width: index % 2 == 0 ? 165 : 135,
                height: 14,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 6),
              ShimmerBox(
                width: index % 2 == 0 ? 110 : 85,
                height: 12,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ),
        if (!isArtist) ...[
          const SizedBox(width: 12),
          ShimmerBox(
            width: 28,
            height: 11,
            borderRadius: BorderRadius.circular(3),
          ),
          const SizedBox(width: 8),
          const ShimmerBox.circle(size: 18),
        ],
      ],
    );
  }
}

/// Shimmer loader displayed at the bottom of the search results during infinite-scroll loading.
class SearchLoadingMoreShimmer extends StatelessWidget {
  final int itemCount;

  const SearchLoadingMoreShimmer({
    super.key,
    this.itemCount = 2,
  });

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        children: List.generate(
          itemCount,
          (index) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                ShimmerBox(
                  width: 48,
                  height: 48,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(
                        width: index == 0 ? 150 : 175,
                        height: 14,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 6),
                      ShimmerBox(
                        width: index == 0 ? 100 : 80,
                        height: 12,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ShimmerBox(
                  width: 28,
                  height: 11,
                  borderRadius: BorderRadius.circular(3),
                ),
                const SizedBox(width: 8),
                const ShimmerBox(
                  width: 18,
                  height: 18,
                  borderRadius: BorderRadius.all(Radius.circular(9)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Proper Skeleton for Album metadata and description while tracks load.
class AlbumMetadataSkeleton extends StatelessWidget {
  final bool showArtwork;
  final bool isLoadingArtwork;

  const AlbumMetadataSkeleton({
    super.key,
    this.showArtwork = false,
    this.isLoadingArtwork = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        children: [
          if (showArtwork) ...[
            ShimmerBox(
              width: 240,
              height: 240,
              borderRadius: BorderRadius.circular(18),
            ),
            const SizedBox(height: 18),
          ],
          const ShimmerBox(width: 190, height: 13),
          const SizedBox(height: 8),
          const ShimmerBox(width: 145, height: 12),
        ],
      ),
    );
  }
}

/// Proper Skeleton for Tracklists (Album Screen, Playlist, Library).
class TrackListSkeleton extends StatelessWidget {
  final int itemCount;
  final bool showIndex;
  final bool showArtwork;
  final EdgeInsetsGeometry padding;
  final Color? baseColor;
  final Color? highlightColor;

  const TrackListSkeleton({
    super.key,
    this.itemCount = 8,
    this.showIndex = true,
    this.showArtwork = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    this.baseColor,
    this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      baseColor: baseColor ?? Colors.white.withValues(alpha: 0.12),
      highlightColor: highlightColor ?? Colors.white.withValues(alpha: 0.26),
      child: Padding(
        padding: padding,
        child: Column(
          children: List.generate(
            itemCount,
            (index) {
              // Subtle deterministic width variation so skeleton rows feel organic
              final titleWidth = 148.0 + ((index * 23) % 52);
              final subtitleWidth = 88.0 + ((index * 17) % 38);

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        if (showArtwork) ...[
                          const ShimmerBox(
                            width: 46,
                            height: 46,
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                          ),
                          const SizedBox(width: 12),
                        ] else if (showIndex) ...[
                          const SizedBox(
                            width: 28,
                            child: Center(
                              child: ShimmerBox(width: 14, height: 12),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ShimmerBox(width: titleWidth, height: 14),
                              const SizedBox(height: 5),
                              ShimmerBox(width: subtitleWidth, height: 11),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        const ShimmerBox(width: 32, height: 12),
                        const SizedBox(width: 10),
                        const ShimmerBox.circle(size: 18),
                      ],
                    ),
                  ),
                  if (index < itemCount - 1)
                    Divider(
                      height: 1,
                      thickness: 0.5,
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Proper Skeleton for Artist Screen.
class ArtistScreenSkeleton extends StatelessWidget {
  const ArtistScreenSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Spotlight card placeholder
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: ShimmerBox(
              width: double.infinity,
              height: 160,
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
          ),
          const SizedBox(height: 24),

          // Top Songs Title
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: ShimmerBox(width: 110, height: 16),
          ),
          const SizedBox(height: 12),

          // Top Songs Rows
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: List.generate(
                4,
                (index) => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      ShimmerBox(width: 48, height: 48),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ShimmerBox(width: 160, height: 14),
                            SizedBox(height: 6),
                            ShimmerBox(width: 90, height: 12),
                          ],
                        ),
                      ),
                      SizedBox(width: 12),
                      ShimmerBox.circle(size: 32),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Proper Skeleton for the Explore Screen matching the 2/3-column mood & genre grid.
class ExploreScreenSkeleton extends StatelessWidget {
  const ExploreScreenSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final screenWidth = MediaQuery.of(context).size.width - 40;
    final crossAxisCount = screenWidth > 600 ? 3 : 2;

    return AppShimmer(
      child: CustomScrollView(
        physics: const NeverScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20, topPadding + 34, 20, 20),
            sliver: const SliverToBoxAdapter(
              child: Align(
                alignment: Alignment.centerLeft,
                child: ShimmerBox(
                  width: 120,
                  height: 30,
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 160),
            sliver: SliverGrid.builder(
              itemCount: 12,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.85,
              ),
              itemBuilder: (context, index) => Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: const Color(0xFF18181A),
                ),
                padding: const EdgeInsets.all(14),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ShimmerBox(width: 96, height: 15),
                    SizedBox(height: 6),
                    ShimmerBox(width: 64, height: 11),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal card shelf skeleton matching LibraryScreen's Playlists, Albums, and Artists rows.
class LibraryHorizontalShelfSkeleton extends StatelessWidget {
  final double cardWidth;
  final bool isCircle;
  final int itemCount;

  const LibraryHorizontalShelfSkeleton({
    super.key,
    required this.cardWidth,
    this.isCircle = false,
    this.itemCount = 4,
  });

  @override
  Widget build(BuildContext context) {
    final cardHeight = cardWidth + 58.0;
    return AppShimmer(
      child: SizedBox(
        height: cardHeight,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: itemCount,
          separatorBuilder: (context, index) => const SizedBox(width: 14),
          itemBuilder: (context, index) => SizedBox(
            width: cardWidth,
            child: Column(
              crossAxisAlignment:
                  isCircle ? CrossAxisAlignment.center : CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isCircle)
                  ShimmerBox.circle(size: cardWidth)
                else
                  ShimmerBox(
                    width: cardWidth,
                    height: cardWidth,
                    borderRadius: const BorderRadius.all(Radius.circular(14)),
                  ),
                const SizedBox(height: 8),
                ShimmerBox(
                  width: cardWidth * 0.72,
                  height: 13,
                ),
                const SizedBox(height: 5),
                ShimmerBox(
                  width: cardWidth * 0.48,
                  height: 11,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

