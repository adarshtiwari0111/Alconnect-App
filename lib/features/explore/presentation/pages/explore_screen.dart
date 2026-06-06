import 'package:alconnect/app/theme/app_button_styles.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/features/business/presentation/controllers/business_controller.dart';
import 'package:alconnect/features/connections/presentation/controllers/connection_controller.dart';
import 'package:alconnect/features/explore/presentation/controllers/explore_controller.dart';
import 'package:alconnect/features/explore/presentation/pages/business_tab.dart';
import 'package:alconnect/features/explore/presentation/pages/explore_theme.dart';
import 'package:alconnect/features/explore/presentation/pages/jobs_tab.dart';
import 'package:alconnect/features/explore/presentation/pages/people_tab.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Unified Explore screen with three tabs: People, Jobs, Business.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final TextEditingController _searchController;
  late final ExploreController _ctrl;
  late final ConnectionController _connectionCtrl;
  late final BusinessController _businessCtrl;
  late ExploreTheme _theme;

  // bool _showBusinessFab = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _searchController = TextEditingController();
    _ctrl = Get.find<ExploreController>();
    _connectionCtrl = Get.find<ConnectionController>();
    _businessCtrl = Get.find<BusinessController>();
    _connectionCtrl.ensureRequestsLoaded();
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        _ctrl.selectedTab.value = _tabController.index;
        // setState(() {
        //   _showBusinessFab = _tabController.index == 2;
        // });
      }
    });
    // _showBusinessFab = _tabController.index == 2;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildTabBar() {
    const tabs = <(String label, IconData icon)>[
      ('People', Icons.people_outline),
      ('Jobs', Icons.work_outline),
      ('Business', Icons.business_outlined),
    ];
    return Obx(() {
      final active = _ctrl.selectedTab.value;
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Row(
          children: List.generate(tabs.length, (i) {
            final isActive = active == i;
            final (label, icon) = tabs[i];
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i < tabs.length - 1 ? 8 : 0),
                child: OutlinedButton.icon(
                  onPressed: () {
                    _tabController.animateTo(i);
                    _ctrl.selectedTab.value = i;
                  },
                  style: AppButtonStyles.pillCompact(isActive: isActive),
                  icon: Icon(icon, size: 16),
                  label: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      );
    });
  }

  Widget _buildSearchBar() {
    return Obx(() {
      final isBusinessTab = _ctrl.selectedTab.value == 2;
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        child: TextField(
          controller: _searchController,
          onChanged: _ctrl.onSearchChanged,
          style: TextStyle(fontSize: 14, color: _theme.textPrimary),
          decoration: InputDecoration(
            hintText: isBusinessTab
                ? 'Search businesses by name, industry...'
                : 'Explore your campus network...',
            hintStyle: TextStyle(color: _theme.textSecondary, fontSize: 14),
            prefixIcon:
                Icon(Icons.search, color: _theme.textSecondary, size: 20),
            suffixIcon: Obx(() => _ctrl.searchQuery.value.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.close,
                        size: 18, color: _theme.textSecondary),
                    onPressed: () {
                      _searchController.clear();
                      _ctrl.onSearchChanged('');
                    },
                  )
                : const SizedBox.shrink()),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            filled: true,
            fillColor: _theme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(50),
              borderSide: BorderSide(color: _theme.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(50),
              borderSide: BorderSide(color: _theme.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(50),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    _theme = ExploreTheme.of(context);
    // final activeTabIndex = _tabController.index;

    return Scaffold(
        backgroundColor: _theme.surfaceMuted,
        appBar: AppBar(
          backgroundColor: _theme.surfaceMuted,
          elevation: 2,
          toolbarHeight: 72,
          titleSpacing: 16,
          title: Align(
            alignment: Alignment.centerLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Explore',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: _theme.textPrimary,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Build, Connect And Grow Together',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _theme.textSecondary,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(100),
            child: Column(
              children: [
                _buildSearchBar(),
                _buildTabBar(),
              ],
            ),
          ),
        ),
        body: AnimatedBuilder(
            animation: _tabController,
            builder: (context, child) {
              final index = _tabController.index;
              return TabBarView(controller: _tabController, children: [
                ExplorePeopleTab(
                  theme: _theme,
                  ctrl: _ctrl,
                  connectionCtrl: _connectionCtrl,
                ),
                ExploreJobsTab(
                  theme: _theme,
                  ctrl: _ctrl,
                  isActive: index == 1,
                ),
                ExploreBusinessTab(
                  theme: _theme,
                  ctrl: _ctrl,
                  businessCtrl: _businessCtrl,
                  showFab: index == 2,
                ),
              ]);
            })
     );
  }
}
