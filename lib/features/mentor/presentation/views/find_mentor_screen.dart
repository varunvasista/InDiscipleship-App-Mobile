import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/core/widgets/app_header.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship/providers/shared_preferences_provider.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/features/user_progress/providers/user_progress_providers.dart';
import '../../domain/models/mentor_invite_model.dart';
import '../../domain/models/mentor_model.dart';
import '../../domain/utils/mentor_region_matcher.dart';
import '../../providers/mentor_providers.dart';
import '../widgets/mentor_card.dart';

class FindMentorScreen extends ConsumerStatefulWidget {
  final bool isChangingMentor;
  const FindMentorScreen({super.key, this.isChangingMentor = false});

  @override
  ConsumerState<FindMentorScreen> createState() => _FindMentorScreenState();
}

class _FindMentorScreenState extends ConsumerState<FindMentorScreen> {
  String? _selectedLanguage;
  String? _selectedRegion;
  String? _selectedTiming;
  bool _isAvailableSelected = true;
  bool _isOfflineSelected = false;

  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _searchQuery = _searchController.text;
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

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
  final List<String> _timingOptions = [
    '12:00 AM - 4:00 AM',
    '4:00 AM - 8:00 AM',
    '8:00 AM - 12:00 PM',
    '12:00 PM - 4:00 PM',
    '4:00 PM - 8:00 PM',
    '8:00 PM - 12:00 AM',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;
    final mentorsAsync = ref.watch(availableMentorsProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    final currentUsername =
        prefs.getString('current_username')?.toLowerCase() ?? '';
    final currentUserUid = FirebaseAuth.instance.currentUser?.uid;
    final languageCounts = <String, int>{};
    final List<MentorModel> mentorsForLanguageCounts =
        mentorsAsync.asData?.value ?? const <MentorModel>[];

    for (final mentor in mentorsForLanguageCounts) {
      if (!mentor.acceptingNewDisciples ||
          mentor.id == currentUserUid ||
          mentor.id.toLowerCase() == currentUsername) {
        continue;
      }

      final mentorLanguages = mentor.languageKeys
          .map((language) => language.trim())
          .where((language) => language.isNotEmpty)
          .map(_canonicalLanguageName)
          .toSet();
      for (final language in mentorLanguages) {
        languageCounts.update(
          language,
          (count) => count + 1,
          ifAbsent: () => 1,
        );
      }
    }

    final languageOptions = languageCounts.keys.toList()
      ..sort((first, second) => first.toLowerCase().compareTo(
            second.toLowerCase(),
          ));

    if (_selectedLanguage != null &&
        !languageCounts.keys.any(
          (language) =>
              language.toLowerCase() == _selectedLanguage!.toLowerCase(),
        )) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _selectedLanguage != null) {
          setState(() => _selectedLanguage = null);
        }
      });
    }

    // Safety check: Never show this screen to connected disciples
    final userProfile = ref.watch(userProfileStreamProvider).value;
    if (!widget.isChangingMentor &&
        userProfile != null &&
        (userProfile.mentorConnected == true ||
            (userProfile.mentorId != null &&
                userProfile.mentorId!.isNotEmpty) ||
            (userProfile.elijahFamilyId != null &&
                userProfile.elijahFamilyId!.isNotEmpty))) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          context.go('/dashboard');
        }
      });
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    ref.listen(currentDiscipleInvitesProvider, (previous, next) {
      if (ref.read(hasShownMentorReminderProvider)) return;

      if (next.hasValue) {
        ref.read(hasShownMentorReminderProvider.notifier).markAsShown();

        final invites = next.value!;
        final hasPending =
            invites.any((invite) => invite.status == InviteStatus.pending);
        final hasAccepted =
            invites.any((invite) => invite.status == InviteStatus.accepted);
        final isConnected =
            ref.read(userProfileStreamProvider).value?.mentorConnected == true;

        if (hasPending && !hasAccepted && !isConnected) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              context.push('/pending-mentor-request');
            }
          });
        }
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              showBackButton: true,
              showHelpIcon: true,
              onBackPressed: () {
                if (context.canPop()) context.pop();
              },
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(availableMentorsProvider);
                },
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24.0,
                    vertical: 16.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localization.findMentorTitle,
                        style: GoogleFonts.manrope(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.onSurface,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        localization.findMentorDesc,
                        style: GoogleFonts.manrope(
                          fontSize: 15,
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Search Bar
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: localization.searchMentorHint,
                          hintStyle: GoogleFonts.manrope(
                            color:
                                theme.colorScheme.onSurfaceVariant.withValues(
                              alpha: 0.7,
                            ),
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          filled: true,
                          fillColor: theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.5),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Filters
                      Wrap(
                        spacing: 8.0,
                        runSpacing: 12.0,
                        alignment: WrapAlignment.start,
                        children: [
                          _buildDropdownFilterChip(
                            context,
                            localization.filterLanguage,
                            _selectedLanguage,
                            languageOptions,
                            (val) => setState(
                              () => _selectedLanguage = val == '' ? null : val,
                            ),
                            optionCounts: languageCounts,
                          ),
                          _buildDropdownFilterChip(
                            context,
                            localization.filterRegion,
                            _selectedRegion,
                            _regionOptions,
                            (val) => setState(
                              () => _selectedRegion = val == '' ? null : val,
                            ),
                          ),
                          _buildDropdownFilterChip(
                            context,
                            localization.filterTimings,
                            _selectedTiming,
                            _timingOptions,
                            (val) => setState(
                              () => _selectedTiming = val == '' ? null : val,
                            ),
                          ),
                          _buildToggleFilterChip(
                            context,
                            localization.filterAvailable,
                            _isAvailableSelected,
                            (val) => setState(() => _isAvailableSelected = val),
                          ),
                          _buildToggleFilterChip(
                            context,
                            localization.filterOffline,
                            _isOfflineSelected,
                            (val) => setState(() => _isOfflineSelected = val),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // Mentors List
                      mentorsAsync.when(
                        loading: () => _buildShimmerLoading(context),
                        error: (error, stack) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24.0),
                          child: Center(
                            child: Column(
                              children: [
                                Text(
                                  'Failed to load mentors.',
                                  style: GoogleFonts.manrope(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: () =>
                                      ref.invalidate(availableMentorsProvider),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        ),
                        data: (allMentors) {
                          final query = _searchQuery.trim().toLowerCase();

                          final filteredMentors = allMentors.where((mentor) {
                            if (!mentor.acceptingNewDisciples) return false;
                            if (mentor.id == currentUserUid ||
                                mentor.id.toLowerCase() == currentUsername) {
                              return false;
                            }

                            // 1. Search Query filter (Name, Language, Quote/About)
                            if (query.isNotEmpty) {
                              final nameMatch =
                                  mentor.name.toLowerCase().contains(query);
                              final langMatch = mentor.languageKeys
                                  .any((l) => l.toLowerCase().contains(query));
                              final quoteMatch =
                                  mentor.quoteKey.toLowerCase().contains(query);
                              if (!nameMatch && !langMatch && !quoteMatch) {
                                return false;
                              }
                            }

                            // 2. Language filter
                            if (_selectedLanguage != null) {
                              final selectedLangLower =
                                  _selectedLanguage!.toLowerCase();
                              final langMatch = mentor.languageKeys.any(
                                  (l) => l.toLowerCase() == selectedLangLower);
                              if (!langMatch) return false;
                            }

                            // 3. Region filter
                            if (_selectedRegion != null) {
                              if (!mentorMatchesRegion(
                                mentor,
                                _selectedRegion!,
                              )) {
                                return false;
                              }
                            }

                            // 4. Timing filter

                            // 5. Availability status filter
                            final isOnline = mentor.isOnline;

                            final showOnline = _isAvailableSelected;
                            final showOffline = _isOfflineSelected;

                            if (showOnline && !showOffline) {
                              if (!isOnline) return false;
                            } else if (!showOnline && showOffline) {
                              if (isOnline) return false;
                            } else if (showOnline && showOffline) {
                              // Show both
                            } else {
                              // Neither selected, show both
                            }

                            return true;
                          }).toList();

                          filteredMentors.sort((a, b) {
                            final aOnline = a.isOnline;
                            final bOnline = b.isOnline;

                            if (aOnline && !bOnline) return -1;
                            if (!aOnline && bOnline) return 1;

                            return a.name
                                .toLowerCase()
                                .compareTo(b.name.toLowerCase());
                          });

                          if (filteredMentors.isEmpty) {
                            return Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 48.0),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.search_off_rounded,
                                      size: 64,
                                      color: theme.colorScheme.onSurfaceVariant
                                          .withValues(alpha: 0.4),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'No mentors available',
                                      style: GoogleFonts.manrope(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 32.0),
                                      child: Text(
                                        'No mentors match your current filters. Try adjusting your search or filters.',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.manrope(
                                          fontSize: 14,
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          return Column(
                            children:
                                List.generate(filteredMentors.length, (index) {
                              final mentor = filteredMentors[index];
                              return MentorCard(mentor: mentor);
                            }),
                          );
                        },
                      ),
                      const SizedBox(height: 32),
                      Consumer(builder: (context, ref, child) {
                        final profileAsync =
                            ref.watch(userProfileStreamProvider);
                        final profile = profileAsync.value;
                        final isConnected = profile?.mentorConnected == true;

                        if (isConnected) {
                          return Center(
                            child: FilledButton(
                              onPressed: () {
                                context.go('/dashboard');
                              },
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: Text(
                                localization.continueToDashboard,
                                style: GoogleFonts.manrope(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          );
                        }

                        return Center(
                          child: TextButton(
                            onPressed: () async {
                              final prefs = ref.read(sharedPreferencesProvider);
                              final username =
                                  prefs.getString('current_username') ?? '';
                              if (username.isNotEmpty) {
                                await ref
                                    .read(profileRepositoryProvider)
                                    .switchJourneyToWithoutMentor(
                                        username.toLowerCase());
                                await prefs.setString(
                                    'journey_status', 'completed');
                                await prefs.setString(
                                    'journey_type', 'without_mentor');
                                ref.invalidate(profileProvider);
                                ref.invalidate(userProgressStreamProvider);
                                if (context.mounted) {
                                  context.go('/wm-dashboard');
                                }
                              }
                            },
                            child: Text(
                              localization.continueWithoutMentor,
                              style: GoogleFonts.manrope(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _canonicalLanguageName(String language) {
    const knownLanguages = [
      'English',
      'Telugu',
      'Hindi',
      'Spanish',
      'French',
      'Greek',
      'Japanese',
    ];
    for (final knownLanguage in knownLanguages) {
      if (knownLanguage.toLowerCase() == language.toLowerCase()) {
        return knownLanguage;
      }
    }
    return language;
  }

  Widget _buildDropdownFilterChip(
    BuildContext context,
    String defaultLabel,
    String? selectedValue,
    List<String> options,
    ValueChanged<String?> onChanged, {
    Map<String, int>? optionCounts,
  }) {
    final theme = Theme.of(context);
    int? selectedCount;
    if (selectedValue != null && optionCounts != null) {
      for (final entry in optionCounts.entries) {
        if (entry.key.toLowerCase() == selectedValue.toLowerCase()) {
          selectedCount = entry.value;
          break;
        }
      }
    }
    final label = selectedValue == null
        ? defaultLabel
        : selectedCount == null
            ? selectedValue
            : '$selectedValue ($selectedCount)';
    final isSelected = selectedValue != null;

    return PopupMenuButton<String>(
      onSelected: onChanged,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      itemBuilder: (BuildContext context) {
        return [
          PopupMenuItem<String>(
            value: '',
            child: Text(AppLocalizations.of(context)!.anyClearLabel),
          ),
          ...options.map((String option) {
            final count = optionCounts?[option];
            final optionLabel = count == null ? option : '$option ($count)';
            return PopupMenuItem<String>(
              value: option,
              child: Text(optionLabel),
            );
          }),
        ];
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primaryContainer
              : theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.5,
                ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? theme.colorScheme.onPrimaryContainer
                    : theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down,
              size: 16,
              color: isSelected
                  ? theme.colorScheme.onPrimaryContainer
                  : theme.colorScheme.onSurface,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleFilterChip(
    BuildContext context,
    String label,
    bool isSelected,
    ValueChanged<bool> onChanged,
  ) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onChanged(!isSelected),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.colorScheme.primaryContainer
                : theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.5,
                  ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outlineVariant,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? theme.colorScheme.onPrimaryContainer
                      : theme.colorScheme.onSurface,
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.check,
                  size: 16,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerLoading(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      children: List.generate(2, (index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark
                ? theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.2)
                : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.05),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 140,
                      height: 16,
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : Colors.black.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 100,
                      height: 12,
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : Colors.black.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
