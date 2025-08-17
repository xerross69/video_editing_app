import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/position_controls_widget.dart';
import './widgets/text_customization_panel_widget.dart';
import './widgets/timeline_scrubber_overlay_widget.dart';

class AddTextOverlayScreen extends StatefulWidget {
  const AddTextOverlayScreen({Key? key}) : super(key: key);

  @override
  State<AddTextOverlayScreen> createState() => _AddTextOverlayScreenState();
}

class _AddTextOverlayScreenState extends State<AddTextOverlayScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _textController = TextEditingController();
  bool _isProcessing = false;

  // Text properties
  String _overlayText = '';
  String _selectedFont = 'Inter';
  double _fontSize = 24.0;
  Color _textColor = Colors.white;
  String _alignment = 'center';
  bool _hasBackground = false;
  double _opacity = 1.0;

  // Position properties
  double _xPosition = 0.5;
  double _yPosition = 0.5;

  // Timeline properties
  double _startTime = 0.0;
  double _endTime = 10.0;
  final double _totalDuration = 165.0; // 2:45 in seconds

  // Mock video data
  final Map<String, dynamic> _videoData = {
    "thumbnailUrl":
        "https://images.pexels.com/photos/1174732/pexels-photo-1174732.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
    "title": "Summer Vacation Highlights",
    "duration": "02:45",
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _textController.addListener(() {
      setState(() {
        _overlayText = _textController.text;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        appBar: _buildAppBar(),
        body: _isProcessing
            ? _buildProcessingState()
            : Column(children: [
                _buildVideoPreviewSection(),
                _buildTextInputSection(),
                _buildCustomizationTabs(),
                Expanded(child: _buildTabContent()),
              ]),
        floatingActionButton: _isProcessing
            ? null
            : FloatingActionButton.extended(
                onPressed: _handleAddTextOverlay,
                icon: CustomIconWidget(
                    iconName: 'add', color: Colors.white, size: 20),
                label: Text('Add Text',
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
        title: Text('Add Text Overlay',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.lightTheme.colorScheme.onSurface)),
        actions: [
          IconButton(
              onPressed: _handleSaveOverlay,
              icon: CustomIconWidget(
                  iconName: 'save',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 24)),
        ]);
  }

  Widget _buildVideoPreviewSection() {
    return Container(
        height: 25.h,
        margin: EdgeInsets.all(4.w),
        child: Stack(children: [
          // Video preview container
          Container(
              width: double.infinity,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12), color: Colors.black),
              child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CustomImageWidget(
                      imageUrl: _videoData["thumbnailUrl"],
                      height: 25.h,
                      width: double.infinity,
                      fit: BoxFit.cover))),
          // Text overlay preview
          if (_overlayText.isNotEmpty)
            Positioned(
                left: _xPosition * (100.w - 8.w) - (_overlayText.length * 8),
                top: _yPosition * 25.h - 2.h,
                child: Container(
                    padding: _hasBackground
                        ? EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h)
                        : EdgeInsets.zero,
                    decoration: _hasBackground
                        ? BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(6))
                        : null,
                    child: Opacity(
                        opacity: _opacity,
                        child: Text(_overlayText,
                            style: GoogleFonts.getFont(_selectedFont
                                    .toLowerCase()
                                    .replaceAll(' ', ''))
                                .copyWith(
                                    fontSize: _fontSize,
                                    color: _textColor,
                                    fontWeight: FontWeight.w600),
                            textAlign: _alignment == 'left'
                                ? TextAlign.left
                                : _alignment == 'right'
                                    ? TextAlign.right
                                    : TextAlign.center)))),
          // Play button overlay
          Center(
              child: Container(
                  width: 12.w,
                  height: 12.w,
                  decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      shape: BoxShape.circle),
                  child: Center(
                      child: CustomIconWidget(
                          iconName: 'play_arrow',
                          color: Colors.white,
                          size: 28)))),
        ]));
  }

  Widget _buildTextInputSection() {
    return Container(
        margin: EdgeInsets.symmetric(horizontal: 4.w),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Overlay Text',
              style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.colorScheme.onSurface)),
          SizedBox(height: 1.h),
          TextFormField(
              controller: _textController,
              decoration: InputDecoration(
                  hintText: 'Enter text to overlay on video...',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
                  suffixIcon: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Padding(
                            padding: EdgeInsets.only(right: 3.w, bottom: 1.h),
                            child: Text('${_overlayText.length}/100',
                                style: AppTheme.lightTheme.textTheme.bodySmall
                                    ?.copyWith(
                                        color: _overlayText.length > 100
                                            ? AppTheme
                                                .lightTheme.colorScheme.error
                                            : AppTheme.lightTheme.colorScheme
                                                .outline))),
                      ])),
              maxLines: 2,
              maxLength: 100,
              buildCounter: (context,
                      {required currentLength,
                      required isFocused,
                      maxLength}) =>
                  null),
          SizedBox(height: 2.h),
        ]));
  }

  Widget _buildCustomizationTabs() {
    return Container(
        margin: EdgeInsets.symmetric(horizontal: 4.w),
        child: TabBar(
            controller: _tabController,
            tabs: [
              Tab(
                  icon: CustomIconWidget(iconName: 'font_download', size: 20),
                  text: 'Style'),
              Tab(
                  icon: CustomIconWidget(iconName: 'open_with', size: 20),
                  text: 'Position'),
              Tab(
                  icon: CustomIconWidget(iconName: 'schedule', size: 20),
                  text: 'Timeline'),
            ],
            labelColor: AppTheme.lightTheme.colorScheme.primary,
            unselectedLabelColor: AppTheme.lightTheme.colorScheme.outline,
            indicatorColor: AppTheme.lightTheme.colorScheme.primary));
  }

  Widget _buildTabContent() {
    return Container(
        margin: EdgeInsets.only(top: 2.h),
        child: TabBarView(controller: _tabController, children: [
          SingleChildScrollView(
              child: TextCustomizationPanelWidget(
                  selectedFont: _selectedFont,
                  fontSize: _fontSize,
                  textColor: _textColor,
                  alignment: _alignment,
                  hasBackground: _hasBackground,
                  opacity: _opacity,
                  onFontChanged: (font) => setState(() => _selectedFont = font),
                  onFontSizeChanged: (size) => setState(() => _fontSize = size),
                  onColorChanged: (color) => setState(() => _textColor = color),
                  onAlignmentChanged: (align) =>
                      setState(() => _alignment = align),
                  onBackgroundToggled: (hasBack) =>
                      setState(() => _hasBackground = hasBack),
                  onOpacityChanged: (opacity) =>
                      setState(() => _opacity = opacity))),
          SingleChildScrollView(
              child: PositionControlsWidget(
                  xPosition: _xPosition,
                  yPosition: _yPosition,
                  onXPositionChanged: (x) => setState(() => _xPosition = x),
                  onYPositionChanged: (y) => setState(() => _yPosition = y))),
          SingleChildScrollView(
              child: TimelineScrubberOverlayWidget(
                  startTime: _startTime,
                  endTime: _endTime,
                  totalDuration: _totalDuration,
                  onStartTimeChanged: (time) =>
                      setState(() => _startTime = time),
                  onEndTimeChanged: (time) => setState(() => _endTime = time))),
        ]));
  }

  Widget _buildProcessingState() {
    return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      CircularProgressIndicator(color: AppTheme.lightTheme.colorScheme.primary),
      SizedBox(height: 2.h),
      Text('Adding text overlay...',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.7))),
    ]));
  }

  void _handleSaveOverlay() {
    if (_overlayText.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Please enter text for the overlay'),
          backgroundColor: AppTheme.lightTheme.colorScheme.error));
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Text overlay saved as draft'),
        duration: Duration(seconds: 2)));
  }

  void _handleAddTextOverlay() {
    if (_overlayText.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Please enter text for the overlay'),
          backgroundColor: AppTheme.lightTheme.colorScheme.error));
      return;
    }

    if (_overlayText.length > 100) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Text is too long. Maximum 100 characters allowed.'),
          backgroundColor: AppTheme.lightTheme.colorScheme.error));
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    // Simulate text overlay processing
    Future.delayed(Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Text overlay added successfully!'),
            duration: Duration(seconds: 3),
            action: SnackBarAction(label: 'Preview', onPressed: () {})));
      }
    });
  }
}