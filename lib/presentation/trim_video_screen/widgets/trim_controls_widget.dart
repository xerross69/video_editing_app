import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';

class TrimControlsWidget extends StatelessWidget {
  final Duration selectedDuration;
  final VoidCallback? onReset;
  final VoidCallback? onSave;
  final bool isProcessing;

  const TrimControlsWidget({
    Key? key,
    required this.selectedDuration,
    this.onReset,
    this.onSave,
    this.isProcessing = false,
  }) : super(key: key);

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Duration display
          Container(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomIconWidget(
                  iconName: 'schedule',
                  color: AppTheme.lightTheme.colorScheme.onPrimaryContainer,
                  size: 20,
                ),
                SizedBox(width: 2.w),
                Text(
                  'Selected Duration: ${_formatDuration(selectedDuration)}',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 3.h),

          // Control buttons
          Row(
            children: [
              // Reset button
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isProcessing ? null : onReset,
                  icon: CustomIconWidget(
                    iconName: 'refresh',
                    color: isProcessing
                        ? AppTheme.lightTheme.colorScheme.outline
                        : AppTheme.lightTheme.colorScheme.primary,
                    size: 20,
                  ),
                  label: Text(
                    'Reset',
                    style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                      color: isProcessing
                          ? AppTheme.lightTheme.colorScheme.outline
                          : AppTheme.lightTheme.colorScheme.primary,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 2.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: BorderSide(
                      color: isProcessing
                          ? AppTheme.lightTheme.colorScheme.outline
                          : AppTheme.lightTheme.colorScheme.primary,
                    ),
                  ),
                ),
              ),

              SizedBox(width: 4.w),

              // Save button
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: isProcessing ? null : onSave,
                  icon: isProcessing
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : CustomIconWidget(
                          iconName: 'save',
                          color: Colors.white,
                          size: 20,
                        ),
                  label: Text(
                    isProcessing ? 'Processing...' : 'Save Trim',
                    style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isProcessing
                        ? AppTheme.lightTheme.colorScheme.outline
                        : AppTheme.lightTheme.colorScheme.primary,
                    padding: EdgeInsets.symmetric(vertical: 2.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: isProcessing ? 0 : 2,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 1.h),

          // Processing info
          if (isProcessing)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomIconWidget(
                    iconName: 'info',
                    color: AppTheme.lightTheme.colorScheme.onSecondaryContainer,
                    size: 16,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Processing video trim, please wait...',
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color:
                          AppTheme.lightTheme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
