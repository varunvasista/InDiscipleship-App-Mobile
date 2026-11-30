import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import '../../providers/mentor_providers.dart';
import '../../domain/models/mentor_profile_model.dart';
import '../../../community/presentation/theme/community_colors.dart';
import '../../../profile/providers/profile_providers.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';

class UpdateMentorProfileScreen extends ConsumerStatefulWidget {
  const UpdateMentorProfileScreen({super.key});

  @override
  ConsumerState<UpdateMentorProfileScreen> createState() =>
      _UpdateMentorProfileScreenState();
}

class _UpdateMentorProfileScreenState
    extends ConsumerState<UpdateMentorProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _experienceController = TextEditingController();
  final _aboutController = TextEditingController();
  final _titleController = TextEditingController();

  bool _isLoading = false;
  String _username = '';
  String _selectedRegion = 'North America';
  String _selectedCountry = 'United States';

  final List<String> _selectedLanguages = [];
  final List<String> _dailyAvailableTimings = [];
  final List<String> _regionOptions = [
    'North America',
    'South America',
    'Europe',
    'Africa',
    'Asia',
    'Oceania',
    'Middle East',
    'Other',
  ];

  final Map<String, List<String>> _regionToCountries = {
    'North America': ['United States', 'Canada', 'Mexico', 'Other'],
    'South America': ['Brazil', 'Argentina', 'Colombia', 'Other'],
    'Europe': ['United Kingdom', 'Germany', 'France', 'Italy', 'Other'],
    'Africa': ['Nigeria', 'South Africa', 'Kenya', 'Egypt', 'Other'],
    'Asia': ['India', 'China', 'Japan', 'South Korea', 'Philippines', 'Other'],
    'Oceania': ['Australia', 'New Zealand', 'Other'],
    'Middle East': ['United Arab Emirates', 'Saudi Arabia', 'Israel', 'Other'],
    'Other': ['Other'],
  };

  List<String> get _currentCountryOptions {
    final list = _regionToCountries[_selectedRegion] ?? ['Other'];
    if (!list.contains(_selectedCountry)) {
      // Temporarily allow the current country to be displayed if it was saved previously
      return [...list, _selectedCountry];
    }
    return list;
  }

  final List<String> _languageOptions = [
    'English',
    'Telugu',
    'Hindi',
    'Spanish',
    'French',
    'Greek',
    'Japanese',
  ];

  final List<String> _timeSlotOptions = [
    '12:00 AM - 4:00 AM',
    '4:00 AM - 8:00 AM',
    '8:00 AM - 12:00 PM',
    '12:00 PM - 4:00 PM',
    '4:00 PM - 8:00 PM',
    '8:00 PM - 12:00 AM',
  ];

  @override
  void initState() {
    super.initState();
    _loadCurrentProfile();
  }

  Future<void> _loadCurrentProfile() async {
    final prefs = ref.read(sharedPreferencesProvider);
    _username = prefs.getString('current_username') ?? '';

    if (_username.isNotEmpty) {
      // Load user profile for Name
      final userProfile = await ref
          .read(profileRepositoryProvider)
          .getUserProfile(_username.toLowerCase());
      setState(() {
        _nameController.text = userProfile.fullName;
      });

      // Load mentor profile
      final mentorProfile = await ref
          .read(mentorRepositoryProvider)
          .getMentorProfile(_username.toLowerCase());
      if (mentorProfile != null) {
        setState(() {
          _titleController.text =
              mentorProfile.title.isEmpty ? 'Mentor' : mentorProfile.title;
          _experienceController.text =
              mentorProfile.yearsOfExperience.toString();
          _aboutController.text = mentorProfile.aboutYourself;
          _selectedRegion = mentorProfile.region.isEmpty
              ? 'North America'
              : mentorProfile.region;
          _selectedCountry = mentorProfile.country.isEmpty
              ? 'United States'
              : mentorProfile.country;
          _selectedLanguages.clear();
          _selectedLanguages.addAll(mentorProfile.languages);
          _dailyAvailableTimings.clear();
          _dailyAvailableTimings.addAll(mentorProfile.dailyAvailableTimings);
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _titleController.dispose();
    _experienceController.dispose();
    _aboutController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedLanguages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.errorSelectLanguage),
        ),
      );
      return;
    }

    if (_dailyAvailableTimings.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.errorAddTiming)),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      if (_username.isNotEmpty) {
        // Save name to user profile
        await ref.read(profileRepositoryProvider).updateFullName(
              _username.toLowerCase(),
              _nameController.text.trim(),
            );

        // Save mentor profile
        final mentorProfile = MentorProfileModel(
          title: _titleController.text.trim(),
          languages: _selectedLanguages,
          yearsOfExperience:
              int.tryParse(_experienceController.text.trim()) ?? 0,
          aboutYourself: _aboutController.text.trim(),
          region: _selectedRegion,
          country: _selectedCountry,
          dailyAvailableTimings: _dailyAvailableTimings,
        );

        await ref
            .read(mentorRepositoryProvider)
            .updateMentorProfile(_username.toLowerCase(), mentorProfile);

        await FirebaseFirestore.instance
            .collection('users')
            .doc(_username.toLowerCase())
            .update({
          'mentorProfileCompleted': true,
          'mentorAvailable': true,
          'updatedAt': FieldValue.serverTimestamp(),
        });

        ref.invalidate(mentorProfileProvider);
        ref.invalidate(profileProvider);

        if (mounted) {
          final localization = AppLocalizations.of(context)!;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(localization.mentorProfileUpdated)),
          );
          context.go('/mentor-home');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.errorGeneric(e.toString()),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: Text(
          localization.updateMentorProfileTitle,
          style: GoogleFonts.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabel(localization.fullName, theme),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  decoration: _inputDecoration(theme),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? localization.enterFullName
                      : null,
                ),
                const SizedBox(height: 24),
                _buildLabel(localization.mentorTitleLabel, theme),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  decoration: _inputDecoration(theme),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Required'
                      : null,
                ),
                const SizedBox(height: 24),
                _buildLabel(localization.languagesLabel, theme),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8.0,
                  runSpacing: 4.0,
                  children: _languageOptions.map((lang) {
                    final isSelected = _selectedLanguages.contains(lang);
                    return FilterChip(
                      label: Text(lang),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedLanguages.add(lang);
                          } else {
                            _selectedLanguages.remove(lang);
                          }
                        });
                      },
                      selectedColor: CommunityColors.primaryGold.withValues(
                        alpha: 0.3,
                      ),
                      checkmarkColor: CommunityColors.darkNavy,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                _buildLabel(localization.yearsOfExperienceLabel, theme),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _experienceController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: _inputDecoration(theme),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Required';
                    }
                    if (int.tryParse(value) == null || int.parse(value) < 0) {
                      return 'Enter a valid positive number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                _buildLabel(localization.aboutYourselfLabel, theme),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _aboutController,
                  maxLines: 5,
                  maxLength: 500,
                  decoration: _inputDecoration(
                    theme,
                  ).copyWith(hintText: localization.aboutYourselfHint),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                _buildLabel(localization.regionLabel, theme),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _regionOptions.contains(_selectedRegion)
                      ? _selectedRegion
                      : 'North America',
                  decoration: _inputDecoration(theme),
                  items: _regionOptions.map((region) {
                    return DropdownMenuItem(value: region, child: Text(region));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedRegion = val;
                        final newCountries =
                            _regionToCountries[_selectedRegion] ?? ['Other'];
                        if (!newCountries.contains(_selectedCountry)) {
                          _selectedCountry = newCountries.first;
                        }
                      });
                    }
                  },
                ),
                const SizedBox(height: 24),
                _buildLabel(localization.countryLabel, theme),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCountry,
                  decoration: _inputDecoration(theme),
                  items: _currentCountryOptions.map((country) {
                    return DropdownMenuItem(
                      value: country,
                      child: Text(country),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedCountry = val);
                  },
                ),
                const SizedBox(height: 24),
                _buildLabel(localization.dailyAvailableTimingsLabel, theme),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8.0,
                  runSpacing: 4.0,
                  children: _timeSlotOptions.map((slot) {
                    final isSelected = _dailyAvailableTimings.contains(slot);
                    return FilterChip(
                      label: Text(slot),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _dailyAvailableTimings.add(slot);
                          } else {
                            _dailyAvailableTimings.remove(slot);
                          }
                        });
                      },
                      selectedColor: CommunityColors.primaryGold.withValues(
                        alpha: 0.3,
                      ),
                      checkmarkColor: CommunityColors.darkNavy,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 48),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CommunityColors.primaryGold,
                      foregroundColor: CommunityColors.darkNavy,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: CommunityColors.darkNavy,
                            ),
                          )
                        : Text(
                            localization.saveChanges,
                            style: GoogleFonts.manrope(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => context.pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.onSurfaceVariant,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      localization.cancel,
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text, ThemeData theme) {
    return Text(
      text.toUpperCase(),
      style: GoogleFonts.manrope(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: theme.colorScheme.onSurfaceVariant,
        letterSpacing: 1.0,
      ),
    );
  }

  InputDecoration _inputDecoration(ThemeData theme) {
    return InputDecoration(
      filled: true,
      fillColor: theme.colorScheme.surfaceContainerHighest.withValues(
        alpha: 0.3,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: CommunityColors.primaryGold, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: theme.colorScheme.error),
      ),
    );
  }
}
