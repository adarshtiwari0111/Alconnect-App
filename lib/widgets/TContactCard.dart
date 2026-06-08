import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

import '../models/ChatModel.dart';

class TContactCard extends StatelessWidget {
  const TContactCard(this.contact, {super.key});
  final ChatModel contact;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Image.asset(
            "assets/images/profile_1.jpeg",
            height: 60,
          ),
        ),
        const SizedBox(
          width: 15,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                contact.name!,
                style: AppTextStyles.textTheme.titleMedium?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                contact.status!,
                style: AppTextStyles.postMeta.copyWith(fontSize: 16),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              )
            ],
          ),
        ),
      ],
    );
  }
}
