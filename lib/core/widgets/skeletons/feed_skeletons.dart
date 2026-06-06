import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/core/widgets/shimmer_loading.dart';
import 'package:flutter/material.dart';

class PostCardSkeleton extends StatelessWidget {
  const PostCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children:  [
                ShimmerBone(width: 56, height: 56, borderRadius: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBone(width: double.infinity, height: 14),
                      SizedBox(height: 8),
                      ShimmerBone(width: 120, height: 12),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            ShimmerBone(width: double.infinity, height: 12),
            SizedBox(height: 8),
            ShimmerBone(width: 220, height: 12),
            SizedBox(height: 12),
            ShimmerBone(width: double.infinity, height: 180, borderRadius: 12),
            SizedBox(height: 12),
            Row(
              children: [
                ShimmerBone(width: 72, height: 28, borderRadius: 14),
                SizedBox(width: 12),
                ShimmerBone(width: 72, height: 28, borderRadius: 14),
                SizedBox(width: 12),
                ShimmerBone(width: 72, height: 28, borderRadius: 14),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class JobCardSkeleton extends StatelessWidget {
  const JobCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: const Row(
          children: [
            ShimmerBone(width: 52, height: 52, borderRadius: 26),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBone(width: double.infinity, height: 14),
                  SizedBox(height: 8),
                  ShimmerBone(width: 160, height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EventCardSkeleton extends StatelessWidget {
  const EventCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerBone(width: double.infinity, height: 140, borderRadius: 16),
            Padding(
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBone(width: 80, height: 22, borderRadius: 11),
                  SizedBox(height: 10),
                  ShimmerBone(width: double.infinity, height: 16),
                  SizedBox(height: 8),
                  ShimmerBone(width: 180, height: 12),
                  SizedBox(height: 12),
                  ShimmerBone(width: 120, height: 34, borderRadius: 17),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationItemSkeleton extends StatelessWidget {
  const NotificationItemSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerBone(width: 44, height: 44, borderRadius: 22),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBone(width: double.infinity, height: 12),
                  SizedBox(height: 8),
                  ShimmerBone(width: 140, height: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PeopleCardSkeleton extends StatelessWidget {
  const PeopleCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding:EdgeInsets.fromLTRB(10, 12, 10, 0),
                child: Column(
                  children:[
                    ShimmerBone(width: 66, height: 66, borderRadius: 33),
                    SizedBox(height: 10),
                    ShimmerBone(width: double.infinity, height: 13),
                    SizedBox(height: 6),
                    ShimmerBone(width: 90, height: 10),
                    SizedBox(height: 8),
                    ShimmerBone(width: 110, height: 10),
                  ],
                ),
              ),
            ),
           Padding(
              padding: EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: ShimmerBone(width: double.infinity, height: 40, borderRadius: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class BusinessCardSkeleton extends StatelessWidget {
  const BusinessCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerBone(width: double.infinity, height: 120, borderRadius: 16),
            Padding(
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBone(width: double.infinity, height: 14),
                  SizedBox(height: 8),
                  ShimmerBone(width: 200, height: 12),
                  SizedBox(height: 10),
                  ShimmerBone(width: 110, height: 28, borderRadius: 14),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ListTileSkeleton extends StatelessWidget {
  const ListTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppShimmer(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            ShimmerBone(width: 48, height: 48, borderRadius: 24),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBone(width: double.infinity, height: 12),
                  SizedBox(height: 8),
                  ShimmerBone(width: 120, height: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FeedSkeletons {
  FeedSkeletons._();

  static Widget postList({
    int count = 6,
    EdgeInsets padding = EdgeInsets.zero,
  }) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: padding,
      itemCount: count,
      itemBuilder: (_, __) => const PostCardSkeleton(),
    );
  }

  static Widget jobList({int count = 6}) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: count,
      itemBuilder: (_, __) => const JobCardSkeleton(),
    );
  }

  static Widget eventList({int count = 5}) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: count,
      itemBuilder: (_, __) => const EventCardSkeleton(),
    );
  }

  static Widget notificationList({int count = 6}) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: count,
      itemBuilder: (_, __) => const NotificationItemSkeleton(),
    );
  }

  static Widget peopleGrid({int count = 6}) {
    return GridView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(15, 0, 15, 15),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 13,
        crossAxisSpacing: 13,
        childAspectRatio: 0.64,
      ),
      itemCount: count,
      itemBuilder: (_, __) => const PeopleCardSkeleton(),
    );
  }

  static Widget businessList({int count = 5}) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: count,
      itemBuilder: (_, __) => const BusinessCardSkeleton(),
    );
  }

  static Widget listTiles({int count = 6}) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: count,
      itemBuilder: (_, __) => const ListTileSkeleton(),
    );
  }
}
