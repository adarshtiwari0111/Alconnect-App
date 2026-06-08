// import 'package:alconnect/constants/url_api.dart';
import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/core/constants/api_pagination.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:alconnect/core/widgets/skeletons/feed_skeletons.dart';
import 'package:alconnect/features/jobs/data/services/JobServices.dart';
import 'package:flutter/material.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:get/get.dart';
// import 'dart:convert';

import 'package:alconnect/models/JobModel.dart';

/// Jobs feed with location/sort filters and navigation to details/posting.
class JobFeedPage extends StatefulWidget {
  const JobFeedPage({super.key});

  @override
  _JobFeedPageState createState() => _JobFeedPageState();
}

class _JobFeedPageState extends State<JobFeedPage> {
  List<Job> jobs = [];
  final ScrollController _scrollController = ScrollController();

  int _page = ApiPagination.initialPage;
  static const _limit = ApiPagination.defaultPageSize;
  bool _hasMore = true;
  bool _isLoading = false;
  bool _isPaginating = false;
  bool _initialLoadComplete = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _fetchJobs(refresh: true);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_hasMore || _isPaginating || _isLoading) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      _fetchJobs(loadMore: true);
    }
  }

  Future<void> _fetchJobs({bool refresh = false, bool loadMore = false}) async {
    if (loadMore) {
      if (_isPaginating || !_hasMore) return;
      setState(() => _isPaginating = true);
    } else {
      if (_isLoading && !refresh) return;
      setState(() {
        _isLoading = true;
        _page = ApiPagination.initialPage;
        _hasMore = true;
        if (refresh) {
          jobs = [];
        }
      });
    }

    final jobServices = Get.find<JobServices>();
    final response = await jobServices.getAllJobs(page: _page, limit: _limit);

    if (response != null && response.statusCode == 200) {
      final list = _extractJobs(response.data);
      final parsed = list
          .whereType<Map<String, dynamic>>()
          .map(Job.fromJson)
          .toList();

      setState(() {
        if (loadMore) {
          final existingIds = jobs.map((job) => job.id).toSet();
          jobs.addAll(parsed.where((job) => !existingIds.contains(job.id)));
        } else {
          jobs = parsed;
        }

        final total = _parseTotal(response.data);
        if (total > 0) {
          _hasMore = jobs.length < total;
        } else {
          _hasMore = parsed.length >= _limit;
        }

        if (parsed.isNotEmpty) {
          _page++;
        } else {
          _hasMore = false;
        }

        _initialLoadComplete = true;
      });
    } else if (!loadMore) {
      setState(() => _initialLoadComplete = true);
    }

    setState(() {
      _isLoading = false;
      _isPaginating = false;
    });
  }

  List<dynamic> _extractJobs(dynamic data) {
    if (data is List) return data;
    if (data is! Map) return <dynamic>[];

    final map = Map<String, dynamic>.from(data);
    final inner = map['data'];
    if (inner is List) return inner;
    if (inner is Map) {
      final nested = Map<String, dynamic>.from(inner);
      if (nested['jobs'] is List) return nested['jobs'] as List;
    }
    if (map['jobs'] is List) return map['jobs'] as List;
    return <dynamic>[];
  }

  int _parseTotal(dynamic data) {
    if (data is! Map) return 0;
    final map = Map<String, dynamic>.from(data);
    final inner = map['data'];
    if (inner is Map) {
      final total = inner['total'];
      if (total is num) return total.toInt();
    }
    final total = map['total'];
    if (total is num) return total.toInt();
    return 0;
  }

  String? selectedLocation;
  String selectedSort = 'Newest';
  List<Job> get filteredJobs {
    List<Job> filtered = jobs;
    if (selectedLocation != null) {
      filtered =
          filtered.where((job) => job.location == selectedLocation).toList();
    }
    if (selectedSort == 'Newest') {
      filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } else {
      filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialLoadComplete && _isLoading) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          title: const Text(
            "Job Feed",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: FeedSkeletons.jobList(),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text(
          "Job Feed",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: "Post a Job",
            onPressed: () {
              Get.toNamed(AppRoutes.jobPost);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: jobs.isEmpty
            ? const Center(
                child: Text(
                  "No jobs available",
                  style: TextStyle(fontSize: 18, color: AppColors.grey600),
                ),
              )
            : Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButton<String>(
                          hint: const Text("Filter by Location"),
                          isExpanded: true,
                          value: selectedLocation,
                          items: jobs
                              .map((job) => job.location)
                              .toSet()
                              .map((loc) => DropdownMenuItem(
                                    value: loc,
                                    child: Text(loc),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedLocation = value;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      DropdownButton<String>(
                        value: selectedSort,
                        items: ['Newest', 'Oldest'].map((sort) {
                          return DropdownMenuItem(
                            value: sort,
                            child: Text(sort),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedSort = value!;
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () => _fetchJobs(refresh: true),
                      child: ListView.builder(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: filteredJobs.length + (_isPaginating ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index >= filteredJobs.length) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Center(
                                child: SizedBox(
                                  width: 24,
                                  height: 24,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                ),
                              ),
                            );
                          }

                          final job = filteredJobs[index];
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 16,
                            ),
                            leading: CircleAvatar(
                              backgroundImage:
                                  cachedNetworkImageProvider(job.companyLogoUrl),
                              radius: 28,
                            ),
                            title: Text(
                              job.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Text(
                              "${job.company} • ${job.location}",
                              style:
                                  const TextStyle(color: AppColors.grey700),
                            ),
                            trailing: const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                            ),
                            onTap: () {
                              Get.toNamed(
                                AppRoutes.jobDetails,
                                arguments: job,
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
