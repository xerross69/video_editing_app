import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PositionControlsWidget extends StatelessWidget {
  final double xPosition;
  final double yPosition;
  final Function(double) onXPositionChanged;
  final Function(double) onYPositionChanged;

  const PositionControlsWidget({
    Key? key,
    required this.xPosition,
    required this.yPosition,
    required this.onXPositionChanged,
    required this.onYPositionChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Position Controls',
            style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 2.h),
          _buildPositionSlider(
            label: 'Horizontal Position',
            value: xPosition,
            onChanged: onXPositionChanged,
            icon: 'swap_horiz',
          ),
          SizedBox(height: 2.h),
          _buildPositionSlider(
            label: 'Vertical Position',
            value: yPosition,
            onChanged: onYPositionChanged,
            icon: 'swap_vert',
          ),
          SizedBox(height: 2.h),
          _buildPresetPositions(),
        ],
      ),
    );
  }

  Widget _buildPositionSlider({
    required String label,
    required double value,
    required Function(double) onChanged,
    required String icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CustomIconWidget(
              iconName: icon,
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 20,
            ),
            SizedBox(width: 2.w),
            Text(
              label,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: AppTheme.lightTheme.colorScheme.onSurface,
              ),
            ),
            Spacer(),
            Text(
              '${(value * 100).toInt()}%',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        SizedBox(height: 1.h),
        Slider(
          value: value,
          min: 0.0,
          max: 1.0,
          divisions: 20,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildPresetPositions() {
    final presets = [
      {'label': 'Top Left', 'x': 0.1, 'y': 0.1},
      {'label': 'Top Center', 'x': 0.5, 'y': 0.1},
      {'label': 'Top Right', 'x': 0.9, 'y': 0.1},
      {'label': 'Center Left', 'x': 0.1, 'y': 0.5},
      {'label': 'Center', 'x': 0.5, 'y': 0.5},
      {'label': 'Center Right', 'x': 0.9, 'y': 0.5},
      {'label': 'Bottom Left', 'x': 0.1, 'y': 0.9},
      {'label': 'Bottom Center', 'x': 0.5, 'y': 0.9},
      {'label': 'Bottom Right', 'x': 0.9, 'y': 0.9},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Positions',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ),
        ),
        SizedBox(height: 1.h),
        GridView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 2.5,
            crossAxisSpacing: 2.w,
            mainAxisSpacing: 1.h,
          ),
          itemCount: presets.length,
          itemBuilder: (context, index) {
            final preset = presets[index];
            final isSelected = (xPosition - (preset['x']! as double)).abs() < 0.05 &&
                (yPosition - (preset['y']! as double)).abs() < 0.05;

            return GestureDetector(
              onTap: () {
                onXPositionChanged(preset['x']! as double);
                onYPositionChanged(preset['y']! as double);
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.lightTheme.colorScheme.primary
                      : AppTheme.lightTheme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.lightTheme.colorScheme.primary
                        : Colors.grey.shade300,
                  ),
                ),
                child: Center(
                  child: Text(
                    preset['label'] as String,
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: isSelected
                          ? Colors.white
                          : AppTheme.lightTheme.colorScheme.onSurface,
                      fontWeight: FontWeight.w500,
                      fontSize: 10,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}