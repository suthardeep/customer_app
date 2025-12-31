import 'package:aavak_egs/theme/app_colors.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class ReviewCard extends StatelessWidget {
  final String name;
  final int rating;
  final String date;
  final String title;
  final String body;
  final String? imageUrl;

  const ReviewCard({
    super.key,
    required this.name,
    required this.rating,
    required this.date,
    required this.title,
    required this.body,
    this.imageUrl,
  });

  DateTime? _tryParseDate(String s) {
    try {
      return DateTime.parse(s);
    } catch (_) {
      return null;
    }
  }

  String _formatDate(String s) {
    final dt = _tryParseDate(s);
    if (dt == null) return s;
    const months = [
      'jan',
      'feb',
      'mar',
      'apr',
      'may',
      'jun',
      'jul',
      'aug',
      'sep',
      'oct',
      'nov',
      'dec',
    ];
    final m = months[dt.month - 1];
    return '${dt.day} $m ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final displayedDate = 'Reviewed on ${_formatDate(date)}';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: Colors.grey.shade200,
                child: Text(
                  name.isNotEmpty ? name[0] : '?',
                  style: const TextStyle(color: Colors.black),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text(
                          displayedDate,
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: List.generate(
                        5,
                        (i) => Icon(
                          i < rating ? Icons.star : Icons.star_border,
                          color: AppColors.accent,
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // media preview (above title)
          if (imageUrl != null && imageUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: imageUrl!,
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  height: 120,
                  color: AppColors.lightBackground,
                  child: const Center(
                    child: Icon(Icons.image, color: AppColors.lightTextSecondary),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  height: 120,
                  color: AppColors.lightBackground,
                  child: const Center(
                    child: Icon(Icons.broken_image, color: AppColors.lightTextSecondary),
                  ),
                ),
              ),
            )
          else
            Container(
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: AppColors.lightBackground,
              ),
              child: const Center(child: Icon(Icons.image, color: Colors.grey, size: 40)),
            ),

          const SizedBox(height: 12),
          Text('Title: $title', style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(body, style: TextStyle(color: Colors.grey[800], height: 1.4)),
          const SizedBox(height: 12),

          // actions (like / dislike)
          Row(
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.thumb_up_off_alt, size: 20),
                color: Colors.grey[600],
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.thumb_down_off_alt, size: 20),
                color: Colors.grey[600],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
