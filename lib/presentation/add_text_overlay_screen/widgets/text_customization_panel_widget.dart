import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class TextCustomizationPanelWidget extends StatelessWidget {
  final String selectedFont;
  final double fontSize;
  final Color textColor;
  final String alignment;
  final bool hasBackground;
  final double opacity;
  final Function(String) onFontChanged;
  final Function(double) onFontSizeChanged;
  final Function(Color) onColorChanged;
  final Function(String) onAlignmentChanged;
  final Function(bool) onBackgroundToggled;
  final Function(double) onOpacityChanged;

  const TextCustomizationPanelWidget({
    Key? key,
    required this.selectedFont,
    required this.fontSize,
    required this.textColor,
    required this.alignment,
    required this.hasBackground,
    required this.opacity,
    required this.onFontChanged,
    required this.onFontSizeChanged,
    required this.onColorChanged,
    required this.onAlignmentChanged,
    required this.onBackgroundToggled,
    required this.onOpacityChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Customization',
            style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 2.h),
          _buildFontFamilyDropdown(),
          SizedBox(height: 2.h),
          _buildFontSizeSlider(),
          SizedBox(height: 2.h),
          _buildColorPicker(),
          SizedBox(height: 2.h),
          _buildAlignmentControls(),
          SizedBox(height: 2.h),
          _buildBackgroundToggle(),
          SizedBox(height: 2.h),
          _buildOpacitySlider(),
        ],
      ),
    );
  }

  Widget _buildFontFamilyDropdown() {
    final fonts = ['Inter', 'Roboto', 'Lato', 'Montserrat', 'Open Sans'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Font Family',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ),
        ),
        SizedBox(height: 1.h),
        DropdownButtonFormField<String>(
          value: selectedFont,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding:
                EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
          ),
          items: fonts.map((font) {
            return DropdownMenuItem(
              value: font,
              child: Text(
                font,
                style:
                    GoogleFonts.getFont(font.toLowerCase().replaceAll(' ', '')),
              ),
            );
          }).toList(),
          onChanged: (value) => onFontChanged(value!),
        ),
      ],
    );
  }

  Widget _buildFontSizeSlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Font Size',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: AppTheme.lightTheme.colorScheme.onSurface,
              ),
            ),
            Text(
              '${fontSize.toInt()}px',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        SizedBox(height: 1.h),
        Slider(
          value: fontSize,
          min: 12.0,
          max: 48.0,
          divisions: 36,
          onChanged: onFontSizeChanged,
        ),
      ],
    );
  }

  Widget _buildColorPicker() {
    final presetColors = [
      Colors.white,
      Colors.black,
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.yellow,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Text Color',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ),
        ),
        SizedBox(height: 1.h),
        Wrap(
          spacing: 2.w,
          children: presetColors.map((color) {
            final isSelected = textColor == color;
            return GestureDetector(
              onTap: () => onColorChanged(color),
              child: Container(
                width: 8.w,
                height: 8.w,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.lightTheme.colorScheme.primary
                        : Colors.grey.shade300,
                    width: isSelected ? 3 : 1,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildAlignmentControls() {
    final alignments = [
      {'value': 'left', 'icon': 'format_align_left', 'label': 'Left'},
      {'value': 'center', 'icon': 'format_align_center', 'label': 'Center'},
      {'value': 'right', 'icon': 'format_align_right', 'label': 'Right'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Text Alignment',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ),
        ),
        SizedBox(height: 1.h),
        Row(
          children: alignments.map((align) {
            final isSelected = alignment == align['value'];
            return Expanded(
              child: GestureDetector(
                onTap: () => onAlignmentChanged(align['value'] as String),
                child: Container(
                  margin: EdgeInsets.only(right: 2.w),
                  padding: EdgeInsets.symmetric(vertical: 1.5.h),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.lightTheme.colorScheme.primary
                        : AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.lightTheme.colorScheme.primary
                          : Colors.grey.shade300,
                    ),
                  ),
                  child: Column(
                    children: [
                      CustomIconWidget(
                        iconName: align['icon'] as String,
                        color: isSelected
                            ? Colors.white
                            : AppTheme.lightTheme.colorScheme.onSurface,
                        size: 20,
                      ),
                      SizedBox(height: 0.5.h),
                      Text(
                        align['label'] as String,
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color: isSelected
                              ? Colors.white
                              : AppTheme.lightTheme.colorScheme.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildBackgroundToggle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Background',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ),
        ),
        Switch(
          value: hasBackground,
          onChanged: onBackgroundToggled,
        ),
      ],
    );
  }

  Widget _buildOpacitySlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Opacity',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: AppTheme.lightTheme.colorScheme.onSurface,
              ),
            ),
            Text(
              '${(opacity * 100).toInt()}%',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        SizedBox(height: 1.h),
        Slider(
          value: opacity,
          min: 0.1,
          max: 1.0,
          divisions: 9,
          onChanged: onOpacityChanged,
        ),
      ],
    );
  }
}
