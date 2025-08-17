import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/camera_capture_widget.dart';
import './widgets/project_name_input_widget.dart';
import './widgets/video_selection_widget.dart';

class NewProjectScreen extends StatefulWidget {
  const NewProjectScreen({Key? key}) : super(key: key);

  @override
  State<NewProjectScreen> createState() => _NewProjectScreenState();
}

class _NewProjectScreenState extends State<NewProjectScreen> {
  final TextEditingController _projectNameController = TextEditingController();
  File? _selectedVideo;
  bool _isLoading = false;
  String? _errorMessage;
  bool _hasUnsavedChanges = false;

  // Supported video formats
  final List<String> _supportedFormats = ['mp4', 'mov', 'avi'];
  final int _maxFileSizeBytes = 500 * 1024 * 1024; // 500MB

  @override
  void dispose() {
    _projectNameController.dispose();
    super.dispose();
  }

  String _generateProjectName() {
    final now = DateTime.now();
    return 'Project ${now.day}/${now.month}/${now.year}';
  }

  Future<void> _selectVideoFromGallery() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      // Request storage permission for mobile
      if (!kIsWeb && Platform.isAndroid) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          setState(() {
            _errorMessage = 'Storage permission is required to select videos';
            _isLoading = false;
          });
          return;
        }
      }

      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: _supportedFormats,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = File(result.files.first.path!);

        // Validate file
        final validationError = await _validateVideoFile(file);
        if (validationError != null) {
          setState(() {
            _errorMessage = validationError;
            _isLoading = false;
          });
          return;
        }

        setState(() {
          _selectedVideo = file;
          _hasUnsavedChanges = true;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to select video. Please try again.';
        _isLoading = false;
      });
    }
  }

  Future<String?> _validateVideoFile(File file) async {
    try {
      // Check if file exists
      if (!await file.exists()) {
        return 'Selected file does not exist';
      }

      // Check file size
      final fileSize = await file.length();
      if (fileSize > _maxFileSizeBytes) {
        return 'File size too large. Maximum allowed size is 500MB';
      }

      if (fileSize == 0) {
        return 'Selected file is empty or corrupted';
      }

      // Check file extension
      final fileName = file.path.toLowerCase();
      final hasValidExtension =
          _supportedFormats.any((format) => fileName.endsWith('.$format'));

      if (!hasValidExtension) {
        return 'Unsupported file format. Please select MP4, MOV, or AVI files';
      }

      return null; // File is valid
    } catch (e) {
      return 'Failed to validate file. Please try again.';
    }
  }

  void _showCameraCapture() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CameraCaptureWidget(
        onVideoRecorded: (File videoFile) {
          Navigator.pop(context);
          setState(() {
            _selectedVideo = videoFile;
            _hasUnsavedChanges = true;
          });
        },
        onClose: () => Navigator.pop(context),
      ),
    );
  }

  void _showVideoSourceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Select Video Source',
          style: AppTheme.lightTheme.textTheme.titleLarge,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: CustomIconWidget(
                iconName: 'video_library',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 24,
              ),
              title: Text('Choose from Gallery'),
              subtitle: Text('Select existing video from device'),
              onTap: () {
                Navigator.pop(context);
                _selectVideoFromGallery();
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'videocam',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 24,
              ),
              title: Text('Record New Video'),
              subtitle: Text('Use camera to record video'),
              onTap: () {
                Navigator.pop(context);
                _showCameraCapture();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _replaceVideo() {
    _showVideoSourceDialog();
  }

  Future<void> _createProject() async {
    if (_selectedVideo == null) return;

    try {
      setState(() {
        _isLoading = true;
      });

      // Get project name or use auto-generated
      final projectName = _projectNameController.text.trim().isEmpty
          ? _generateProjectName()
          : _projectNameController.text.trim();

      // Create project data
      final projectData = {
        'title': projectName,
        'createdAt': DateTime.now(),
        'filePath': _selectedVideo!.path,
      };

      // Simulate project creation delay
      await Future.delayed(Duration(milliseconds: 500));

      // Navigate to project detail screen
      Navigator.pushReplacementNamed(
        context,
        '/project-detail-screen',
        arguments: projectData,
      );
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to create project. Please try again.';
        _isLoading = false;
      });
    }
  }

  Future<bool> _onWillPop() async {
    if (!_hasUnsavedChanges) return true;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Discard Changes?'),
        content: Text(
            'You have selected a video. Are you sure you want to go back?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Discard'),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(
            'New Project',
            style: AppTheme.lightTheme.appBarTheme.titleTextStyle,
          ),
          leading: IconButton(
            onPressed: () async {
              if (await _onWillPop()) {
                Navigator.pop(context);
              }
            },
            icon: CustomIconWidget(
              iconName: 'close',
              color: AppTheme.lightTheme.colorScheme.onSurface,
              size: 24,
            ),
          ),
          backgroundColor: AppTheme.lightTheme.appBarTheme.backgroundColor,
          elevation: AppTheme.lightTheme.appBarTheme.elevation,
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(4.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Project name input
                      ProjectNameInputWidget(
                        controller: _projectNameController,
                        onChanged: () {
                          setState(() {
                            _hasUnsavedChanges = true;
                          });
                        },
                      ),

                      SizedBox(height: 4.h),

                      // Video selection
                      VideoSelectionWidget(
                        selectedVideo: _selectedVideo,
                        isLoading: _isLoading,
                        errorMessage: _errorMessage,
                        onVideoSelected: (file) {
                          setState(() {
                            _selectedVideo = file;
                            _hasUnsavedChanges = true;
                          });
                        },
                        onSelectVideo: _showVideoSourceDialog,
                        onReplaceVideo: _replaceVideo,
                      ),

                      SizedBox(height: 4.h),

                      // Additional info
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: AppTheme
                              .lightTheme.colorScheme.primaryContainer
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppTheme.lightTheme.colorScheme.primary
                                .withValues(alpha: 0.2),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CustomIconWidget(
                                  iconName: 'info_outline',
                                  color:
                                      AppTheme.lightTheme.colorScheme.primary,
                                  size: 20,
                                ),
                                SizedBox(width: 2.w),
                                Text(
                                  'Project Information',
                                  style: AppTheme
                                      .lightTheme.textTheme.titleSmall
                                      ?.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color:
                                        AppTheme.lightTheme.colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 1.h),
                            Text(
                              '• Maximum file size: 500MB\n• Supported formats: MP4, MOV, AVI\n• You can trim, add text, and merge videos after creation',
                              style: AppTheme.lightTheme.textTheme.bodySmall
                                  ?.copyWith(
                                color: AppTheme.lightTheme.colorScheme.onSurface
                                    .withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom action area
              Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surface,
                  border: Border(
                    top: BorderSide(
                      color: AppTheme.lightTheme.colorScheme.outline
                          .withValues(alpha: 0.2),
                    ),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: (_selectedVideo != null && !_isLoading)
                        ? _createProject
                        : null,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 3.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                                ),
                              ),
                              SizedBox(width: 2.w),
                              Text('Creating Project...'),
                            ],
                          )
                        : Text(
                            'Create Project',
                            style: AppTheme.lightTheme.textTheme.titleMedium
                                ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
