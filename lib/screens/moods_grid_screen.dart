import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../providers/auth_provider.dart';
import '../utils/playback_utils.dart';
import '../widgets/apple_pressable.dart';
import '../widgets/liquid_glass_bottom_bar.dart';
import '../widgets/mood_card.dart';
import '../widgets/top_status_bar_blur.dart';
import '../widgets/wavify_cached_image.dart';

/// Full-screen 2-column "Find Your Mood" grid opened from Home's "Show all".
class MoodsGridScreen extends ConsumerStatefulWidget {
  const MoodsGridScreen({super.key});

  @override
  ConsumerState<MoodsGridScreen> createState() => _MoodsGridScreenState();
}

class _MoodsGridScreenState extends ConsumerState<MoodsGridScreen> {
  String? _loadingMoodTitle;

  Future<void> _onTapMood(MoodDefinition mood) async {
    if (_loadingMoodTitle != null) return;
    setState(() => _loadingMoodTitle = mood.title);
    try {
      await startMoodRadioFromDefinition(context, ref, mood);
    } finally {
      if (mounted) {
        setState(() => _loadingMoodTitle = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final account = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  topPadding + 64,
                  16,
                  bottomPadding + 150,
                ),
                sliver: SliverGrid.builder(
                  itemCount: kAllMoodDefinitions.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 18,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.80,
                  ),
                  itemBuilder: (context, index) {
                    final mood = kAllMoodDefinitions[index];
                    return RepaintBoundary(
                      child: MoodCard(
                        mood: mood,
                        isLoading: _loadingMoodTitle == mood.title,
                        onTap: () => _onTapMood(mood),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),

          // Top status bar blur
          const TopStatusBarBlur(),

          // Floating Glass Header: Back button on left, User avatar on right
          Positioned(
            top: topPadding + 8,
            left: 14,
            right: 14,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ApplePressable(
                  onTap: () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(22),
                  child: GlassContainer(
                    width: 40,
                    height: 40,
                    shape: const LiquidOval(),
                    settings: kLiquidBottomDockGlassSettings,
                    child: const Center(
                      child: Icon(
                        CupertinoIcons.back,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                if (account != null)
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                        width: 1.0,
                      ),
                    ),
                    child: ClipOval(
                      child: account.avatarUrl != null &&
                              account.avatarUrl!.isNotEmpty
                          ? WavifyCachedImage(
                              imageUrl: account.avatarUrl!,
                              fit: BoxFit.cover,
                              errorWidget: _buildInitialsAvatar(account.initials),
                            )
                          : _buildInitialsAvatar(account.initials),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInitialsAvatar(String initials) {
    return Container(
      color: Colors.white.withValues(alpha: 0.16),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
