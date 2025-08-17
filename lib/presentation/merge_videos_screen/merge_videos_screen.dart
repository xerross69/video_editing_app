import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/merge_settings_widget.dart';
import './widgets/video_selection_list_widget.dart';

class MergeVideosScreen extends StatefulWidget {
  const MergeVideosScreen({Key? key}) : super(key: key);

  @override
  State<MergeVideosScreen> createState() => _MergeVideosScreenState();
}

class _MergeVideosScreenState extends State<MergeVideosScreen> {
  bool _isProcessing = false;
  double _mergeProgress = 0.0;
  String _currentOperation = '';

  // Selected videos list
  List<Map<String, dynamic>> _selectedVideos = [];

  // Merge settings
  String _selectedResolution = '1080p';
  String _selectedQuality = 'high';
  String _selectedTransition = 'fade';

  // Mock available videos for demo
  final List<Map<String, dynamic>> _mockVideos = [
    {
      'id': 1,
      'filename': 'beach_sunset.mp4',
      'duration': '01:32',
      'resolution': '1920x1080',
      'thumbnail':
          'https://images.pexels.com/photos/814499/pexels-photo-814499.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1',
    },
    {
      'id': 2,
      'filename': 'mountain_hike.mp4',
      'duration': '02:15',
      'resolution': '1920x1080',
      'thumbnail':
          'https://images.pexels.com/photos/1578662/pexels-photo-1578662.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1',
    },
    {
      'id': 3,
      'filename': 'city_night.mp4',
      'duration': '00:45',
      'resolution': '1280x720',
      'thumbnail':
          'https://images.pexels.com/photos/2603464/pexels-photo-2603464.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        appBar: _buildAppBar(),
        body: _isProcessing ? _buildProcessingState() : _buildMainContent(),
        floatingActionButton: _isProcessing || _selectedVideos.length < 2
            ? null
            : FloatingActionButton.extended(
                onPressed: _handleMergeVideos,
                icon: CustomIconWidget(
                    iconName: 'merge_type', color: Colors.white, size: 20),
                label: Text('Merge Videos',
                    style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                        color: Colors.white, fontWeight: FontWeight.w600)),
                backgroundColor: AppTheme.lightTheme.colorScheme.primary));
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: CustomIconWidget(
                iconName: 'arrow_back',
                color: AppTheme.lightTheme.colorScheme.onSurface,
                size: 24)),
        title: Text('Merge Videos',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.lightTheme.colorScheme.onSurface)),
        actions: [
          if (_selectedVideos.isNotEmpty)
            PopupMenuButton<String>(
                onSelected: _handleMenuAction,
                icon: CustomIconWidget(
                    iconName: 'more_vert',
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                    size: 24),
                itemBuilder: (context) => [
                      PopupMenuItem(
                          value: 'clear',
                          child: Row(children: [
                            CustomIconWidget(
                                iconName: 'clear_all',
                                color: AppTheme.lightTheme.colorScheme.error,
                                size: 20),
                            SizedBox(width: 3.w),
                            Text('Clear All',
                                style: TextStyle(
                                    color:
                                        AppTheme.lightTheme.colorScheme.error)),
                          ])),
                    ]),
        ]);
  }

  Widget _buildMainContent() {
    return SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(height: 2.h),
      VideoSelectionListWidget(
          selectedVideos: _selectedVideos,
          onAddVideos: _handleAddVideos,
          onRemoveVideo: _handleRemoveVideo,
          onReorderVideos: _handleReorderVideos,
          onPreviewVideo: _handlePreviewVideo),
      if (_selectedVideos.length >= 2) ...[
        SizedBox(height: 3.h),
        MergeSettingsWidget(
            selectedResolution: _selectedResolution,
            selectedQuality: _selectedQuality,
            selectedTransition: _selectedTransition,
            onResolutionChanged: (resolution) =>
                setState(() => _selectedResolution = resolution),
            onQualityChanged: (quality) =>
                setState(() => _selectedQuality = quality),
            onTransitionChanged: (transition) =>
                setState(() => _selectedTransition = transition),
            onPreviewMerge: _handlePreviewMerge),
      ],
      SizedBox(height: 12.h), // Space for FAB
    ]));
  }

  Widget _buildProcessingState() {
    return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
          width: 60.w,
          child: Column(children: [
            CircularProgressIndicator(
                value: _mergeProgress,
                color: AppTheme.lightTheme.colorScheme.primary,
                strokeWidth: 6),
            SizedBox(height: 3.h),
            Text('Merging Videos...',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lightTheme.colorScheme.onSurface)),
            SizedBox(height: 1.h),
            Text(_currentOperation,
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.7)),
                textAlign: TextAlign.center),
            SizedBox(height: 2.h),
            LinearProgressIndicator(
                value: _mergeProgress,
                backgroundColor: Colors.grey.shade300,
                color: AppTheme.lightTheme.colorScheme.primary),
            SizedBox(height: 1.h),
            Text('${(_mergeProgress * 100).toInt()}%',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    fontWeight: FontWeight.w500)),
          ])),
      SizedBox(height: 4.h),
      TextButton(
          onPressed: _handleCancelMerge,
          child: Text('Cancel',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.error,
                  fontWeight: FontWeight.w500))),
    ]));
  }

  void _handleAddVideos() {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
                title: Text('Select Videos'),
                content: Container(
                    width: 80.w,
                    height: 40.h,
                    child: ListView.builder(
                        itemCount: _mockVideos.length,
                        itemBuilder: (context, index) {
                          final video = _mockVideos[index];
                          final isSelected = _selectedVideos
                              .any((selected) => selected['id'] == video['id']);

                          return ListTile(
                              leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: CustomImageWidget(
                                      imageUrl: video['thumbnail'],
                                      width: 15.w,
                                      height: 10.h,
                                      fit: BoxFit.cover)),
                              title: Text(video['filename']),
                              subtitle: Text(
                                  '${video['duration']} • ${video['resolution']}'),
                              trailing: isSelected
                                  ? CustomIconWidget(
                                      iconName: 'check_circle',
                                      color: AppTheme
                                          .lightTheme.colorScheme.primary,
                                      size: 24)
                                  : null,
                              onTap: () {
                                if (!isSelected) {
                                  setState(() {
                                    _selectedVideos.add(video);
                                  });
                                }
                              });
                        })),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Done')),
                ]));
  }

  void _handleRemoveVideo(int index) {
    setState(() {
      _selectedVideos.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Video removed from merge list'),
        duration: Duration(seconds: 2)));
  }

  void _handleReorderVideos(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final item = _selectedVideos.removeAt(oldIndex);
      _selectedVideos.insert(newIndex, item);
    });
  }

  void _handlePreviewVideo(int index) {
    final video = _selectedVideos[index];
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Opening preview for ${video['filename']}'),
        duration: Duration(seconds: 2)));
  }

  void _handlePreviewMerge() {
    if (_selectedVideos.length < 2) {
      _showErrorDialog('Please select at least 2 videos to preview merge.');
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Generating merge preview...'),
        duration: Duration(seconds: 3)));
  }

  void _handleMergeVideos() {
    if (_selectedVideos.length < 2) {
      _showErrorDialog('Please select at least 2 videos to merge.');
      return;
    }

    final totalSize = _calculateTotalFileSize();
    if (totalSize > 500) {
      // Mock size limit
      _showErrorDialog(
          'Total file size exceeds limit. Please select fewer or smaller videos.');
      return;
    }

    setState(() {
      _isProcessing = true;
      _mergeProgress = 0.0;
      _currentOperation = 'Initializing merge process...';
    });

    _startMergeProcess();
  }

  void _startMergeProcess() {
    final operations = [
      'Analyzing video compatibility...',
      'Processing video ${1} of ${_selectedVideos.length}...',
      'Processing video ${2} of ${_selectedVideos.length}...',
      if (_selectedVideos.length > 2) 'Processing remaining videos...',
      'Applying transition effects...',
      'Rendering final video...',
      'Finalizing output...',
    ];

    int currentStep = 0;
    final totalSteps = operations.length;

    void updateProgress() {
      if (currentStep < totalSteps && mounted) {
        setState(() {
          _currentOperation = operations[currentStep];
          _mergeProgress = (currentStep + 1) / totalSteps;
        });
        currentStep++;

        Future.delayed(Duration(seconds: 2), updateProgress);
      } else if (mounted) {
        setState(() {
          _isProcessing = false;
        });
        _showMergeSuccess();
      }
    }

    updateProgress();
  }

  void _handleCancelMerge() {
    setState(() {
      _isProcessing = false;
      _mergeProgress = 0.0;
      _currentOperation = '';
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Merge process cancelled'),
        duration: Duration(seconds: 2)));
  }

  void _handleMenuAction(String action) {
    if (action == 'clear') {
      _showClearConfirmDialog();
    }
  }

  void _showClearConfirmDialog() {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
                title: Text('Clear All Videos'),
                content: Text(
                    'Are you sure you want to remove all selected videos?'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel')),
                  ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _selectedVideos.clear();
                        });
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text('All videos cleared'),
                            duration: Duration(seconds: 2)));
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor:
                              AppTheme.lightTheme.colorScheme.error,
                          foregroundColor: Colors.white),
                      child: Text('Clear')),
                ]));
  }

  void _showErrorDialog(String message) {
    showDialog(
        context: context,
        builder: (context) =>
            AlertDialog(title: Text('Error'), content: Text(message), actions: [
              ElevatedButton(
                  onPressed: () => Navigator.pop(context), child: Text('OK')),
            ]));
  }

  void _showMergeSuccess() {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
                title: Text('Merge Complete!'),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  CustomIconWidget(
                      iconName: 'check_circle', color: Colors.green, size: 48),
                  SizedBox(height: 2.h),
                  Text('Videos have been successfully merged!'),
                ]),
                actions: [
                  TextButton(
                      onPressed: () {
                        Navigator.pop(context); // Close dialog
                        Navigator.pop(context); // Return to previous screen
                      },
                      child: Text('Done')),
                  ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text('Opening merged video preview...'),
                            duration: Duration(seconds: 2)));
                      },
                      child: Text('Preview')),
                ]));
  }

  double _calculateTotalFileSize() {
    // Mock calculation - in real app would calculate actual file sizes
    return _selectedVideos.length * 50.0; // 50MB per video average
  }
}