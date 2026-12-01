import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import 'animated_cupertino_icon.dart';

/// BitChord-matched Apple iOS 26 Liquid Glass preset for the bottom navigation dock:
/// Deep dark-tinted glass (`#121212` at 40% alpha), vivid backdrop vibrancy (`saturation: 1.5`),
/// crisp lens refraction (`blur: 8.0`, `frost: 0.0`), and a delicate 0.5dp-style rim highlight
/// matching BitChord's `Highlight(width = 0.5.dp, alpha = 0.5f)`.
const kLiquidBottomDockGlassSettings = LiquidGlassSettings(
  thickness: 24,
  blur: 8.0,
  frost: 0.0,
  chromaticAberration: 0.35,
  lightIntensity: 0.55,
  refractiveIndex: 1.24,
  lensModel: GlassLensModel.paraxial,
  fresnelStrength: 0.35,
  rimLight: 0.18,
  ambientStrength: 0.40,
  ambientRim: 0.10,
  saturation: 1.5,
  lightAngle: 0.75 * math.pi,
  glassColor: Color(0x66121212),
  specularSharpness: GlassSpecularSharpness.medium,
);

/// Floating Liquid Glass Bottom Navigation Dock using official [GlassTabBar.minimizable]
/// matching the exact Apple layout from the liquid_glass_widgets package:
/// - Expanded state: Full 3 tabs (Home, Explore, Library) + circular Search button
///   with floating mini-player accessory resting above.
/// - Minimized state (when scrolling): 3-part inline dock:
///   1. Left: Collapsed glass circular button representing active tab
///   2. Center: Compact inline music player capsule
///   3. Right: Circular glass search button
class LiquidGlassBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final bool isCrawled;
  final VoidCallback? onExpand;
  final Widget? bottomAccessory;

  const LiquidGlassBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    this.isCrawled = false,
    this.onExpand,
    this.bottomAccessory,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveIndex = currentIndex > 2 ? 0 : currentIndex;

    return GlassTabBar.minimizable(
      settings: kLiquidBottomDockGlassSettings,
      tabs: const [
        GlassTab(
          icon: Icon(CupertinoIcons.house_fill),
          activeIcon: Icon(CupertinoIcons.house_fill),
          label: 'Home',
        ),
        GlassTab(
          icon: Icon(CupertinoIcons.square_grid_2x2_fill),
          activeIcon: Icon(CupertinoIcons.square_grid_2x2_fill),
          label: 'Explore',
        ),
        GlassTab(
          icon: Icon(CupertinoIcons.rectangle_stack_fill),
          activeIcon: Icon(CupertinoIcons.rectangle_stack_fill),
          label: 'Library',
        ),
      ],
      selectedIndex: effectiveIndex,
      onTabSelected: onTabSelected,
      minimized: isCrawled,
      onMinimizedTabTap: onExpand,
      showIndicator: currentIndex < 3,
      whitenAtBottom: false,
      trailingButton: GlassTabBarTrailingButton(
        icon: AnimatedCupertinoIcon(
          icon: CupertinoIcons.search,
          color: currentIndex == 3 ? Colors.white : const Color(0xB3FFFFFF),
          size: 24,
        ),
        onTap: () => onTabSelected(3),
      ),
      bottomAccessory: bottomAccessory,
      bottomAccessoryEnabled: bottomAccessory != null,
      bottomAccessoryHeight: 52.0,
      bottomAccessorySpacing: 5.0,
      barHeight: 62.0,
      minimizedBarHeight: 52.0,
      horizontalPadding: 19.0,
      verticalPadding: 8.0,
      spacing: 8.0,
      barBorderRadius: 31.0,
      selectedIconColor: Colors.white,
      unselectedIconColor: const Color(0xA6FFFFFF),
      selectedLabelColor: Colors.white,
      unselectedLabelColor: const Color(0xA6FFFFFF),
      selectedLabelStyle: const TextStyle(
        color: Colors.white,
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
      unselectedLabelStyle: const TextStyle(
        color: Color(0xA6FFFFFF),
        fontSize: 10,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
      ),
      indicatorColor: Colors.white.withValues(alpha: 0.14),
    );
  }
}
