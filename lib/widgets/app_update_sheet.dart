import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_colors.dart';
import '../constants/apple_typography.dart';
import '../providers/update_provider.dart';
import 'apple_glass_bottom_sheet.dart';
import 'apple_pressable.dart';

/// Displays the Apple Music-styled Software Update modal sheet.
void showAppUpdateSheet(BuildContext context) {
  showAppleGlassBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (modalContext) => const AppUpdateSheetContent(),
  );
}

class AppUpdateSheetContent extends ConsumerWidget {
  const AppUpdateSheetContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final updateState = ref.watch(updateProvider);
    final updateInfo = updateState.updateInfo;
    final isDownloading = updateState.isDownloading;
    final isReadyToInstall = updateState.isReadyToInstall;

    final versionTag = updateInfo?.tagName ?? 'New Version';
    final releaseDate = updateInfo?.formattedDate ?? '';
    final releaseSize = updateInfo?.formattedSize ?? '';
    final notes = updateInfo?.releaseNotes ?? 'Improvements and bug fixes.';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),

          // Header Row with Monochrome Icon and Title
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    CupertinoIcons.arrow_down_circle,
                    color: Colors.white,
                    size: 24,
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
                        Text(
                          'Update Available',
                          style: AppleTypography.cardTitle.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            versionTag,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.1,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        if (releaseSize.isNotEmpty) releaseSize,
                        if (releaseDate.isNotEmpty) releaseDate,
                      ].join(' • '),
                      style: AppleTypography.cardSubtitle,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // "WHAT'S NEW" Section Header
          const Text(
            "WHAT'S NEW",
            style: AppleTypography.eyebrow,
          ),
          const SizedBox(height: 8),

          // Release Notes Container
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxHeight: 165),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(14),
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Text(
                notes.isNotEmpty
                    ? notes
                    : 'General bug fixes, performance improvements, and UI refinements.',
                style: AppleTypography.sectionSubtitle.copyWith(
                  color: Colors.white.withValues(alpha: 0.88),
                  height: 1.45,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Downloading Progress Bar & Details
          if (isDownloading) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: updateState.progress > 0 ? updateState.progress : null,
                minHeight: 6,
                backgroundColor: Colors.white.withValues(alpha: 0.12),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${(updateState.progress * 100).toStringAsFixed(0)}% • ${_formatBytes(updateState.receivedBytes)} of ${_formatBytes(updateState.totalBytes)}',
                  style: const TextStyle(
                    color: AppColors.appleSecondaryText,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                ApplePressable(
                  onTap: () => ref.read(updateProvider.notifier).cancelDownload(),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],

          // Error banner if any
          if (updateState.hasError && updateState.errorMessage != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.red.withValues(alpha: 0.3),
                  width: 0.8,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    CupertinoIcons.exclamationmark_triangle_fill,
                    color: Colors.redAccent,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      updateState.errorMessage!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Action Buttons (Circular Cylinder Pills, No Shadow, Monochrome)
          if (isReadyToInstall) ...[
            _buildPrimaryButton(
              title: 'Install Update Now',
              icon: CupertinoIcons.arrow_down_doc,
              onTap: () {
                ref.read(updateProvider.notifier).installDownloadedApk();
              },
            ),
          ] else if (isDownloading) ...[
            Container(
              width: double.infinity,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(100),
              ),
              child: const Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CupertinoActivityIndicator(color: Colors.white, radius: 9),
                    SizedBox(width: 10),
                    Text(
                      'Downloading APK...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            _buildPrimaryButton(
              title: 'Download & Install',
              icon: CupertinoIcons.arrow_down_to_line,
              onTap: () {
                ref.read(updateProvider.notifier).startDownloadAndInstall();
              },
            ),
          ],

          const SizedBox(height: 10),

          // Secondary Row: View on GitHub & Later (Monochrome Cylinder Pills)
          Row(
            children: [
              Expanded(
                child: ApplePressable(
                  onTap: () => ref.read(updateProvider.notifier).openReleasePage(),
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          CupertinoIcons.arrow_up_right,
                          size: 15,
                          color: Colors.white,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'GitHub',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ApplePressable(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: const Center(
                      child: Text(
                        'Later',
                        style: TextStyle(
                          color: AppColors.appleSecondaryText,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildPrimaryButton({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ApplePressable(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.black, size: 19),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 15.5,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 MB';
    if (bytes >= 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    if (bytes >= 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '$bytes B';
  }
}
