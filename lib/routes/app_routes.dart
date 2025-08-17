import 'package:flutter/material.dart';
import '../presentation/project_detail_screen/project_detail_screen.dart';
import '../presentation/home_screen/home_screen.dart';
import '../presentation/new_project_screen/new_project_screen.dart';
import '../presentation/trim_video_screen/trim_video_screen.dart';
import '../presentation/add_text_overlay_screen/add_text_overlay_screen.dart';
import '../presentation/merge_videos_screen/merge_videos_screen.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String projectDetail = '/project-detail-screen';
  static const String home = '/home-screen';
  static const String newProject = '/new-project-screen';
  static const String trimVideo = '/trim-video-screen';
  static const String addTextOverlay = '/add-text-overlay-screen';
  static const String mergeVideos = '/merge-videos-screen';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const ProjectDetailScreen(),
    projectDetail: (context) => const ProjectDetailScreen(),
    home: (context) => const HomeScreen(),
    newProject: (context) => const NewProjectScreen(),
    trimVideo: (context) => const TrimVideoScreen(),
    addTextOverlay: (context) => const AddTextOverlayScreen(),
    mergeVideos: (context) => const MergeVideosScreen(),
    // TODO: Add your other routes here
  };
}
