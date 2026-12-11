import 'package:flutter/material.dart';

import '../services/favorites_service.dart';
import '../state/favorites_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/app_feedback.dart';
import '../utils/app_strings.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController =
      TextEditingController(text: 'Mohamed Emad');
  final TextEditingController _emailController =
      TextEditingController(text: 'mohamed@example.com');
  final TextEditingController _phoneController =
      TextEditingController(text: '01000000000');

  String _savedName = 'Mohamed Emad';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final String text = (value ?? '').trim();
    if (text.length < 3) {
      return AppStrings.profileValidationName;
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final String text = (value ?? '').trim();
    final RegExp pattern = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
    if (!pattern.hasMatch(text)) {
      return AppStrings.profileValidationEmail;
    }
    return null;
  }

  String? _validatePhone(String? value) {
    final String text = (value ?? '').trim();
    final RegExp pattern = RegExp(r'^\+?\d{10,15}$');
    if (!pattern.hasMatch(text)) {
      return AppStrings.profileValidationPhone;
    }
    return null;
  }

  void _saveProfile() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _savedName = _nameController.text.trim();
    });
    AppFeedback.showSnackBar(
      context,
      AppStrings.profileSaved,
      icon: Icons.check_circle_rounded,
      background: AppColors.success,
    );
  }

  void _showAboutDialog() {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(AppStrings.profileAboutTitle),
          content: const Text(AppStrings.profileAboutMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(AppStrings.close),
            ),
          ],
        );
      },
    );
  }

  void _showExitDialog() {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(AppStrings.profileExitTitle),
          content: const Text(AppStrings.profileExitMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(AppStrings.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                AppFeedback.showSnackBar(
                  context,
                  AppStrings.profileExitMessage,
                  icon: Icons.info_outline_rounded,
                );
              },
              child: const Text(AppStrings.profileExit),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final FavoritesService favorites = FavoritesScope.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: <Widget>[
        Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.divider),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: <Widget>[
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    size: 34,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        _savedName,
                        style: textTheme.titleLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppStrings.profileHeaderSubtitle,
                        style: textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Expanded(
              child: _StatTile(
                icon: Icons.favorite_rounded,
                color: AppColors.danger,
                value: '${favorites.count}',
                label: AppStrings.profileStatsFavorites,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: _StatTile(
                icon: Icons.star_rounded,
                color: AppColors.star,
                value: '4.8',
                label: AppStrings.profileStatsRating,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: _StatTile(
                icon: Icons.local_shipping_rounded,
                color: AppColors.success,
                value: '12',
                label: AppStrings.profileStatsOrders,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.divider),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    AppStrings.profileEditTitle,
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: _validateName,
                    decoration: AppTheme.inputDecoration(
                      label: AppStrings.profileNameLabel,
                      icon: Icons.person_outline_rounded,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: _validateEmail,
                    textDirection: TextDirection.ltr,
                    decoration: AppTheme.inputDecoration(
                      label: AppStrings.profileEmailLabel,
                      icon: Icons.mail_outline_rounded,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: _validatePhone,
                    textDirection: TextDirection.ltr,
                    onFieldSubmitted: (_) => _saveProfile(),
                    decoration: AppTheme.inputDecoration(
                      label: AppStrings.profilePhoneLabel,
                      icon: Icons.phone_outlined,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _saveProfile,
                    icon: const Icon(Icons.save_rounded, size: 20),
                    label: const Text(AppStrings.profileSaveButton),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          color: AppColors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.divider),
          ),
          child: Column(
            children: <Widget>[
              ListTile(
                leading: const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.primary,
                ),
                title: const Text(AppStrings.profileAboutTitle),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textSecondary,
                ),
                onTap: _showAboutDialog,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.danger,
                ),
                title: const Text(
                  AppStrings.profileExit,
                  style: TextStyle(color: AppColors.danger),
                ),
                onTap: _showExitDialog,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          '${AppStrings.appVersion} - ${AppStrings.appFooter}',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 6),
          Text(
            value,
            style: textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
