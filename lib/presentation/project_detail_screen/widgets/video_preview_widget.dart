import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class VideoPreviewWidget extends StatelessWidget {
  final Map<String, dynamic> project;
  final VoidCallback onPlayVideo;

  const VideoPreviewWidget({
    Key? key,
    required this.project,
    required this.onPlayVideo,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            height: 50.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.black,
            ),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: project['thumbnailUrl'] != null
                      ? CustomImageWidget(
                          imageUrl: project['thumbnailUrl'] as String,
                          width: double.infinity,
                          height: 50.w,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          width: double.infinity,
                          height: 50.w,
                          color: Colors.grey[300],
                          child: Center(
                            child: CustomIconWidget(
                              iconName: 'video_library',
                              color: Colors.grey[600]!,
                              size: 48,
                            ),
                          ),
                        ),
                ),
                Positioned.fill(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onPlayVideo,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.black.withValues(alpha: 0.3),
                        ),
                        child: Center(
                          child: Container(
                            width: 16.w,
                            height: 16.w,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: CustomIconWidget(
                                iconName: 'play_arrow',
                                color: AppTheme.lightTheme.colorScheme.primary,
                                size: 32,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            project['title'] as String? ?? 'Untitled Project',
            style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
