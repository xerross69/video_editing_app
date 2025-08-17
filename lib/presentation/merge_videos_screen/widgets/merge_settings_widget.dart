import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class MergeSettingsWidget extends StatelessWidget {
  final String selectedResolution;
  final String selectedQuality;
  final String selectedTransition;
  final Function(String) onResolutionChanged;
  final Function(String) onQualityChanged;
  final Function(String) onTransitionChanged;
  final VoidCallback onPreviewMerge;

  const MergeSettingsWidget({
    Key? key,
    required this.selectedResolution,
    required this.selectedQuality,
    required this.selectedTransition,
    required this.onResolutionChanged,
    required this.onQualityChanged,
    required this.onTransitionChanged,
    required this.onPreviewMerge,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Merge Settings',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 2.h),
          _buildOutputResolutionSection(),
          SizedBox(height: 2.h),
          _buildQualityPresetsSection(),
          SizedBox(height: 2.h),
          _buildTransitionEffectsSection(),
          SizedBox(height: 3.h),
          _buildPreviewButton(),
        ],
      ),
    );
  }

  Widget _buildOutputResolutionSection() {
    final resolutions = [
      {'label': '1080p HD', 'value': '1080p', 'description': '1920x1080'},
      {'label': '720p HD', 'value': '720p', 'description': '1280x720'},
      {'label': '480p SD', 'value': '480p', 'description': '854x480'},
    ];

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CustomIconWidget(
                  iconName: 'high_quality',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 20,
                ),
                SizedBox(width: 2.w),
                Text(
                  'Output Resolution',
                  style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            ...resolutions.map((resolution) {
              final isSelected = selectedResolution == resolution['value'];
              return Container(
                margin: EdgeInsets.only(bottom: 1.h),
                child: RadioListTile<String>(
                  title: Text(
                    resolution['label'] as String,
                    style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                    ),
                  ),
                  subtitle: Text(
                    resolution['description'] as String,
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurface
                          .withValues(alpha: 0.7),
                    ),
                  ),
                  value: resolution['value'] as String,
                  groupValue: selectedResolution,
                  onChanged: (value) => onResolutionChanged(value!),
                  activeColor: AppTheme.lightTheme.colorScheme.primary,
                  contentPadding: EdgeInsets.zero,
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildQualityPresetsSection() {
    final qualities = [
      {
        'label': 'High Quality',
        'value': 'high',
        'description': 'Best quality, larger file size'
      },
      {
        'label': 'Medium Quality',
        'value': 'medium',
        'description': 'Good quality, moderate file size'
      },
      {
        'label': 'Low Quality',
        'value': 'low',
        'description': 'Smaller file size, lower quality'
      },
    ];

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CustomIconWidget(
                  iconName: 'tune',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 20,
                ),
                SizedBox(width: 2.w),
                Text(
                  'Quality Presets',
                  style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            ...qualities.map((quality) {
              final isSelected = selectedQuality == quality['value'];
              return Container(
                margin: EdgeInsets.only(bottom: 1.h),
                child: RadioListTile<String>(
                  title: Text(
                    quality['label'] as String,
                    style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                    ),
                  ),
                  subtitle: Text(
                    quality['description'] as String,
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurface
                          .withValues(alpha: 0.7),
                    ),
                  ),
                  value: quality['value'] as String,
                  groupValue: selectedQuality,
                  onChanged: (value) => onQualityChanged(value!),
                  activeColor: AppTheme.lightTheme.colorScheme.primary,
                  contentPadding: EdgeInsets.zero,
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildTransitionEffectsSection() {
    final transitions = [
      {
        'label': 'None',
        'value': 'none',
        'description': 'Direct cut between videos'
      },
      {
        'label': 'Fade',
        'value': 'fade',
        'description': 'Smooth fade transition'
      },
      {
        'label': 'Dissolve',
        'value': 'dissolve',
        'description': 'Blend transition effect'
      },
      {
        'label': 'Slide',
        'value': 'slide',
        'description': 'Sliding transition effect'
      },
    ];

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CustomIconWidget(
                  iconName: 'auto_awesome',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 20,
                ),
                SizedBox(width: 2.w),
                Text(
                  'Transition Effects',
                  style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            SizedBox(height: 1.h),
            DropdownButtonFormField<String>(
              value: selectedTransition,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              ),
              items: transitions.map((transition) {
                return DropdownMenuItem(
                  value: transition['value'] as String,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        transition['label'] as String,
                        style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        transition['description'] as String,
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) => onTransitionChanged(value!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPreviewMerge,
        icon: CustomIconWidget(
          iconName: 'preview',
          color: Colors.white,
          size: 20,
        ),
        label: Text(
          'Preview Merge',
          style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: 1.5.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
