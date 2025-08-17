import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';

class TimelineScrubberWidget extends StatefulWidget {
  final Duration totalDuration;
  final Duration currentPosition;
  final Duration startTrim;
  final Duration endTrim;
  final Function(Duration) onPositionChanged;
  final Function(Duration, Duration) onTrimChanged;
  final List<String> thumbnails;

  const TimelineScrubberWidget({
    Key? key,
    required this.totalDuration,
    required this.currentPosition,
    required this.startTrim,
    required this.endTrim,
    required this.onPositionChanged,
    required this.onTrimChanged,
    this.thumbnails = const [],
  }) : super(key: key);

  @override
  State<TimelineScrubberWidget> createState() => _TimelineScrubberWidgetState();
}

class _TimelineScrubberWidgetState extends State<TimelineScrubberWidget> {
  double _scale = 1.0;
  bool _isDraggingStart = false;
  bool _isDraggingEnd = false;
  bool _isDraggingPlayhead = false;

  double _durationToPosition(Duration duration) {
    if (widget.totalDuration.inMilliseconds == 0) return 0.0;
    return (duration.inMilliseconds / widget.totalDuration.inMilliseconds) *
        100.w;
  }

  Duration _positionToDuration(double position) {
    final ratio = position / 100.w;
    return Duration(
        milliseconds: (widget.totalDuration.inMilliseconds * ratio).round());
  }

  void _onPanUpdate(DragUpdateDetails details, String handle) {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final localPosition = renderBox.globalToLocal(details.globalPosition);
    final newDuration = _positionToDuration(localPosition.dx);

    // Haptic feedback
    HapticFeedback.selectionClick();

    if (handle == 'start') {
      final clampedStart = Duration(
        milliseconds: newDuration.inMilliseconds
            .clamp(0, widget.endTrim.inMilliseconds - 1000),
      );
      widget.onTrimChanged(clampedStart, widget.endTrim);
    } else if (handle == 'end') {
      final clampedEnd = Duration(
        milliseconds: newDuration.inMilliseconds.clamp(
          widget.startTrim.inMilliseconds + 1000,
          widget.totalDuration.inMilliseconds,
        ),
      );
      widget.onTrimChanged(widget.startTrim, clampedEnd);
    } else if (handle == 'playhead') {
      final clampedPosition = Duration(
        milliseconds: newDuration.inMilliseconds
            .clamp(0, widget.totalDuration.inMilliseconds),
      );
      widget.onPositionChanged(clampedPosition);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 12.h,
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      child: GestureDetector(
        onScaleStart: (details) {
          setState(() {
            _scale = 1.0;
          });
        },
        onScaleUpdate: (details) {
          setState(() {
            _scale = details.scale.clamp(1.0, 3.0);
          });
        },
        child: Transform.scale(
          scaleX: _scale,
          child: Stack(
            children: [
              // Timeline background with thumbnails
              Container(
                height: 8.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppTheme.lightTheme.colorScheme.outline
                        .withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Row(
                    children: List.generate(10, (index) {
                      return Expanded(
                        child: Container(
                          height: double.infinity,
                          margin: EdgeInsets.symmetric(horizontal: 0.5),
                          decoration: BoxDecoration(
                            color: AppTheme.lightTheme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Center(
                            child: CustomIconWidget(
                              iconName: 'image',
                              color: AppTheme.lightTheme.colorScheme.outline
                                  .withValues(alpha: 0.5),
                              size: 16,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),

              // Trim selection overlay
              Positioned(
                left: _durationToPosition(widget.startTrim),
                width: _durationToPosition(widget.endTrim) -
                    _durationToPosition(widget.startTrim),
                child: Container(
                  height: 8.h,
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.lightTheme.colorScheme.primary,
                      width: 2,
                    ),
                  ),
                ),
              ),

              // Start trim handle
              Positioned(
                left: _durationToPosition(widget.startTrim) - 3.w,
                child: GestureDetector(
                  onPanStart: (details) {
                    setState(() {
                      _isDraggingStart = true;
                    });
                    HapticFeedback.mediumImpact();
                  },
                  onPanUpdate: (details) => _onPanUpdate(details, 'start'),
                  onPanEnd: (details) {
                    setState(() {
                      _isDraggingStart = false;
                    });
                  },
                  child: Container(
                    width: 6.w,
                    height: 10.h,
                    decoration: BoxDecoration(
                      color: _isDraggingStart
                          ? AppTheme.lightTheme.colorScheme.primary
                          : AppTheme.lightTheme.colorScheme.primary
                              .withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomIconWidget(
                          iconName: 'drag_handle',
                          color: Colors.white,
                          size: 16,
                        ),
                        SizedBox(height: 0.5.h),
                        Text(
                          'START',
                          style: AppTheme.lightTheme.textTheme.labelSmall
                              ?.copyWith(
                            color: Colors.white,
                            fontSize: 8.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // End trim handle
              Positioned(
                left: _durationToPosition(widget.endTrim) - 3.w,
                child: GestureDetector(
                  onPanStart: (details) {
                    setState(() {
                      _isDraggingEnd = true;
                    });
                    HapticFeedback.mediumImpact();
                  },
                  onPanUpdate: (details) => _onPanUpdate(details, 'end'),
                  onPanEnd: (details) {
                    setState(() {
                      _isDraggingEnd = false;
                    });
                  },
                  child: Container(
                    width: 6.w,
                    height: 10.h,
                    decoration: BoxDecoration(
                      color: _isDraggingEnd
                          ? AppTheme.lightTheme.colorScheme.primary
                          : AppTheme.lightTheme.colorScheme.primary
                              .withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomIconWidget(
                          iconName: 'drag_handle',
                          color: Colors.white,
                          size: 16,
                        ),
                        SizedBox(height: 0.5.h),
                        Text(
                          'END',
                          style: AppTheme.lightTheme.textTheme.labelSmall
                              ?.copyWith(
                            color: Colors.white,
                            fontSize: 8.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Playhead indicator
              Positioned(
                left: _durationToPosition(widget.currentPosition) - 1,
                child: GestureDetector(
                  onPanStart: (details) {
                    setState(() {
                      _isDraggingPlayhead = true;
                    });
                  },
                  onPanUpdate: (details) => _onPanUpdate(details, 'playhead'),
                  onPanEnd: (details) {
                    setState(() {
                      _isDraggingPlayhead = false;
                    });
                  },
                  child: Container(
                    width: 2,
                    height: 10.h,
                    decoration: BoxDecoration(
                      color: _isDraggingPlayhead
                          ? AppTheme.lightTheme.colorScheme.error
                          : AppTheme.lightTheme.colorScheme.error
                              .withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 2,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Playhead handle
              Positioned(
                left: _durationToPosition(widget.currentPosition) - 2.w,
                top: -1.h,
                child: GestureDetector(
                  onPanStart: (details) {
                    setState(() {
                      _isDraggingPlayhead = true;
                    });
                  },
                  onPanUpdate: (details) => _onPanUpdate(details, 'playhead'),
                  onPanEnd: (details) {
                    setState(() {
                      _isDraggingPlayhead = false;
                    });
                  },
                  child: Container(
                    width: 4.w,
                    height: 4.w,
                    decoration: BoxDecoration(
                      color: _isDraggingPlayhead
                          ? AppTheme.lightTheme.colorScheme.error
                          : AppTheme.lightTheme.colorScheme.error
                              .withValues(alpha: 0.8),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 3,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Container(
                        width: 2.w,
                        height: 2.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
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
