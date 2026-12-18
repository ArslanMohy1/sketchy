import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'settings_controller.dart';
import '../../core/theme/theme_service.dart';
import '../../core/theme/app_theme.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── Inline App Bar ───────────────────────────────────
            SliverToBoxAdapter(child: _buildAppBar()),

            // ── Profile Card ──────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: _buildProfileCard(context),
              ),
            ),

            // ── Appearance Section ────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                child: _buildAppearanceSection(),
              ),
            ),

            // ── Account & Legal Section ───────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                child: _buildLegalSection(),
              ),
            ),

            // ── Version tag ───────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                // FIX: Safe area bottom padding adapts to system gesture bar height
                padding: EdgeInsets.only(
                  top: 32,
                  bottom: MediaQuery.of(context).viewPadding.bottom + 100,
                ),
                child: Center(
                  child: Text(
                    'SKETCHY v2.4.0 — BUILD 882',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                      color: AppColors.onSurfaceVariant.withValues(alpha: 0.35),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── App Bar ────────────────────────────────────────────────────────────────

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Obx(() {
            final theme = ThemeService.to.currentTheme.value;
            return Text(
              'Sketchy',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryOnDark,
                letterSpacing: -0.5,
                shadows: [
                  Shadow(
                    color: theme.primaryColor.withValues(alpha: 0.4),
                    blurRadius: 14,
                  ),
                ],
              ),
            );
          }),
          Obx(() {
            final theme = ThemeService.to.currentTheme.value;
            return Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                ),
                color: AppColors.surfaceContainerHighest,
                boxShadow: [
                  BoxShadow(
                    color: theme.primaryColor.withValues(alpha: 0.15),
                    blurRadius: 12,
                  ),
                ],
                image: controller.profileImagePath.value.isNotEmpty
                    ? DecorationImage(
                        image: FileImage(File(controller.profileImagePath.value)),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: controller.profileImagePath.value.isEmpty
                  ? const Icon(Icons.person_rounded, color: Colors.white54, size: 20)
                  : null,
            );
          }),
        ],
      ),
    );
  }

  // ── Profile card ───────────────────────────────────────────────────────────

  Widget _buildProfileCard(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.glassBg,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Row(
            children: [
              // Avatar
              GestureDetector(
                onTap: controller.pickProfileImage,
                child: Obx(() {
                  final theme = ThemeService.to.currentTheme.value;
                  return Stack(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: theme.primaryColor.withValues(alpha: 0.6),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: theme.primaryColor.withValues(alpha: 0.25),
                              blurRadius: 16,
                            ),
                          ],
                          color: AppColors.surfaceContainerHighest,
                          image: controller.profileImagePath.value.isNotEmpty
                              ? DecorationImage(
                                  image: FileImage(File(controller.profileImagePath.value)),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: controller.profileImagePath.value.isEmpty
                            ? const Icon(Icons.person_rounded, size: 36, color: Colors.white54)
                            : null,
                      ),
                      // Edit badge
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: theme.primaryColor,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.surfaceDim,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.edit_rounded,
                            size: 11,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ),
              const SizedBox(width: 16),
              // Name + email
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Artist',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'artist@sketchy.art',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              // Pro badge
              Obx(() {
                final theme = ThemeService.to.currentTheme.value;
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: theme.primaryColor,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: theme.primaryColor.withValues(alpha: 0.4),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: Text(
                    'Pro',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                      letterSpacing: 0.5,
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  // ── Appearance / Theme section ─────────────────────────────────────────────

  Widget _buildAppearanceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Appearance',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
            ),
            GestureDetector(
              onTap: () => ThemeService.to.setTheme(ThemeService.themes[0]),
              child: Text(
                'Reset',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: AppColors.primaryOnDark,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Horizontal scrollable theme swatches
        SizedBox(
          height: 148,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: ThemeService.themes.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final themeOption = ThemeService.themes[index];
              return Obx(() {
                final isSelected =
                    ThemeService.to.currentTheme.value == themeOption;
                return GestureDetector(
                  onTap: () => ThemeService.to.setTheme(themeOption),
                  child: _ThemeSwatchCard(
                    theme: themeOption,
                    isSelected: isSelected,
                  ),
                );
              });
            },
          ),
        ),
      ],
    );
  }

  // ── Legal / Account section ────────────────────────────────────────────────

  Widget _buildLegalSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Account & Legal',
          style: GoogleFonts.spaceGrotesk(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.glassBg,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: Column(
                children: [
                  _LegalRow(
                    icon: Icons.lock_outline_rounded,
                    title: 'Privacy Policy',
                    subtitle: 'Manage your data and visibility',
                    onTap: controller.showPrivacyPolicy,
                    isFirst: true,
                  ),
                  _divider(),
                  _LegalRow(
                    icon: Icons.description_outlined,
                    title: 'Terms & Conditions',
                    subtitle: 'Our service agreement and rules',
                    onTap: controller.showTermsAndConditions,
                  ),
                  _divider(),
                  _LegalRow(
                    icon: Icons.cloud_sync_outlined,
                    title: 'Cloud Storage',
                    subtitle: '12.4 GB of 50 GB used',
                    onTap: () {},
                  ),
                  _divider(),
                  _LegalRow(
                    icon: Icons.logout_rounded,
                    title: 'Sign Out',
                    subtitle: 'Logout from this device',
                    onTap: () {},
                    isDanger: true,
                    isLast: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _divider() => Container(
        height: 1,
        color: Colors.white.withValues(alpha: 0.05),
      );
}

// ── Theme swatch card ──────────────────────────────────────────────────────

class _ThemeSwatchCard extends StatelessWidget {
  final CustomTheme theme;
  final bool isSelected;

  const _ThemeSwatchCard({required this.theme, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 132,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppColors.glassBg,
        border: isSelected
            ? Border.all(
                color: theme.primaryColor.withValues(alpha: 0.6),
                width: 1.5,
              )
            : Border.all(color: AppColors.glassBorder, width: 1),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: theme.primaryColor.withValues(alpha: 0.2),
                  blurRadius: 16,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Color stripe swatch
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    height: 64,
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(color: theme.primaryColor),
                        ),
                        Expanded(
                          child: Container(color: theme.secondaryColor),
                        ),
                        Expanded(
                          child: Container(color: theme.backgroundColor),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  theme.name.toUpperCase(),
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: isSelected ? theme.primaryColor : AppColors.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  isSelected ? 'Active Theme' : 'Tap to apply',
                  style: GoogleFonts.inter(
                    fontSize: 9,
                    color: AppColors.onSurfaceVariant,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Legal row ──────────────────────────────────────────────────────────────

class _LegalRow extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDanger;
  final bool isFirst;
  final bool isLast;

  const _LegalRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDanger = false,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  State<_LegalRow> createState() => _LegalRowState();
}

class _LegalRowState extends State<_LegalRow> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final textColor = widget.isDanger ? AppColors.error : AppColors.onSurface;
    final iconColor =
        widget.isDanger ? AppColors.error : AppColors.onSurfaceVariant;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        color: _pressed
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            // Icon box
            Obx(() {
              final theme = ThemeService.to.currentTheme.value;
              return Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: widget.isDanger
                      ? AppColors.error.withValues(alpha: 0.1)
                      : Colors.white.withValues(alpha: 0.05),
                ),
                child: Icon(
                  widget.icon,
                  size: 20,
                  color: widget.isDanger ? AppColors.error : theme.primaryColor.withValues(alpha: 0.7),
                ),
              );
            }),
            const SizedBox(width: 16),
            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: widget.isDanger
                          ? AppColors.error.withValues(alpha: 0.6)
                          : AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: iconColor.withValues(alpha: 0.5),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
