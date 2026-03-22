import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../core/models/user.dart';

class SearchResultCard extends StatelessWidget {
  final User user;

  const SearchResultCard({super.key, required this.user});

  String get _initials {
    final first = user.firstName.isNotEmpty ? user.firstName[0] : '';
    final last = user.lastName.isNotEmpty ? user.lastName[0] : '';
    return '$first$last'.toUpperCase();
  }

  String get _yearInfo {
    final year = 'Выпуск ${user.graduationYear}';
    if (user.classLetter != null && user.classLetter!.isNotEmpty) {
      return '$year, класс ${user.classLetter}';
    }
    return year;
  }

  String? get _locationInfo {
    final parts = <String>[];
    if (user.currentCity != null && user.currentCity!.isNotEmpty) {
      parts.add(user.currentCity!);
    }
    if (user.currentCountry != null && user.currentCountry!.isNotEmpty) {
      parts.add(user.currentCountry!);
    }
    return parts.isNotEmpty ? parts.join(', ') : null;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.black.withValues(alpha: 0.04)),
      ),
      color: Colors.white,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/profile/${user.id}'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: NisColors.primaryLight,
                backgroundImage: user.avatarUrl != null
                    ? NetworkImage(user.avatarUrl!)
                    : null,
                child: user.avatarUrl == null
                    ? Text(
                        _initials,
                        style: const TextStyle(
                          color: NisColors.primaryDark,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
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
                      '${user.firstName} ${user.lastName}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: NisColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _yearInfo,
                      style: const TextStyle(
                        fontSize: 13,
                        color: NisColors.textSecondary,
                      ),
                    ),
                    if (_locationInfo != null) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: NisColors.textSecondary,
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              _locationInfo!,
                              style: const TextStyle(
                                fontSize: 13,
                                color: NisColors.textSecondary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: NisColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
