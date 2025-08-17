import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ProjectNameInputWidget extends StatelessWidget {
  final TextEditingController controller;
  final String? errorText;
  final VoidCallback? onChanged;

  const ProjectNameInputWidget({
    Key? key,
    required this.controller,
    this.errorText,
    this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Project Name',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 1.h),
        TextFormField(
          controller: controller,
          maxLength: 50,
          onChanged: (value) => onChanged?.call(),
          decoration: InputDecoration(
            hintText: 'Enter project name or leave blank for auto-generated',
            errorText: errorText,
            counterText: '${controller.text.length}/50',
            prefixIcon: Padding(
              padding: EdgeInsets.all(3.w),
              child: CustomIconWidget(
                iconName: 'edit',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 20,
              ),
            ),
          ),
          style: AppTheme.lightTheme.textTheme.bodyLarge,
        ),
        if (controller.text.isEmpty) ...[
          SizedBox(height: 1.h),
          Text(
            'Auto-generated: "Project ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}"',
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.outline,
            ),
          ),
        ],
      ],
    );
  }
}
