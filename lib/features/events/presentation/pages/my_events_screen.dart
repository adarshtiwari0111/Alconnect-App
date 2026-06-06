import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/features/events/presentation/controllers/event_controller.dart';
import 'package:alconnect/features/events/presentation/widgets/event_feed_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class MyEventsScreen extends StatefulWidget {
  const MyEventsScreen({super.key});

  @override
  State<MyEventsScreen> createState() => _MyEventsScreenState();
}

class _MyEventsScreenState extends State<MyEventsScreen> {
  final _ctrl = Get.find<EventController>();

  @override
  void initState() {
    super.initState();
    _ctrl.fetchMyEvents();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceMuted,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceMuted,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary, size: 20),
          onPressed: Get.back,
        ),
        title: Text('My Events',
          style: AppTextStyles.style(
            fontSize: 16, fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          )),
        actions: [
          TextButton.icon(
            onPressed: () => Get.toNamed(AppRoutes.eventCreate),
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Create'),
            style: TextButton.styleFrom(
                foregroundColor: AppColors.primary),
          ),
        ],
      ),
      body: Obx(() {
        if (_ctrl.myEvents.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Iconsax.calendar_add,
                    size: 56, color: AppColors.textSecondary),
                const SizedBox(height: 16),
                Text("You haven't created any events yet",
                  style: AppTextStyles.style(
                    fontSize: 15, fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  )),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () => Get.toNamed(AppRoutes.eventCreate),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Create Event'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _ctrl.fetchMyEvents,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
            itemCount: _ctrl.myEvents.length,
            itemBuilder: (_, i) {
              final event = _ctrl.myEvents[i];
              return EventFeedCard(
                event: event,
                isOwner: true,
                isRegistered: false,
                onTap: () => Get.toNamed(
                  AppRoutes.eventDetails,
                  arguments: event.id.toString(),
                ),
                onEdit: event.canEdit
                    ? () async {
                        final result = await Get.toNamed(
                          AppRoutes.eventEdit,
                          arguments: event.id.toString(),
                        );
                        if (result == true) {
                          await _ctrl.fetchMyEvents();
                        }
                      }
                    : null,
              );
            },
          ),
        );
      }),
    );
  }
}
