import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:alconnect/features/events/presentation/controllers/event_controller.dart';
import 'package:alconnect/features/events/presentation/widgets/team_request_sheet.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:alconnect/models/event/event_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class EventDetailsScreen extends StatefulWidget {
  const EventDetailsScreen({super.key, required this.eventId});
  final String eventId;

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  final _ctrl    = Get.find<EventController>();
  final _navCtrl = Get.find<NavigationController>();

  @override
  void initState() {
    super.initState();
    _ctrl.fetchEventById(widget.eventId);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (_ctrl.isLoading.value && _ctrl.selectedEvent.value == null) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }

      final event = _ctrl.selectedEvent.value;
      if (event == null) {
        return Scaffold(
          appBar: AppBar(),
          body: const Center(child: Text('Event not found')),
        );
      }

      final currentUserId = _navCtrl.currentUser.value?.id ?? '';
      final isOwner = event.creatorId == currentUserId;
      final isRegistered = _ctrl.isRegistered(event.id);

      return Scaffold(
        backgroundColor: AppColors.surface,
        body: CustomScrollView(
          slivers: [
            // ── Cover SliverAppBar ──────────────────────────
            SliverAppBar(
              expandedHeight: 240,
              pinned: true,
              backgroundColor: AppColors.primary,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.white),
                onPressed: Get.back,
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    event.bannerUrl != null && event.bannerUrl!.isNotEmpty
                        ? AppCachedImage(
                            imageUrl: event.bannerUrl,
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) =>
                                _bannerFallback(event),
                          )
                        : _bannerFallback(event),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent,
                                   Colors.black87],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 16, left: 16, right: 16,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (event.primaryCategory != null)
                            Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: event.primaryCategory!.flutterColor,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(event.primaryCategory!.name,
                                style: AppTextStyles.style(
                                  fontSize: 11, fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                )),
                            ),
                          Text(event.title,
                            style: AppTextStyles.style(
                              fontSize: 22, fontWeight: FontWeight.w700,
                              color: Colors.white,
                            )),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Body ────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Pending badge for owner
                    if (event.isPending && isOwner)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.orange),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.hourglass_top_rounded,
                                color: Colors.orange, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'This event is under review and will go '
                              'live once approved.',
                              style: AppTextStyles.style(
                                fontSize: 12, color: Colors.orange,
                                fontWeight: FontWeight.w500,
                              )),
                          ],
                        ),
                      ),

                    // Quick info cards
                    _infoGrid(event),

                    const SizedBox(height: 20),

                    // Short description
                    if (event.shortDescription.isNotEmpty) ...[
                      Text(event.shortDescription,
                        style: AppTextStyles.style(
                          fontSize: 14, color: AppColors.textSecondary,
                          height: 1.6,
                        )),
                      const SizedBox(height: 16),
                    ],

                    // Why attend
                    if (event.description.isNotEmpty) ...[
                      _sectionTitle('Why Attend?'),
                      Text(event.description,
                        style: AppTextStyles.style(
                          fontSize: 14, color: AppColors.textSecondary,
                          height: 1.6,
                        )),
                      const SizedBox(height: 20),
                    ],

                    // Highlights
                    if (event.highlights.isNotEmpty) ...[
                      _sectionTitle('Event Highlights'),
                      Wrap(
                        spacing: 8, runSpacing: 8,
                        children: event.highlights.map((h) =>
                          _highlightChip(h)).toList(),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Prize pool
                    if (event.hasPrize) ...[
                      _infoRow(Icons.emoji_events_rounded,
                          '₹${event.prizePool} Prize Pool',
                          color: Colors.amber),
                      const SizedBox(height: 12),
                    ],

                    // Organizers
                    if (event.organizers.isNotEmpty) ...[
                      _sectionTitle('Organizers'),
                      ...event.organizers.map(_personRow),
                      const SizedBox(height: 16),
                    ],

                    // Speakers
                    if (event.speakers.isNotEmpty) ...[
                      _sectionTitle('Speakers'),
                      ...event.speakers.map((s) => _speakerRow(s))
                          ,
                      const SizedBox(height: 16),
                    ],

                    // Contact
                    _sectionTitle('Contact'),
                    if (event.contactPerson.isNotEmpty)
                      _infoRow(Iconsax.user, event.contactPerson),
                    if (event.contactEmail.isNotEmpty)
                      _infoRow(Iconsax.message, event.contactEmail),

                    const SizedBox(height: 16),

                    // Social links
                    if (event.websiteUrl.isNotEmpty ||
                        event.instagramUrl.isNotEmpty) ...[
                      _sectionTitle('Links'),
                      if (event.websiteUrl.isNotEmpty)
                        GestureDetector(
                          onTap: () => launchUrl(
                              Uri.parse(event.websiteUrl)),
                          child: _infoRow(Icons.link_rounded,
                              event.websiteUrl,
                              color: AppColors.primary),
                        ),
                      if (event.instagramUrl.isNotEmpty)
                        _infoRow(Icons.camera_alt_outlined,
                            event.instagramUrl,
                            color: AppColors.primary),
                      const SizedBox(height: 16),
                    ],

                    // Notes
                    if (event.additionalNotes.isNotEmpty) ...[
                      _sectionTitle('Additional Notes'),
                      Text(event.additionalNotes,
                        style: AppTextStyles.style(
                          fontSize: 13, color: AppColors.textSecondary,
                          height: 1.5,
                        )),
                      const SizedBox(height: 16),
                    ],

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ],
        ),

        // ── Bottom action bar ─────────────────────────────
        bottomNavigationBar: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Registration CTA
              if (!isOwner) ...[
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isRegistered || event.isFull ||
                            !event.isRegistrationOpen
                        ? null
                        : () async {
                            final ok = await _ctrl.register(event.id);
                            if (ok) {
                              Get.snackbar(
                                '🎉 Registered!',
                                'You are now registered for ${event.title}',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: AppColors.primarySurface,
                                colorText: AppColors.primary,
                              );
                            } else {
                              Get.snackbar('Error',
                                  _ctrl.lastError.value ??
                                      'Registration failed',
                                  snackPosition: SnackPosition.BOTTOM);
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isRegistered
                          ? AppColors.success
                          : AppColors.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.surfaceMuted,
                      shape: const StadiumBorder(),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (isRegistered)
                          const Icon(Icons.check_rounded, size: 18),
                        if (isRegistered) const SizedBox(width: 6),
                        Text(
                          isRegistered
                              ? 'Registered ✓'
                              : event.isFull
                                  ? 'Event Full'
                                  : !event.isRegistrationOpen
                                      ? 'Registration Closed'
                                      : 'Register Now',
                          style: AppTextStyles.style(
                            fontSize: 16, fontWeight: FontWeight.w600,
                            color: Colors.white,
                          )),
                      ],
                    ),
                  ),
                ),
              ],

              // Team matching button
              if (event.allowTeamMatching && !isOwner) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: () => showTeamRequestSheet(
                      context: context,
                      event: event,
                      onSubmit: (data) =>
                          _ctrl.sendTeamRequest(event.id, data),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(Iconsax.people, size: 16),
                    label: const Text('Find Teammates'),
                  ),
                ),
              ],

              // Owner actions
              if (isOwner) ...[
                if (event.canEdit)
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final result = await Get.toNamed(
                          AppRoutes.eventEdit,
                          arguments: event.id.toString(),
                        );
                        if (result == true) {
                          await _ctrl.fetchEventById(widget.eventId);
                          await _ctrl.fetchMyEvents();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Edit Event'),
                    ),
                  ),
                if (event.canEdit) const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(Iconsax.people, size: 16),
                    label: Text(
                        'View ${event.registrationCount} Registrations'),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    });
  }

  Widget _bannerFallback(EventModel event) {
    final cat = event.primaryCategory;
    return Container(
      color: cat?.flutterColor.withValues(alpha: 0.2) ??
          AppColors.primarySurface,
      child: Center(
        child: Icon(cat?.iconData ?? Icons.event_rounded,
            size: 64,
            color: cat?.flutterColor.withValues(alpha: 0.4) ??
                AppColors.primary.withValues(alpha: 0.3)),
      ),
    );
  }

  Widget _infoGrid(EventModel event) {
    return Row(
      children: [
        Expanded(child: _infoCard(
          icon: Iconsax.calendar,
          title: DateFormat('MMM d').format(event.eventDate),
          subtitle: DateFormat('h:mm a').format(event.eventDate),
        )),
        const SizedBox(width: 10),
        Expanded(child: _infoCard(
          icon: event.isOnline
              ? Icons.videocam_outlined
              : Iconsax.location,
          title: event.isOnline ? 'Online' : event.venue,
          subtitle: event.eventType.toUpperCase(),
        )),
        const SizedBox(width: 10),
        Expanded(child: _infoCard(
          icon: Iconsax.people,
          title: event.registrationCount.toString(),
          subtitle: 'Registered',
          highlight: event.isFull,
        )),
      ],
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String subtitle,
    bool highlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlight ? AppColors.error : AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20,
              color: highlight ? AppColors.error : AppColors.primary),
          const SizedBox(height: 4),
          Text(title,
            style: AppTextStyles.style(
              fontSize: 13, fontWeight: FontWeight.w700,
              color: highlight ? AppColors.error : AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center),
          Text(subtitle,
            style: AppTextStyles.style(
                fontSize: 10, color: AppColors.textSecondary),
            textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(text, style: AppTextStyles.style(
      fontSize: 15, fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    )),
  );

  Widget _infoRow(IconData icon, String text,
      {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16,
              color: color ?? AppColors.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: AppTextStyles.style(
              fontSize: 13,
              color: color ?? AppColors.textSecondary,
            )),
          ),
        ],
      ),
    );
  }

  Widget _highlightChip(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: AppColors.primarySurface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.border),
    ),
    child: Text(label, style: AppTextStyles.style(
      fontSize: 12, fontWeight: FontWeight.w500,
      color: AppColors.primary,
    )),
  );

  Widget _personRow(EventOrganizer o) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: AppColors.primarySurface,
          backgroundImage: o.photoUrl.isNotEmpty
              ? cachedNetworkImageProvider(o.photoUrl) : null,
          child: o.photoUrl.isEmpty
              ? Text(o.name.isNotEmpty ? o.name[0].toUpperCase() : 'O',
                  style: AppTextStyles.style(
                      fontSize: 12, color: AppColors.primary))
              : null,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(o.name, style: AppTextStyles.style(
            fontSize: 13, fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          )),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.primarySurface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(o.role, style: AppTextStyles.style(
            fontSize: 10, color: AppColors.primary,
            fontWeight: FontWeight.w600,
          )),
        ),
      ],
    ),
  );

  Widget _speakerRow(EventSpeaker s) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.primarySurface,
          backgroundImage: s.photoUrl.isNotEmpty
              ? cachedNetworkImageProvider(s.photoUrl) : null,
          child: s.photoUrl.isEmpty
              ? Text(s.name.isNotEmpty ? s.name[0].toUpperCase() : 'S',
                  style: AppTextStyles.style(
                      fontSize: 14, color: AppColors.primary))
              : null,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.name, style: AppTextStyles.style(
                fontSize: 13, fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              )),
              if (s.topic.isNotEmpty)
                Text(s.topic, style: AppTextStyles.style(
                    fontSize: 11, color: AppColors.textSecondary)),
              if (s.headline.isNotEmpty)
                Text(s.headline, style: AppTextStyles.style(
                    fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
        ),
      ],
    ),
  );
}
