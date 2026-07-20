import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../domain/models/user_model.dart';
import '../../../providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Top header shown on the Home screen.
/// Displays: App logo, User XP badge, and Streak counter.
class HeaderWidget extends ConsumerWidget {
  const HeaderWidget({super.key, required this.user});

  final UserModel? user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = user?.streakCount ?? 0;
    final xp = user?.totalXp ?? 0;

    return Row(
      children: [
        // ── App Brand ──────────────────────────────────────────
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.translate_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              AppStrings.appName,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.primary,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),

        const Spacer(),

        // ── XP Badge ─────────────────────────────────────────
        _StatBadge(
          label: AppDateUtils.formatXp(xp),
          icon: Icons.star_rounded,
          gradient: AppColors.accentGradient,
          iconColor: AppColors.xpGold,
        ).animate(onPlay: (c) => c.repeat(reverse: true))
            .shimmer(duration: 3.seconds, delay: 2.seconds),

        const SizedBox(width: 8),

        // ── Streak Badge ──────────────────────────────────────
        _StatBadge(
          label: AppDateUtils.formatStreak(streak),
          icon: Icons.local_fire_department_rounded,
          gradient: AppColors.streakGradient,
          iconColor: AppColors.streakFire,
        ),
      ],
    );
  }
}

// ─── Stat Badge ───────────────────────────────────────────────────

class _StatBadge extends StatelessWidget {
  const _StatBadge({
    required this.label,
    required this.icon,
    required this.gradient,
    required this.iconColor,
  });

  final String label;
  final IconData icon;
  final LinearGradient gradient;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient.colors
              .map((c) => c.withOpacity(0.15))
              .toList(),
          begin: gradient.begin,
          end: gradient.end,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: gradient.colors.first.withOpacity(0.4),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
