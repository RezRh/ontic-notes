import 'package:flutter/material.dart';
import 'dart:ui';
import 'glass_button.dart';
import '../theme.dart';
import 'avatar_stack.dart';

/// Hero Card (Vibrant Orange)
/// Featured workflow/project card with checklist preview.
class HeroCard extends StatelessWidget {
  const HeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.liquidGlassDecoration(
        radius: AppTheme.radiusMedium,
        color: AppTheme.vibrantOrange.withOpacity(0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Workflow Project Concept',
                style: AppTheme.headingSmall(color: AppTheme.white),
              ),
              GlassIconButton(
                icon: Icons.more_horiz,
                color: Colors.transparent,
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    builder: (context) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 32,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.pureBlack.withOpacity(0.7),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(32),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(32),
                        ),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildGlassAction(
                                context,
                                Icons.edit_outlined,
                                'Edit Project',
                                () {
                                  Navigator.pop(context);
                                  // TODO: Implement edit
                                },
                              ),
                              const SizedBox(height: 12),
                              _buildGlassAction(
                                context,
                                Icons.delete_outline,
                                'Delete Project',
                                () {
                                  Navigator.pop(context);
                                  // TODO: Implement delete
                                },
                                isDestructive: true,
                              ),
                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Avatar Stack + Count
          Row(
            children: [
              const AvatarStack(count: 3, size: 28),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                ),
                child: Text(
                  '+5',
                  style: AppTheme.caption(color: AppTheme.white),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Checklist Pills
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildChecklistPill('Meet-20-Jul', true),
                _buildChecklistPill('Workflow', false),
                _buildChecklistPill('Figma', false),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Footer Row: Date + Pin
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sat, 25 Mar 23',
                style: AppTheme.caption(color: AppTheme.white.withOpacity(0.8)),
              ),
              const Icon(Icons.push_pin, color: AppTheme.white, size: 18),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistPill(String label, bool isChecked) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: AppTheme.liquidGlassDecoration(
        radius: AppTheme.radiusPill,
        color: AppTheme.white.withOpacity(0.1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isChecked ? AppTheme.white : Colors.transparent,
              border: Border.all(color: AppTheme.white, width: 2),
            ),
            child: isChecked
                ? const Icon(
                    Icons.check,
                    size: 14,
                    color: AppTheme.vibrantOrange,
                  )
                : null,
          ),
          const SizedBox(width: 8),
          Text(label, style: AppTheme.caption(color: AppTheme.white)),
        ],
      ),
    );
  }

  Widget _buildGlassAction(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: AppTheme.liquidGlassDecoration(radius: 20),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDestructive ? Colors.redAccent : AppTheme.white,
              size: 24,
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: AppTheme.bodyLarge(
                color: isDestructive ? Colors.redAccent : AppTheme.white,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.chevron_right,
              color: AppTheme.white.withOpacity(0.3),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
