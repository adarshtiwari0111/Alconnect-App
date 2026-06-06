import 'package:alconnect/app/theme/app_colors.dart';
import 'package:flutter/material.dart';

class EventCategory {
  final int id;
  final String name;
  final String slug;
  final String icon;
  final String color;
  final String description;

  const EventCategory({
    required this.id,
    required this.name,
    required this.slug,
    this.icon = 'event',
    this.color = '#7C4DFF',
    this.description = '',
  });

  factory EventCategory.fromJson(Map<String, dynamic> j) => EventCategory(
        id: _readInt(j['id']),
        name: j['name']?.toString() ?? '',
        slug: j['slug']?.toString() ?? '',
        icon: j['icon']?.toString() ?? 'event',
        color: j['color']?.toString() ?? '#7C4DFF',
        description: j['description']?.toString() ?? '',
      );

  static int _readInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  Color get flutterColor {
    try {
      final hex = color.replaceAll('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return AppColors.primary;
    }
  }

  IconData get iconData {
    switch (icon) {
      case 'code':
        return Icons.code_rounded;
      case 'tools':
        return Icons.build_outlined;
      case 'music':
        return Icons.music_note_outlined;
      case 'sports':
        return Icons.sports_outlined;
      case 'school':
        return Icons.school_outlined;
      case 'people':
        return Icons.people_outline;
      case 'business':
        return Icons.business_center_outlined;
      case 'groups':
        return Icons.groups_outlined;
      case 'work':
        return Icons.work_outline;
      default:
        return Icons.event_outlined;
    }
  }
}

/// Fallback when the categories API is unavailable or not yet seeded.
const List<EventCategory> defaultEventCategories = [
  EventCategory(
    id: 1,
    name: 'Tech / Hackathon',
    slug: 'tech-hackathon',
    icon: 'code',
    color: '#7C4DFF',
    description: 'Coding competitions, hackathons, tech fests',
  ),
  EventCategory(
    id: 2,
    name: 'Workshop',
    slug: 'workshop',
    icon: 'tools',
    color: '#FF8A4C',
    description: 'Hands-on learning sessions',
  ),
  EventCategory(
    id: 3,
    name: 'Cultural',
    slug: 'cultural',
    icon: 'music',
    color: '#BE185D',
    description: 'Cultural fests, performances, arts',
  ),
  EventCategory(
    id: 4,
    name: 'Sports',
    slug: 'sports',
    icon: 'sports',
    color: '#22C55E',
    description: 'Sports events and tournaments',
  ),
  EventCategory(
    id: 5,
    name: 'Academic / Lecture',
    slug: 'academic-lecture',
    icon: 'school',
    color: '#0EA5E9',
    description: 'Guest lectures, seminars, academic talks',
  ),
  EventCategory(
    id: 6,
    name: 'Networking',
    slug: 'networking',
    icon: 'people',
    color: '#B794F4',
    description: 'Meetups, networking sessions',
  ),
  EventCategory(
    id: 7,
    name: 'Startup / Business',
    slug: 'startup-business',
    icon: 'business',
    color: '#F59E0B',
    description: 'Startup pitches, entrepreneurship events',
  ),
  EventCategory(
    id: 8,
    name: 'Alumni Meet',
    slug: 'alumni-meet',
    icon: 'groups',
    color: '#6D28D9',
    description: 'Alumni reunions and meetups',
  ),
  EventCategory(
    id: 9,
    name: 'Career Fair',
    slug: 'career-fair',
    icon: 'work',
    color: '#0F766E',
    description: 'Placement drives, job fairs',
  ),
  EventCategory(
    id: 10,
    name: 'Other',
    slug: 'other',
    icon: 'event',
    color: '#6B7280',
    description: 'Miscellaneous events',
  ),
];
