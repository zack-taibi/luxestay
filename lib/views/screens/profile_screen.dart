import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../controllers/booking_controller.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_constants.dart';
import '../../utils/helpers.dart';
import '../../utils/validators.dart';

/// ProfileScreen — User info, stats, settings navigation list, and edit mode
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  Map<String, int> _stats = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    final auth = context.read<AuthController>();
    final user = auth.currentUser;
    if (user == null) return;

    context.read<ProfileController>().loadUser(user);
    _nameController.text = user.name;
    _phoneController.text = user.phone;

    final stats = await context.read<BookingController>().getStats(user.id!);
    if (mounted) setState(() => _stats = stats);
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    final profile = context.read<ProfileController>();
    final auth = context.read<AuthController>();
    final success = await profile.updateProfile(
      name: _nameController.text,
      phone: _phoneController.text,
    );
    if (!mounted) return;
    if (success) {
      await auth.updateProfile(
        name: _nameController.text,
        phone: _phoneController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully! ✓')),
      );
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceContainerHigh,
        title: const Text('Sign Out?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to sign out of StayEase?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.outline)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.secondaryContainer,
              foregroundColor: AppTheme.secondary,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (confirmed == true) {
      await context.read<AuthController>().logout();
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(AppConstants.routeAuth);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background.withOpacity(0.8),
        elevation: 0,
        automaticallyImplyLeading: canPop,
        leading: canPop
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: AppTheme.primary, size: 20),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
        title: const Text(
          'Profile',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
            letterSpacing: -0.01 * 28,
          ),
        ),
        actions: [
          Consumer<ProfileController>(
            builder: (context, profile, _) {
              if (profile.isEditing) {
                return Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: AppTheme.secondary),
                      onPressed: () {
                        profile.cancelEditing();
                        final user = context.read<AuthController>().currentUser;
                        if (user != null) {
                          _nameController.text = user.name;
                          _phoneController.text = user.phone;
                        }
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.check, color: AppTheme.success),
                      onPressed: _saveProfile,
                    ),
                    const SizedBox(width: 8),
                  ],
                );
              }
              return IconButton(
                icon: const Icon(Icons.settings, color: AppTheme.primary),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Settings is coming soon!')),
                  );
                },
              );
            },
          ),
        ],
      ),
      body: Consumer<AuthController>(
        builder: (context, auth, _) {
          final user = auth.currentUser;
          if (user == null) {
            return const Center(
              child: Text(
                'Not logged in',
                style: TextStyle(color: AppTheme.onSurfaceVariant),
              ),
            );
          }
          return Consumer<ProfileController>(
            builder: (context, profile, _) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spaceMd,
                  vertical: AppTheme.spaceMd,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildAvatarSection(user, profile),
                      const SizedBox(height: AppTheme.spaceXl),
                      if (profile.isEditing) ...[
                        _buildEditForm(profile),
                      ] else ...[
                        _buildStatsSection(),
                        const SizedBox(height: AppTheme.spaceXl),
                        _buildSettingsSection(profile),
                      ],
                      const SizedBox(height: AppTheme.spaceXl),
                      _buildVersionInfo(),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // ─── Profile Header Section (Avatar + Name) ───────────────────────────────

  Widget _buildAvatarSection(dynamic user, ProfileController profile) {
    final initials = Helpers.getInitials(user.name);
    return Center(
      child: Column(
        children: [
          // Avatar with edit badge
          Stack(
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.primaryContainer.withOpacity(0.3),
                    width: 4,
                  ),
                  boxShadow: AppTheme.elevatedShadow,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9999),
                  child: Image.network(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuBPReAHL2ODF5cr5aanXNbjcLZDBMkwJRKLu7loWYCjiwPax6vZpnUoff19fMQIkSxciVu9I7kj23LSwnCTXcOiS_T75aQ6X4xmNKE-J9mRqC8L-xV1rJkEcJTfzTpjozWrMPxqm8UsR0eFSwZJfBr-5RDuHTDn2gfVIJOKMb5h6AaJzcTv0VfLsjL0HTQGCB-f8tpk_PkN6pi4lu5JDSq4Rl3_IdzySePp0ELkZfv3yjxRIuTrNuJr2lJ56SuhBCLMngr-Rocu8Ug',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        decoration: const BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                        ),
                        child: Center(
                          child: Text(
                            initials,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: AppTheme.surfaceContainer,
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () {
                    if (profile.isEditing) {
                      profile.cancelEditing();
                    } else {
                      profile.startEditing();
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.background, width: 2),
                    ),
                    child: Icon(
                      profile.isEditing ? Icons.close : Icons.edit,
                      size: 16,
                      color: AppTheme.onPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMd),
          Text(
            user.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppTheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Member since ${DateFormat('MMMM yyyy').format(user.createdAt)} • Gold Status',
            style: const TextStyle(
              fontSize: 16,
              color: AppTheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Stats Bento Grid Section ─────────────────────────────────────────────

  Widget _buildStatsSection() {
    final pastTrips = _stats['past'] ?? 0;
    return Row(
      children: [
        // Past Trips Box
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceLg),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainer.withOpacity(0.7),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(
                color: AppTheme.outlineVariant.withOpacity(0.1),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$pastTrips',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Past Trips',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppTheme.spaceMd),
        // Guest Rating Box
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceLg),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainer.withOpacity(0.7),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(
                color: AppTheme.outlineVariant.withOpacity(0.1),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  '4.9',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.gold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Guest Rating',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ─── Settings Navigation List Section ─────────────────────────────────────

  Widget _buildSettingsSection(ProfileController profile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section 1
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Text(
            'Account Settings',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppTheme.primary,
              letterSpacing: 0.05 * 14,
            ),
          ),
        ),
        const SizedBox(height: 8),
        _buildMenuButton(
          icon: Icons.person,
          iconColor: AppTheme.primary,
          iconBg: AppTheme.primaryContainer.withOpacity(0.2),
          label: 'Personal Info',
          onTap: () => profile.startEditing(),
        ),
        const SizedBox(height: 8),
        _buildMenuButton(
          icon: Icons.credit_card,
          iconColor: AppTheme.primary,
          iconBg: AppTheme.primaryContainer.withOpacity(0.2),
          label: 'Payment Methods',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Payment Methods is coming soon!')),
            );
          },
        ),
        const SizedBox(height: 8),
        _buildMenuButton(
          icon: Icons.notifications,
          iconColor: AppTheme.primary,
          iconBg: AppTheme.primaryContainer.withOpacity(0.2),
          label: 'Notifications',
          badgeText: '2 new',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Notifications is coming soon!')),
            );
          },
        ),
        const SizedBox(height: 8),
        _buildMenuButton(
          icon: Icons.lock,
          iconColor: AppTheme.primary,
          iconBg: AppTheme.primaryContainer.withOpacity(0.2),
          label: 'Security',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Security settings is coming soon!')),
            );
          },
        ),

        // Section 2
        const SizedBox(height: AppTheme.spaceLg),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Text(
            'Support & More',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppTheme.primary,
              letterSpacing: 0.05 * 14,
            ),
          ),
        ),
        const SizedBox(height: 8),
        _buildMenuButton(
          icon: Icons.help,
          iconColor: AppTheme.gold,
          iconBg: AppTheme.gold.withOpacity(0.2),
          label: 'Help & Support',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Help & Support is coming soon!')),
            );
          },
        ),
        const SizedBox(height: 8),
        _buildMenuButton(
          icon: Icons.logout,
          iconColor: AppTheme.secondary,
          iconBg: AppTheme.secondaryContainer.withOpacity(0.2),
          label: 'Logout',
          textColor: AppTheme.secondary,
          showChevron: false,
          onTap: _logout,
        ),
      ],
    );
  }

  Widget _buildMenuButton({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String label,
    required VoidCallback onTap,
    Color textColor = AppTheme.onSurface,
    String? badgeText,
    bool showChevron = true,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMd, vertical: AppTheme.spaceMd),
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainer.withOpacity(0.7),
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(
              color: AppTheme.outlineVariant.withOpacity(0.1),
            ),
          ),
          child: Row(
            children: [
              // Icon Circle wrapper
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: AppTheme.spaceMd),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: textColor,
                  ),
                ),
              ),
              if (badgeText != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryContainer,
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  ),
                  child: Text(
                    badgeText,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              if (showChevron)
                const Icon(
                  Icons.chevron_right,
                  color: AppTheme.onSurfaceVariant,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Edit Profile Form ───────────────────────────────────────────────────

  Widget _buildEditForm(ProfileController profile) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainer.withOpacity(0.7),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: AppTheme.outlineVariant.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Edit Profile Info',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.onSurface,
            ),
          ),
          const SizedBox(height: 20),
          _buildFormInputField(
            controller: _nameController,
            label: 'Full Name',
            placeholder: 'Julian Sterling',
            icon: Icons.person_outline,
            validator: Validators.validateName,
          ),
          const SizedBox(height: 16),
          _buildFormInputField(
            controller: _phoneController,
            label: 'Phone Number',
            placeholder: '+1 234 567 8900',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            validator: Validators.validatePhone,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () {
                      profile.cancelEditing();
                      final user = context.read<AuthController>().currentUser;
                      if (user != null) {
                        _nameController.text = user.name;
                        _phoneController.text = user.phone;
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTheme.outlineVariant),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: AppTheme.onSurfaceVariant),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: profile.isLoading ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryContainer,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      ),
                      padding: EdgeInsets.zero,
                      elevation: 0,
                    ),
                    child: profile.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('Save Changes'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFormInputField({
    required TextEditingController controller,
    required String label,
    required String placeholder,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppTheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          style: const TextStyle(color: AppTheme.onSurface, fontSize: 15),
          decoration: InputDecoration(
            hintText: placeholder,
            prefixIcon: Icon(icon, color: AppTheme.outline, size: 20),
            filled: true,
            fillColor: AppTheme.surfaceContainerHigh,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  // ─── Version Info ─────────────────────────────────────────────────────────

  Widget _buildVersionInfo() {
    return Center(
      child: Opacity(
        opacity: 0.5,
        child: Text(
          'StayEase App v${AppConstants.appVersion}',
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

