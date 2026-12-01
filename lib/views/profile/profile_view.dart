import 'package:material_ui/material_ui.dart';
import 'package:uts_mola/core/theme/app_colors.dart';
import 'package:uts_mola/core/theme/app_radius.dart';
import 'package:uts_mola/core/theme/app_spacing.dart';
import 'package:uts_mola/core/theme/app_typography.dart';
import 'package:uts_mola/core/widgets/app_button.dart';
import 'package:uts_mola/core/widgets/app_text_field.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final _formKey = GlobalKey<FormState>();

  // Data Masih Dummy 
  String _name = 'M. Surya Gymnastyar';
  String _email = '2417051011@students.unila.ac.id';
  final String _role = 'Admin'; 

  bool _isEditing = false;

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: _name);
    _emailController = TextEditingController(text: _email);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String get _initialName {
    final trimmed = _name.trim();
    return trimmed.isNotEmpty ? trimmed[0].toUpperCase() : '?';
  }

  void _handleChangeAvatar() {
    // Mengganti Avatar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fitur ganti foto profil akan dihubungkan ke API'),
      ),
    );
  }

  void _handleSaveProfile() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _name = _nameController.text.trim();
      _email = _emailController.text.trim();
      _isEditing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profil berhasil diperbarui'),
      ),
    );
  }

  void _handleCancelEdit() {
    FocusScope.of(context).unfocus();
    setState(() {
      _nameController.text = _name;
      _emailController.text = _email;
      _isEditing = false;
    });
  }

  Future<void> _handleLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Keluar dari Akun?', style: AppTypography.subtitle),
        content: Text(
          'Anda perlu login kembali untuk mengakses aplikasi.',
          style: AppTypography.body.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (shouldLogout != true || !mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Berhasil logout')),
    );

    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = _role.toLowerCase() == 'admin';

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // HEADER
                  Container(
                    padding: AppSpacing.cardPadding,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.radiusLg,
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            CircleAvatar(
                              radius: 40,
                              backgroundColor: AppColors.primarySoft,
                              child: Text(
                                _initialName,
                                style: AppTypography.heading1.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: _handleChangeAvatar,
                              borderRadius: AppRadius.radiusXl,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.surface,
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.camera_alt_outlined,
                                  size: 16,
                                  color: AppColors.textOnPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          _name,
                          style: AppTypography.heading2,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          _email,
                          style: AppTypography.caption,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.sm),

                        // Badge Role
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xxs,
                          ),
                          decoration: BoxDecoration(
                            color: isAdmin
                                ? AppColors.primarySoft
                                : AppColors.successSoft,
                            borderRadius: AppRadius.radiusXl,
                          ),
                          child: Text(
                            _role,
                            style: AppTypography.caption.copyWith(
                              color: isAdmin
                                  ? AppColors.primaryDark
                                  : AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // DETAIL & EDIT PROFIL
                  Container(
                    padding: AppSpacing.cardPadding,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.radiusLg,
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Informasi Akun', style: AppTypography.subtitle),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            label: 'Nama Lengkap',
                            controller: _nameController,
                            hintText: 'Masukkan nama lengkap',
                            prefixIcon: Icons.person_outline,
                            enabled: _isEditing,
                            textInputAction: TextInputAction.next,
                            validator: (value) {
                              final trimmed = value?.trim() ?? '';
                              if (trimmed.isEmpty || trimmed.length < 3) {
                                return 'Nama lengkap minimal 3 karakter';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            label: 'Email',
                            controller: _emailController,
                            hintText: 'nama@email.com',
                            prefixIcon: Icons.email_outlined,
                            enabled: _isEditing,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.done,
                            validator: (value) {
                              final trimmed = value?.trim() ?? '';
                              if (trimmed.isEmpty) {
                                return 'Email wajib diisi';
                              }
                              if (!_emailPattern.hasMatch(trimmed)) {
                                return 'Format email tidak valid';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          if (!_isEditing)
                            AppButton(
                              label: 'Edit Profil',
                              variant: AppButtonVariant.secondary,
                              icon: Icons.edit_outlined,
                              onPressed: () {
                                setState(() => _isEditing = true);
                              },
                            )
                          else
                            Column(
                              children: [
                                AppButton(
                                  label: 'Simpan Perubahan',
                                  icon: Icons.check,
                                  onPressed: _handleSaveProfile,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                AppButton(
                                  label: 'Batal',
                                  variant: AppButtonVariant.secondary,
                                  onPressed: _handleCancelEdit,
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // LOGOUT
                  AppButton(
                    label: 'Keluar',
                    variant: AppButtonVariant.secondary,
                    icon: Icons.logout,
                    onPressed: _handleLogout,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}