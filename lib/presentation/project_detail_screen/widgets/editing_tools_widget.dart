import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class EditingToolsWidget extends StatelessWidget {
  final VoidCallback onTrimVideo;
  final VoidCallback onAddTextOverlay;
  final VoidCallback onMergeVideos;

  const EditingToolsWidget({
    Key? key,
    required this.onTrimVideo,
    required this.onAddTextOverlay,
    required this.onMergeVideos,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Editing Tools',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 2.h),
          _buildEditingToolCard(
            title: 'Trim Video',
            description: 'Cut and trim your video to the perfect length',
            iconName: 'content_cut',
            onTap: onTrimVideo,
          ),
          SizedBox(height: 2.h),
          _buildEditingToolCard(
            title: 'Add Text Overlay',
            description: 'Add custom text and captions to your video',
            iconName: 'text_fields',
            onTap: onAddTextOverlay,
          ),
          SizedBox(height: 2.h),
          _buildEditingToolCard(
            title: 'Merge Videos',
            description: 'Combine multiple videos into one project',
            iconName: 'merge_type',
            onTap: onMergeVideos,
          ),
        ],
      ),
    );
  }

  Widget _buildEditingToolCard({
    required String title,
    required String description,
    required String iconName,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(4.w),
          child: Row(
            children: [
              Container(
                width: 12.w,
                height: 12.w,
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: CustomIconWidget(
                    iconName: iconName,
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 24,
                  ),
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.lightTheme.colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      description,
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurface
                            .withValues(alpha: 0.7),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              CustomIconWidget(
                iconName: 'chevron_right',
                color: AppTheme.lightTheme.colorScheme.outline,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
