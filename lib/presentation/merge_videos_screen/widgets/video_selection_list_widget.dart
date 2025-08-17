import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class VideoSelectionListWidget extends StatelessWidget {
  final List<Map<String, dynamic>> selectedVideos;
  final Function() onAddVideos;
  final Function(int) onRemoveVideo;
  final Function(int, int) onReorderVideos;
  final Function(int) onPreviewVideo;

  const VideoSelectionListWidget({
    Key? key,
    required this.selectedVideos,
    required this.onAddVideos,
    required this.onRemoveVideo,
    required this.onReorderVideos,
    required this.onPreviewVideo,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: EdgeInsets.symmetric(horizontal: 4.w),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Select Videos',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.colorScheme.onSurface)),
          SizedBox(height: 2.h),
          _buildAddVideosCard(),
          if (selectedVideos.isNotEmpty) ...[
            SizedBox(height: 2.h),
            _buildSelectedVideosList(),
          ],
        ]));
  }

  Widget _buildAddVideosCard() {
    return Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
            onTap: onAddVideos,
            borderRadius: BorderRadius.circular(12),
            child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(6.w),
                child: Column(children: [
                  Container(
                      width: 16.w,
                      height: 16.w,
                      decoration: BoxDecoration(
                          color:
                              AppTheme.lightTheme.colorScheme.primaryContainer,
                          shape: BoxShape.circle),
                      child: Center(
                          child: CustomIconWidget(
                              iconName: 'add',
                              color: AppTheme.lightTheme.colorScheme.primary,
                              size: 32))),
                  SizedBox(height: 2.h),
                  Text('Add Videos to Merge',
                      style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.lightTheme.colorScheme.onSurface)),
                  SizedBox(height: 1.h),
                  Text('Select multiple videos from your device',
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.onSurface
                              .withValues(alpha: 0.7)),
                      textAlign: TextAlign.center),
                ]))));
  }

  Widget _buildSelectedVideosList() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Selected Videos (${selectedVideos.length})',
            style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.lightTheme.colorScheme.onSurface)),
        Text('Total: ${_calculateTotalDuration()}',
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.primary,
                fontWeight: FontWeight.w500)),
      ]),
      SizedBox(height: 1.h),
      Container(
          height: 30.h,
          child: ReorderableListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: selectedVideos.length,
              onReorder: onReorderVideos,
              itemBuilder: (context, index) {
                final video = selectedVideos[index];
                return _buildVideoCard(video, index);
              })),
    ]);
  }

  Widget _buildVideoCard(Map<String, dynamic> video, int index) {
    return Container(
        key: ValueKey(video['id']),
        width: 45.w,
        margin: EdgeInsets.only(right: 3.w),
        child: Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(children: [
              // Video thumbnail
              Stack(children: [
                ClipRRect(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(12)),
                    child: CustomImageWidget(
                        imageUrl: video['thumbnail'] ?? '',
                        height: 15.h,
                        width: double.infinity,
                        fit: BoxFit.cover)),
                // Sequence number
                Positioned(
                    top: 1.h,
                    left: 2.w,
                    child: Container(
                        width: 6.w,
                        height: 6.w,
                        decoration: BoxDecoration(
                            color: AppTheme.lightTheme.colorScheme.primary,
                            shape: BoxShape.circle),
                        child: Center(
                            child: Text('${index + 1}',
                                style: AppTheme.lightTheme.textTheme.bodySmall
                                    ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600))))),
                // Remove button
                Positioned(
                    top: 1.h,
                    right: 2.w,
                    child: GestureDetector(
                        onTap: () => onRemoveVideo(index),
                        child: Container(
                            width: 6.w,
                            height: 6.w,
                            decoration: BoxDecoration(
                                color: AppTheme.lightTheme.colorScheme.error,
                                shape: BoxShape.circle),
                            child: Center(
                                child: CustomIconWidget(
                                    iconName: 'close',
                                    color: Colors.white,
                                    size: 16))))),
                // Play button
                Center(
                    child: GestureDetector(
                        onTap: () => onPreviewVideo(index),
                        child: Container(
                            width: 10.w,
                            height: 10.w,
                            decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.7),
                                shape: BoxShape.circle),
                            child: Center(
                                child: CustomIconWidget(
                                    iconName: 'play_arrow',
                                    color: Colors.white,
                                    size: 20))))),
                // Drag handle
                Positioned(
                    bottom: 1.h,
                    right: 2.w,
                    child: Container(
                        padding: EdgeInsets.all(1.w),
                        decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(4)),
                        child: CustomIconWidget(
                            iconName: 'drag_handle',
                            color: Colors.white,
                            size: 16))),
              ]),
              // Video info
              Expanded(
                  child: Container(
                      padding: EdgeInsets.all(3.w),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(video['filename'] ?? 'Unknown',
                                style: AppTheme.lightTheme.textTheme.bodyMedium
                                    ?.copyWith(
                                        fontWeight: FontWeight.w500,
                                        color: AppTheme
                                            .lightTheme.colorScheme.onSurface),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                            SizedBox(height: 0.5.h),
                            Row(children: [
                              CustomIconWidget(
                                  iconName: 'schedule',
                                  color:
                                      AppTheme.lightTheme.colorScheme.outline,
                                  size: 14),
                              SizedBox(width: 1.w),
                              Text(video['duration'] ?? '00:00',
                                  style: AppTheme.lightTheme.textTheme.bodySmall
                                      ?.copyWith(
                                          color: AppTheme
                                              .lightTheme.colorScheme.outline)),
                            ]),
                            SizedBox(height: 0.5.h),
                            Row(children: [
                              CustomIconWidget(
                                  iconName: 'high_quality',
                                  color:
                                      AppTheme.lightTheme.colorScheme.outline,
                                  size: 14),
                              SizedBox(width: 1.w),
                              Text(video['resolution'] ?? 'Unknown',
                                  style: AppTheme.lightTheme.textTheme.bodySmall
                                      ?.copyWith(
                                          color: AppTheme
                                              .lightTheme.colorScheme.outline)),
                            ]),
                          ]))),
            ])));
  }

  String _calculateTotalDuration() {
    int totalSeconds = 0;
    for (var video in selectedVideos) {
      final duration = video['duration'] as String? ?? '00:00';
      final parts = duration.split(':');
      if (parts.length >= 2) {
        totalSeconds +=
            int.tryParse(parts[0]) != null ? int.parse(parts[0]) * 60 : 0;
        totalSeconds += int.tryParse(parts[1]) ?? 0;
      }
    }

    final minutes = (totalSeconds / 60).floor();
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}