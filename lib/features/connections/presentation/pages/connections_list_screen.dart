import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:alconnect/models/connection/connection_models.dart';
import 'package:alconnect/models/user/user_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Full-screen list of a user's accepted connections.
class ConnectionsListScreen extends StatefulWidget {
  const ConnectionsListScreen({
    super.key,
    required this.connections,
    this.onRefresh,
  });

  final List<ConnectionUserModel> connections;
  final Future<List<ConnectionUserModel>> Function()? onRefresh;

  @override
  State<ConnectionsListScreen> createState() => _ConnectionsListScreenState();
}

class _ConnectionsListScreenState extends State<ConnectionsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  late List<ConnectionUserModel> _connections;

  @override
  void initState() {
    super.initState();
    _connections = List<ConnectionUserModel>.from(widget.connections);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ConnectionUserModel> get _filtered {
    if (_query.isEmpty) return _connections;
    final q = _query.toLowerCase();
    return _connections.where((user) {
      return user.name.toLowerCase().contains(q) ||
          user.headline.toLowerCase().contains(q) ||
          user.company.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _handleRefresh() async {
    if (widget.onRefresh == null) return;
    final updated = await widget.onRefresh!();
    if (!mounted) return;
    setState(() => _connections = updated);
  }

  void _openProfile(ConnectionUserModel user) {
    Get.toNamed(
      AppRoutes.profile,
      arguments: UserApp(
        id: user.id,
        name: user.name,
        photoURL: user.photoUrl,
        headline: user.headline,
        company: user.company,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return Scaffold(
      backgroundColor: AppColors.surfaceMuted,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        surfaceTintColor: AppColors.transparent,
        title: Text(
          'Connections (${_connections.length})',
          style: AppTextStyles.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: InputDecoration(
                prefixIcon:
                    Icon(Icons.search, color: AppColors.textSecondary),
                hintText: 'Search connections',
                hintStyle: TextStyle(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.surface,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: widget.onRefresh != null
                  ? _handleRefresh
                  : () async {},
              child: filtered.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.35,
                          child: Center(
                            child: Text(
                              _query.isEmpty
                                  ? 'No connections yet'
                                  : 'No connections match your search',
                              style: AppTextStyles.body(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        color: AppColors.border,
                      ),
                      itemBuilder: (context, index) {
                        final user = filtered[index];
                        return _ConnectionListTile(
                          user: user,
                          onTap: () => _openProfile(user),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConnectionListTile extends StatelessWidget {
  const _ConnectionListTile({
    required this.user,
    required this.onTap,
  });

  final ConnectionUserModel user;
  final VoidCallback onTap;

  bool get _hasPhoto =>
      user.photoUrl.isNotEmpty && !user.photoUrl.toLowerCase().contains('nill');

  @override
  Widget build(BuildContext context) {
    final subtitle = user.headline.isNotEmpty
        ? user.headline
        : user.company.isNotEmpty
            ? user.company
            : null;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.primarySurface,
                backgroundImage:
                    _hasPhoto ? cachedNetworkImageProvider(user.photoUrl) : null,
                child: !_hasPhoto
                    ? Text(
                        user.name.isNotEmpty
                            ? user.name[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name.isNotEmpty ? user.name : 'User',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body(
                        color: AppColors.textPrimary,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.helper(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
