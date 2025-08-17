import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/empty_state_widget.dart';
import './widgets/project_card_widget.dart';
import './widgets/project_context_menu_widget.dart';
import './widgets/search_bar_widget.dart';
import './widgets/skeleton_card_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = true;
  bool _isSearchActive = false;
  String _searchQuery = '';
  List<Map<String, dynamic>> _allProjects = [];
  List<Map<String, dynamic>> _filteredProjects = [];

  // Mock project data
  final List<Map<String, dynamic>> _mockProjects = [
    {
      "id": 1,
      "title": "Summer Vacation Highlights",
      "createdAt": DateTime(2025, 8, 15),
      "thumbnailUrl":
          "https://images.pexels.com/photos/1174732/pexels-photo-1174732.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "duration": "02:45",
      "filePath": "/storage/videos/summer_vacation.mp4",
      "status": "completed"
    },
    {
      "id": 2,
      "title": "Birthday Party Memories",
      "createdAt": DateTime(2025, 8, 12),
      "thumbnailUrl":
          "https://images.pexels.com/photos/1190298/pexels-photo-1190298.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "duration": "01:32",
      "filePath": "/storage/videos/birthday_party.mp4",
      "status": "completed"
    },
    {
      "id": 3,
      "title": "Wedding Ceremony Edit",
      "createdAt": DateTime(2025, 8, 10),
      "thumbnailUrl":
          "https://images.pexels.com/photos/1024993/pexels-photo-1024993.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "duration": "05:20",
      "filePath": "/storage/videos/wedding_ceremony.mp4",
      "status": "in-progress"
    },
    {
      "id": 4,
      "title": "Travel Documentary",
      "createdAt": DateTime(2025, 8, 8),
      "thumbnailUrl":
          "https://images.pexels.com/photos/1371360/pexels-photo-1371360.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "duration": "08:15",
      "filePath": "/storage/videos/travel_doc.mp4",
      "status": "completed"
    },
    {
      "id": 5,
      "title": "Product Launch Video",
      "createdAt": DateTime(2025, 8, 5),
      "thumbnailUrl":
          "https://images.pexels.com/photos/3184291/pexels-photo-3184291.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "duration": "03:42",
      "filePath": "/storage/videos/product_launch.mp4",
      "status": "completed"
    }
  ];

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate loading delay
    await Future.delayed(Duration(milliseconds: 1500));

    setState(() {
      _allProjects = List.from(_mockProjects);
      _filteredProjects = List.from(_allProjects);
      _isLoading = false;
    });
  }

  void _filterProjects(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredProjects = List.from(_allProjects);
        _isSearchActive = false;
      } else {
        _isSearchActive = true;
        _filteredProjects = _allProjects
            .where((project) => (project['title'] as String)
                .toLowerCase()
                .contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  void _clearSearch() {
    setState(() {
      _searchQuery = '';
      _filteredProjects = List.from(_allProjects);
      _isSearchActive = false;
    });
  }

  void _navigateToNewProject() {
    Navigator.pushNamed(context, '/new-project-screen');
  }

  void _navigateToProjectDetail(Map<String, dynamic> project) {
    Navigator.pushNamed(
      context,
      '/project-detail-screen',
      arguments: project,
    );
  }

  void _showProjectContextMenu(
      BuildContext context, Map<String, dynamic> project) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: EdgeInsets.all(4.w),
        child: ProjectContextMenuWidget(
          project: project,
          onRename: () => _renameProject(project),
          onDuplicate: () => _duplicateProject(project),
          onDelete: () => _deleteProject(project),
          onShare: () => _shareProject(project),
        ),
      ),
    );
  }

  void _renameProject(Map<String, dynamic> project) {
    final TextEditingController controller = TextEditingController(
      text: project['title'] as String,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Rename Project',
          style: AppTheme.lightTheme.textTheme.titleLarge,
        ),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: 'Project Name',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          autofocus: true,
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
                  final index =
                      _allProjects.indexWhere((p) => p['id'] == project['id']);
                  if (index != -1) {
                    _allProjects[index]['title'] = controller.text.trim();
                    _filterProjects(_searchQuery);
                  }
                });
                Navigator.pop(context);
                Fluttertoast.showToast(
                  msg: "Project renamed successfully",
                  toastLength: Toast.LENGTH_SHORT,
                );
              }
            },
            child: Text('Rename'),
          ),
        ],
      ),
    );
  }

  void _duplicateProject(Map<String, dynamic> project) {
    final Map<String, dynamic> duplicatedProject = Map.from(project);
    duplicatedProject['id'] = DateTime.now().millisecondsSinceEpoch;
    duplicatedProject['title'] = '${project['title']} (Copy)';
    duplicatedProject['createdAt'] = DateTime.now();

    setState(() {
      _allProjects.insert(0, duplicatedProject);
      _filterProjects(_searchQuery);
    });

    Fluttertoast.showToast(
      msg: "Project duplicated successfully",
      toastLength: Toast.LENGTH_SHORT,
    );
  }

  void _deleteProject(Map<String, dynamic> project) {
    final int index = _allProjects.indexWhere((p) => p['id'] == project['id']);
    if (index != -1) {
      setState(() {
        _allProjects.removeAt(index);
        _filterProjects(_searchQuery);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Project deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              setState(() {
                _allProjects.insert(index, project);
                _filterProjects(_searchQuery);
              });
            },
          ),
        ),
      );
    }
  }

  void _shareProject(Map<String, dynamic> project) {
    Fluttertoast.showToast(
      msg: "Sharing ${project['title']}...",
      toastLength: Toast.LENGTH_SHORT,
    );
  }

  Future<void> _refreshProjects() async {
    await _loadProjects();
    Fluttertoast.showToast(
      msg: "Projects refreshed",
      toastLength: Toast.LENGTH_SHORT,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'QuickEdit',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.lightTheme.colorScheme.primary,
          ),
        ),
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              // Profile action placeholder
              Fluttertoast.showToast(
                msg: "Profile feature coming soon",
                toastLength: Toast.LENGTH_SHORT,
              );
            },
            icon: CircleAvatar(
              radius: 4.w,
              backgroundColor: AppTheme.lightTheme.colorScheme.primaryContainer,
              child: CustomIconWidget(
                iconName: 'person',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 5.w,
              ),
            ),
          ),
          SizedBox(width: 2.w),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          if (_allProjects.isNotEmpty)
            SearchBarWidget(
              onSearchChanged: _filterProjects,
              onClear: _clearSearch,
            ),

          // Main Content
          Expanded(
            child: _isLoading
                ? _buildLoadingState()
                : _filteredProjects.isEmpty
                    ? _isSearchActive
                        ? _buildNoSearchResults()
                        : EmptyStateWidget(
                            onCreateProject: _navigateToNewProject)
                    : _buildProjectsList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToNewProject,
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        child: CustomIconWidget(
          iconName: 'add',
          color: Colors.white,
          size: 6.w,
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      itemCount: 5,
      itemBuilder: (context, index) => SkeletonCardWidget(),
    );
  }

  Widget _buildNoSearchResults() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'search_off',
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 15.w,
            ),
            SizedBox(height: 2.h),
            Text(
              'No projects found',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Try searching with different keywords',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectsList() {
    return RefreshIndicator(
      onRefresh: _refreshProjects,
      color: AppTheme.lightTheme.colorScheme.primary,
      child: ListView.builder(
        padding: EdgeInsets.symmetric(vertical: 1.h),
        itemCount: _filteredProjects.length,
        itemBuilder: (context, index) {
          final project = _filteredProjects[index];
          return ProjectCardWidget(
            project: project,
            onTap: () => _navigateToProjectDetail(project),
            onLongPress: () => _showProjectContextMenu(context, project),
            onDelete: () => _deleteProject(project),
          );
        },
      ),
    );
  }
}
