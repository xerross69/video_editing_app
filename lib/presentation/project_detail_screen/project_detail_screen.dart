import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/editing_tools_widget.dart';
import './widgets/project_metadata_widget.dart';
import './widgets/recent_edits_widget.dart';
import './widgets/video_preview_widget.dart';

class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({Key? key}) : super(key: key);

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  bool _isLoading = false;
  bool _isProcessing = false;

  // Mock project data
  final Map<String, dynamic> _projectData = {
    "id": 1,
    "title": "Summer Vacation Highlights",
    "createdAt": DateTime(2025, 8, 15, 14, 30),
    "duration": "02:45",
    "fileSize": "156.7 MB",
    "resolution": "1920x1080",
    "thumbnailUrl":
        "https://images.pexels.com/photos/1174732/pexels-photo-1174732.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
    "filePath": "/storage/videos/summer_vacation.mp4",
  };

  // Mock recent edits data
  final List<Map<String, dynamic>> _recentEdits = [
    {
      "type": "trim",
      "description": "Trimmed video from 00:15 to 02:45",
      "timestamp": DateTime.now().subtract(Duration(minutes: 15)),
    },
    {
      "type": "text",
      "description": "Added text overlay: 'Beach Day Fun!'",
      "timestamp": DateTime.now().subtract(Duration(hours: 2)),
    },
    {
      "type": "merge",
      "description": "Merged with sunset_clip.mp4",
      "timestamp": DateTime.now().subtract(Duration(hours: 5)),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: _isLoading
          ? _buildLoadingState()
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VideoPreviewWidget(
                    project: _projectData,
                    onPlayVideo: _handlePlayVideo,
                  ),
                  ProjectMetadataWidget(project: _projectData),
                  SizedBox(height: 2.h),
                  EditingToolsWidget(
                    onTrimVideo: _handleTrimVideo,
                    onAddTextOverlay: _handleAddTextOverlay,
                    onMergeVideos: _handleMergeVideos,
                  ),
                  SizedBox(height: 2.h),
                  RecentEditsWidget(
                    recentEdits: _recentEdits,
                    onUndoEdit: _handleUndoEdit,
                  ),
                  SizedBox(height: 10.h), // Space for FAB
                ],
              ),
            ),
      floatingActionButton: _isProcessing
          ? null
          : FloatingActionButton.extended(
              onPressed: _handleExportProject,
              icon: CustomIconWidget(
                iconName: 'file_download',
                color: Colors.white,
                size: 20,
              ),
              label: Text(
                'Export Project',
                style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              backgroundColor: AppTheme.lightTheme.colorScheme.primary,
            ),
    );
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
          size: 24,
        ),
      ),
      title: Text(
        _projectData['title'] as String? ?? 'Project Details',
        style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppTheme.lightTheme.colorScheme.onSurface,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      actions: [
        PopupMenuButton<String>(
          onSelected: _handleMenuAction,
          icon: CustomIconWidget(
            iconName: 'more_vert',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 24,
          ),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'share',
              child: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'share',
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                    size: 20,
                  ),
                  SizedBox(width: 3.w),
                  Text('Share'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'rename',
              child: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'edit',
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                    size: 20,
                  ),
                  SizedBox(width: 3.w),
                  Text('Rename'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'delete',
                    color: AppTheme.lightTheme.colorScheme.error,
                    size: 20,
                  ),
                  SizedBox(width: 3.w),
                  Text(
                    'Delete',
                    style: TextStyle(
                      color: AppTheme.lightTheme.colorScheme.error,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: AppTheme.lightTheme.colorScheme.primary,
          ),
          SizedBox(height: 2.h),
          Text(
            _isProcessing ? 'Processing video...' : 'Loading project...',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  void _handlePlayVideo() {
    // Simulate video playback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening video player...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _handleTrimVideo() {
    Navigator.pushNamed(context, '/trim-video-screen');
  }

  void _handleAddTextOverlay() {
    Navigator.pushNamed(context, AppRoutes.addTextOverlay);
  }

  void _handleMergeVideos() {
    Navigator.pushNamed(context, AppRoutes.mergeVideos);
  }

  void _handleUndoEdit(int editIndex) {
    setState(() {
      _isProcessing = true;
    });

    // Simulate undo operation
    Future.delayed(Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _recentEdits.removeAt(editIndex);
          _isProcessing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Edit undone successfully'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    });
  }

  void _handleExportProject() {
    _showExportDialog();
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'share':
        _handleShareProject();
        break;
      case 'rename':
        _showRenameDialog();
        break;
      case 'delete':
        _showDeleteDialog();
        break;
    }
  }

  void _handleShareProject() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening share options...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showRenameDialog() {
    final TextEditingController controller = TextEditingController(
      text: _projectData['title'] as String,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Rename Project'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: 'Project Name',
            border: OutlineInputBorder(),
          ),
          maxLength: 50,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                setState(() {
                  _projectData['title'] = controller.text.trim();
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Project renamed successfully'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            child: Text('Rename'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Project'),
        content: Text(
          'Are you sure you want to delete this project? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context); // Go back to home screen
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Project deleted successfully'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lightTheme.colorScheme.error,
              foregroundColor: Colors.white,
            ),
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showExportDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Export Project'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Choose export quality:'),
            SizedBox(height: 2.h),
            ListTile(
              title: Text('High Quality (1080p)'),
              subtitle: Text('Best quality, larger file size'),
              leading: Radio<String>(
                value: 'high',
                groupValue: 'high',
                onChanged: (value) {},
              ),
            ),
            ListTile(
              title: Text('Medium Quality (720p)'),
              subtitle: Text('Good quality, moderate file size'),
              leading: Radio<String>(
                value: 'medium',
                groupValue: 'high',
                onChanged: (value) {},
              ),
            ),
            ListTile(
              title: Text('Low Quality (480p)'),
              subtitle: Text('Smaller file size, lower quality'),
              leading: Radio<String>(
                value: 'low',
                groupValue: 'high',
                onChanged: (value) {},
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _startExport();
            },
            child: Text('Export'),
          ),
        ],
      ),
    );
  }

  void _startExport() {
    setState(() {
      _isProcessing = true;
    });

    // Simulate export process
    Future.delayed(Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Project exported successfully!'),
            duration: Duration(seconds: 3),
            action: SnackBarAction(
              label: 'View',
              onPressed: () {
                // Handle view exported file
              },
            ),
          ),
        );
      }
    });
  }
}
