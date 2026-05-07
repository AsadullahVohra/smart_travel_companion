import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/theme_provider.dart';

class AppSideDrawer extends ConsumerWidget {
  const AppSideDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    final bgColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subtextColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Drawer(
      backgroundColor: bgColor,
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(isDark, textColor, subtextColor),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _buildMenuItem(
                    context,
                    icon: Icons.home_rounded,
                    label: 'Home',
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/');
                    },
                    isDark: isDark,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.map_rounded,
                    label: 'Map',
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/map');
                    },
                    isDark: isDark,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.favorite_rounded,
                    label: 'Favorites',
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/favorites');
                    },
                    isDark: isDark,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.download_rounded,
                    label: 'Downloaded',
                    onTap: () => Navigator.pop(context),
                    isDark: isDark,
                  ),
                  Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 24),
                  _buildMenuItem(
                    context,
                    icon: Icons.settings_rounded,
                    label: 'Settings',
                    onTap: () => Navigator.pop(context),
                    isDark: isDark,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.help_outline_rounded,
                    label: 'Help & Support',
                    onTap: () => Navigator.pop(context),
                    isDark: isDark,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.info_outline_rounded,
                    label: 'About Us',
                    onTap: () => Navigator.pop(context),
                    isDark: isDark,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.dark_mode_rounded, color: subtextColor, size: 20),
                      const SizedBox(width: 10),
                      Text(
                        'Dark Mode',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                  Switch(
                    value: isDark,
                    onChanged: (_) => ref.read(themeProvider.notifier).toggle(),
                    activeColor: AppColors.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark, Color textColor, Color subtextColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: const Icon(Icons.person_rounded, size: 36, color: Colors.white),
          ),
          const SizedBox(height: 12),
          Text(
            'Travel Explorer',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          Text(
            'traveler@smarttravel.app',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.white.withOpacity(0.75),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Icon(
                icon,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                size: 22,
              ),
              const SizedBox(width: 14),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isDark ? AppColors.darkText : AppColors.lightText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
