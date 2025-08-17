import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/timeline_scrubber_widget.dart';
import './widgets/trim_controls_widget.dart';
import './widgets/video_player_widget.dart';

class TrimVideoScreen extends StatefulWidget {
  const TrimVideoScreen({Key? key}) : super(key: key);

  @override
  State<TrimVideoScreen> createState() => _TrimVideoScreenState();
}

class _TrimVideoScreenState extends State<TrimVideoScreen>
    with TickerProviderStateMixin {
  // Video properties
  String _videoPath = '';
  Duration _totalDuration = Duration(minutes: 2, seconds: 30); // Mock duration
  Duration _currentPosition = Duration.zero;
  Duration _startTrim = Duration.zero;
  Duration _endTrim = Duration(minutes: 2, seconds: 30);
  bool _isPlaying = false;
  bool _isProcessing = false;
  bool _isFullScreen = false;

  // Animation controllers
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // Mock video thumbnails
  final List<String> _thumbnails = List.generate(
    10,
    (index) => 'https://picsum.photos/100/60?random=$index',
  );

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadVideoData();
    
    // Lock to landscape for better timeline manipulation
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
      DeviceOrientation.portraitUp,
    ]);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    // Reset orientation
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));
    _fadeController.forward();
  }

  void _loadVideoData() {
    // Get video path from navigation arguments
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        setState(() {
          _videoPath = args['videoPath'] ?? '';
          _totalDuration = args['duration'] ?? Duration(minutes: 2, seconds: 30);
          _endTrim = _totalDuration;
        });
      }
    });
  }

  void _onPlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
    });
    
    // Haptic feedback
    HapticFeedback.lightImpact();
    
    // Mock video playback control
    if (_isPlaying) {
      _startPlayback();
    } else {
      _pausePlayback();
    }
  }

  void _startPlayback() {
    // In a real implementation, this would control actual video playback
    // For now, we'll simulate playback progress
    Future.delayed(Duration(milliseconds: 100), () {
      if (_isPlaying && mounted) {
        setState(() {
          _currentPosition = Duration(
            milliseconds: (_currentPosition.inMilliseconds + 100)
                .clamp(0, _totalDuration.inMilliseconds),
          );
        });
        if (_currentPosition < _totalDuration) {
          _startPlayback();
        } else {
          setState(() {
            _isPlaying = false;
            _currentPosition = Duration.zero;
          });
        }
      }
    });
  }

  void _pausePlayback() {
    setState(() {
      _isPlaying = false;
    });
  }

  void _onFullScreen() {
    setState(() {
      _isFullScreen = !_isFullScreen;
    });
    
    if (_isFullScreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    
    HapticFeedback.mediumImpact();
  }

  void _onPositionChanged(Duration position) {
    setState(() {
      _currentPosition = position;
    });
  }

  void _onTrimChanged(Duration start, Duration end) {
    setState(() {
      _startTrim = start;
      _endTrim = end;
    });
    
    // Provide haptic feedback for trim adjustments
    HapticFeedback.selectionClick();
  }

  void _onReset() {
    setState(() {
      _startTrim = Duration.zero;
      _endTrim = _totalDuration;
      _currentPosition = Duration.zero;
      _isPlaying = false;
    });
    
    HapticFeedback.mediumImpact();
    
    // Show reset confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Trim selection reset'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _onSaveTrim() async {
    if (_startTrim == Duration.zero && _endTrim == _totalDuration) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a trim range first'),
          backgroundColor: AppTheme.lightTheme.colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      // Simulate video processing
      await Future.delayed(Duration(seconds: 3));
      
      // In a real implementation, this would:
      // 1. Process the video trim using video editing libraries
      // 2. Save the trimmed video to device storage
      // 3. Update the project with the new video path
      
      if (mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                CustomIconWidget(
                  iconName: 'check_circle',
                  color: Colors.white,
                  size: 20,
                ),
                SizedBox(width: 2.w),
                Text('Video trimmed successfully!'),
              ],
            ),
            backgroundColor: AppTheme.getSuccessColor(true),
            behavior: SnackBarBehavior.floating,
          ),
        );
        
        // Navigate back to project detail screen
        Navigator.pop(context, {
          'trimmed': true,
          'startTrim': _startTrim,
          'endTrim': _endTrim,
          'duration': _endTrim - _startTrim,
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to trim video. Please try again.'),
            backgroundColor: AppTheme.lightTheme.colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  Duration get _selectedDuration => _endTrim - _startTrim;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Trim Video',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          onPressed: _isProcessing ? null : () => Navigator.pop(context),
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: _isProcessing 
              ? AppTheme.lightTheme.colorScheme.outline
              : AppTheme.lightTheme.colorScheme.onSurface,
            size: 24,
          ),
        ),
        actions: [
          if (!_isProcessing)
            TextButton.icon(
              onPressed: _onSaveTrim,
              icon: CustomIconWidget(
                iconName: 'save',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 20,
              ),
              label: Text(
                'Save',
                style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          SizedBox(width: 2.w),
        ],
        elevation: 0,
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      ),
      body: Stack(
        children: [
          FadeTransition(
            opacity: _fadeAnimation,
            child: SafeArea(
              child: Column(
                children: [
                  // Video player section
                  Expanded(
                    flex: 3,
                    child: Container(
                      padding: EdgeInsets.all(4.w),
                      child: VideoPlayerWidget(
                        videoPath: _videoPath,
                        isPlaying: _isPlaying,
                        currentPosition: _currentPosition,
                        totalDuration: _totalDuration,
                        onPlayPause: _onPlayPause,
                        onFullScreen: _onFullScreen,
                      ),
                    ),
                  ),
                  
                  // Timeline section
                  Expanded(
                    flex: 2,
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 2.h),
                      child: Column(
                        children: [
                          // Timeline title
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4.w),
                            child: Row(
                              children: [
                                CustomIconWidget(
                                  iconName: 'timeline',
                                  color: AppTheme.lightTheme.colorScheme.primary,
                                  size: 20,
                                ),
                                SizedBox(width: 2.w),
                                Text(
                                  'Timeline',
                                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Spacer(),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                                  decoration: BoxDecoration(
                                    color: AppTheme.lightTheme.colorScheme.secondaryContainer,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    'Pinch to zoom',
                                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                                      color: AppTheme.lightTheme.colorScheme.onSecondaryContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          SizedBox(height: 2.h),
                          
                          // Timeline scrubber
                          Expanded(
                            child: TimelineScrubberWidget(
                              totalDuration: _totalDuration,
                              currentPosition: _currentPosition,
                              startTrim: _startTrim,
                              endTrim: _endTrim,
                              onPositionChanged: _onPositionChanged,
                              onTrimChanged: _onTrimChanged,
                              thumbnails: _thumbnails,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Controls section
                  TrimControlsWidget(
                    selectedDuration: _selectedDuration,
                    onReset: _onReset,
                    onSave: _onSaveTrim,
                    isProcessing: _isProcessing,
                  ),
                ],
              ),
            ),
          ),
          
          if (_isProcessing)
            Container(
              color: Colors.black.withValues(alpha: 0.5),
              child: Center(
                child: Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.lightTheme.colorScheme.primary,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        'Processing Video Trim',
                        style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        'Please wait while we process your video...',
                        style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 2.h),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _isProcessing = false;
                          });
                        },
                        child: Text(
                          'Cancel',
                          style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}