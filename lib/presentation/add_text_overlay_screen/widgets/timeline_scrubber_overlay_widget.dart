import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class TimelineScrubberOverlayWidget extends StatelessWidget {
  final double startTime;
  final double endTime;
  final double totalDuration;
  final Function(double) onStartTimeChanged;
  final Function(double) onEndTimeChanged;

  const TimelineScrubberOverlayWidget({
    Key? key,
    required this.startTime,
    required this.endTime,
    required this.totalDuration,
    required this.onStartTimeChanged,
    required this.onEndTimeChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Timeline Controls',
            style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 2.h),
          _buildTimeDisplay(),
          SizedBox(height: 2.h),
          _buildTimelineSlider(),
          SizedBox(height: 2.h),
          _buildTimeInputFields(),
        ],
      ),
    );
  }

  Widget _buildTimeDisplay() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildTimeCard(
          label: 'Start Time',
          time: startTime,
          color: Colors.green,
        ),
        CustomIconWidget(
          iconName: 'arrow_forward',
          color: AppTheme.lightTheme.colorScheme.outline,
          size: 20,
        ),
        _buildTimeCard(
          label: 'End Time',
          time: endTime,
          color: Colors.red,
        ),
        CustomIconWidget(
          iconName: 'schedule',
          color: AppTheme.lightTheme.colorScheme.outline,
          size: 20,
        ),
        _buildTimeCard(
          label: 'Duration',
          time: endTime - startTime,
          color: AppTheme.lightTheme.colorScheme.primary,
        ),
      ],
    );
  }

  Widget _buildTimeCard({
    required String label,
    required double time,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
              fontSize: 10,
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            _formatTime(time),
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineSlider() {
    return Container(
      height: 6.h,
      child: Stack(
        children: [
          // Timeline background
          Container(
            height: 2.h,
            margin: EdgeInsets.only(top: 2.h),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          // Active range
          Positioned(
            left: (startTime / totalDuration) * 100.w - 8.w,
            top: 2.h,
            child: Container(
              width: ((endTime - startTime) / totalDuration) * (100.w - 16.w),
              height: 2.h,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.primary,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          // Start marker
          Positioned(
            left: (startTime / totalDuration) * (100.w - 16.w),
            child: GestureDetector(
              onPanUpdate: (details) {
                final newStartTime = ((details.localPosition.dx +
                            (startTime / totalDuration) * (100.w - 16.w)) /
                        (100.w - 16.w)) *
                    totalDuration;
                if (newStartTime >= 0 && newStartTime < endTime) {
                  onStartTimeChanged(newStartTime);
                }
              },
              child: Container(
                width: 6.w,
                height: 6.h,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Center(
                  child: CustomIconWidget(
                    iconName: 'drag_indicator',
                    color: Colors.white,
                    size: 14,
                  ),
                ),
              ),
            ),
          ),
          // End marker
          Positioned(
            left: (endTime / totalDuration) * (100.w - 16.w),
            child: GestureDetector(
              onPanUpdate: (details) {
                final newEndTime = ((details.localPosition.dx +
                            (endTime / totalDuration) * (100.w - 16.w)) /
                        (100.w - 16.w)) *
                    totalDuration;
                if (newEndTime <= totalDuration && newEndTime > startTime) {
                  onEndTimeChanged(newEndTime);
                }
              },
              child: Container(
                width: 6.w,
                height: 6.h,
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Center(
                  child: CustomIconWidget(
                    iconName: 'drag_indicator',
                    color: Colors.white,
                    size: 14,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeInputFields() {
    return Row(
      children: [
        Expanded(
          child: _buildTimeInput(
            label: 'Start Time (seconds)',
            value: startTime,
            onChanged: (value) {
              final newValue = double.tryParse(value) ?? startTime;
              if (newValue >= 0 && newValue < endTime) {
                onStartTimeChanged(newValue);
              }
            },
          ),
        ),
        SizedBox(width: 4.w),
        Expanded(
          child: _buildTimeInput(
            label: 'End Time (seconds)',
            value: endTime,
            onChanged: (value) {
              final newValue = double.tryParse(value) ?? endTime;
              if (newValue <= totalDuration && newValue > startTime) {
                onEndTimeChanged(newValue);
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTimeInput({
    required String label,
    required double value,
    required Function(String) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 0.5.h),
        TextFormField(
          initialValue: value.toStringAsFixed(1),
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding:
                EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
            suffix: Text('s'),
          ),
          onChanged: onChanged,
        ),
      ],
    );
  }

  String _formatTime(double seconds) {
    final minutes = (seconds / 60).floor();
    final remainingSeconds = (seconds % 60).floor();
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}
