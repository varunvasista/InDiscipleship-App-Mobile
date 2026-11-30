import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:indiscipleship/l10n/app_localizations.dart';
import 'package:indiscipleship/core/localization/locale_provider.dart';

import 'package:indiscipleship/features/onboarding/presentation/widgets/onboarding_button.dart';
import 'package:indiscipleship/providers/auth_tab_provider.dart';
import 'package:indiscipleship/providers/auth_provider.dart';
import 'package:indiscipleship/features/auth/data/auth_service.dart';
import 'package:indiscipleship/providers/sign_up_data_provider.dart';
import 'package:indiscipleship/features/language_selection/presentation/controllers/language_selection_controller.dart';
import 'package:indiscipleship/providers/selected_age_group_provider.dart';
import 'package:indiscipleship/providers/selected_country_provider.dart';
import 'package:indiscipleship/core/constants/countries.dart';
import 'package:indiscipleship/providers/sign_up_password_visibility_provider.dart';
import 'package:indiscipleship/providers/sign_in_password_visibility_provider.dart';
import 'package:indiscipleship/providers/allow_notifications_provider.dart';
import 'package:indiscipleship/features/legal/presentation/widgets/privacy_policy_dialog.dart';
import 'package:indiscipleship/features/profile/providers/profile_providers.dart';
import 'package:indiscipleship/features/profile/data/models/user_profile_model.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:country_flags/country_flags.dart';
// Extracted widget imports
import 'package:indiscipleship/core/widgets/app_header.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_card.dart';
import '../widgets/auth_tabs.dart';
import '../widgets/privacy_notice_card.dart';

/// Production-ready Authentication Screen providing Sign Up and Sign In flows.
/// Displays everything inside a single unified centered card.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  // Input Controllers
  final _fullNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _signInNameController = TextEditingController();
  final _signUpPasswordController = TextEditingController();
  final _signInPasswordController = TextEditingController();
  final ScrollController _countryScrollController = ScrollController();
  double _savedCountryScrollOffset = 0;
  bool _rememberMe = false;

  // Debounce timer for username availability check
  Timer? _usernameDebounce;

  late final Map<String, String> _countryNameToCode;

  @override
  void initState() {
    super.initState();

    _countryScrollController.addListener(
      _saveCountryScrollPosition,
    );

    _countryNameToCode = {
      for (final entry in countryCodeToName.entries) entry.value: entry.key,
    };
  }

  @override
  void dispose() {
    _countryScrollController.removeListener(
      _saveCountryScrollPosition,
    );

    _countryScrollController.dispose();

    _usernameDebounce?.cancel();
    _fullNameController.dispose();
    _usernameController.dispose();
    _signInNameController.dispose();
    _signUpPasswordController.dispose();
    _signInPasswordController.dispose();

    super.dispose();
  }

  Future<void> _openCountryPicker() async {
    final country = await showGeneralDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close country picker',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, animation, secondaryAnimation) {
        return SafeArea(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(
                left: 20,
                right: 20,
                bottom: 12,
              ),
              child: Material(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(24),
                clipBehavior: Clip.antiAlias,
                child: SizedBox(
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.75,
                  child: _CountryPickerSheet(
                    countries: appCountries,
                    selectedCountry: ref.read(selectedCountryProvider),
                    scrollController: _countryScrollController,
                    savedScrollOffset: _savedCountryScrollOffset,
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        );
      },
    );

    if (!mounted || country == null) return;

    ref.read(selectedCountryProvider.notifier).setState(country);
  }

// for saving selected country scroll position when user navigates back to the country picker
  void _saveCountryScrollPosition() {
    if (_countryScrollController.hasClients) {
      _savedCountryScrollOffset = _countryScrollController.offset;
    }
  }

  /// Debounced username availability check.
  void _checkUsernameAvailability(String username) {
    _usernameDebounce?.cancel();
    final trimmed = username.trim().toLowerCase();

    if (username != trimmed) {
      _usernameController.value = TextEditingValue(
        text: trimmed,
        selection: TextSelection.collapsed(offset: trimmed.length),
      );
    }

    if (trimmed.isEmpty) {
      ref.read(usernameErrorProvider.notifier).setState(null);
      ref.read(usernameAvailableProvider.notifier).setState(false);
      return;
    }

    final validCharacters = RegExp(r'^[a-z0-9_.]+$');
    if (trimmed.length < 3 ||
        trimmed.length > 20 ||
        !validCharacters.hasMatch(trimmed)) {
      ref
          .read(usernameErrorProvider.notifier)
          .setState(AppLocalizations.of(context)!.usernameInvalid);
      ref.read(usernameAvailableProvider.notifier).setState(false);
      return;
    }

    ref.read(usernameErrorProvider.notifier).setState(null);
    ref.read(usernameAvailableProvider.notifier).setState(false);

    _usernameDebounce = Timer(const Duration(milliseconds: 500), () async {
      final authService = ref.read(authServiceProvider);
      try {
        final available = await authService.isUsernameAvailable(trimmed);
        if (mounted) {
          if (available) {
            ref.read(usernameErrorProvider.notifier).setState(null);
            ref.read(usernameAvailableProvider.notifier).setState(true);
          } else {
            ref
                .read(usernameErrorProvider.notifier)
                .setState(AppLocalizations.of(context)!.usernameAlreadyExists);
            ref.read(usernameAvailableProvider.notifier).setState(false);
          }
        }
      } catch (e) {
        if (mounted) {
          ref
              .read(usernameErrorProvider.notifier)
              .setState('Error checking username');
          ref.read(usernameAvailableProvider.notifier).setState(false);
        }
      }
    });
  }

  DropdownMenuItem<String> _buildLanguageMenuItem(
    String value,
    String label,
    String countryCode,
  ) {
    return DropdownMenuItem<String>(
      value: value,
      child: _buildLanguageDisplay(label, countryCode),
    );
  }

  Widget _buildLanguageDisplay(String label, String countryCode) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: CountryFlag.fromCountryCode(
            countryCode,
            height: 18,
            width: 26,
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localization = AppLocalizations.of(context)!;
    final activeTab = ref.watch(authTabProvider);
    final selectedLanguage = ref.watch(languageSelectionProvider);
    final selectedAgeGroup = ref.watch(selectedAgeGroupProvider);
    final selectedCountry = ref.watch(selectedCountryProvider);
    final signUpPasswordVisible = ref.watch(signUpPasswordVisibilityProvider);
    final signInPasswordVisible = ref.watch(signInPasswordVisibilityProvider);
    final allowNotifications = ref.watch(allowNotificationsProvider);
    final isLoading = ref.watch(authLoadingProvider);
    final usernameError = ref.watch(usernameErrorProvider);
    final usernameAvailable = ref.watch(usernameAvailableProvider);
    final acceptedTerms = ref.watch(acceptedTermsProvider);
    final signInError = ref.watch(signInErrorProvider);
    final router = GoRouter.of(context);

    return PopScope(
      canPop: activeTab == 'signIn',
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && activeTab == 'signUp') {
          ref.read(authTabProvider.notifier).setState('signIn');
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppHeader(),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth:
                          700, // Constrain card width to max 700 on desktop/web
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(
                        top: 32.0,
                        left: 24.0,
                        right: 24.0,
                        bottom: 24.0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Unified Authentication Card containing header image and dynamic forms
                          AuthCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Forest image banner header (hero section)
                                const AuthHeader(),

                                // Card interior content
                                Padding(
                                  padding: const EdgeInsets.all(24.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      // Sign Up / Sign In Tab Toggle Selector
                                      AuthTabs(
                                        activeTab: activeTab,
                                        onTabChanged: (tab) {
                                          ref
                                              .read(authTabProvider.notifier)
                                              .setState(tab);
                                        },
                                      ),
                                      const SizedBox(height: 24),

                                      // Dynamic Form Fields switching inside the Card
                                      // Privacy Matters Notice Banner
                                      Visibility(
                                        visible: activeTab == 'signUp',
                                        child: const PrivacyNoticeCard(),
                                      ),
                                      Visibility(
                                        visible: activeTab == 'signUp',
                                        child: const SizedBox(height: 24),
                                      ),

                                      // FULL NAME field
                                      Visibility(
                                        visible: activeTab == 'signUp',
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              localization.fullName,
                                              style: GoogleFonts.manrope(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                                color: theme.colorScheme
                                                    .onSurfaceVariant,
                                                letterSpacing: 1.0,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            TextField(
                                              controller: _fullNameController,
                                              style: GoogleFonts.manrope(
                                                color:
                                                    theme.colorScheme.onSurface,
                                              ),
                                              onChanged: (_) => setState(() {}),
                                              decoration: InputDecoration(
                                                prefixIcon: Icon(
                                                  Icons.badge_outlined,
                                                  color: theme.colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                                hintText:
                                                    localization.enterFullName,
                                                hintStyle: GoogleFonts.manrope(
                                                  color: theme.colorScheme
                                                      .onSurfaceVariant
                                                      .withValues(alpha: 0.5),
                                                ),
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(16),
                                                  borderSide: BorderSide(
                                                    color: theme.colorScheme
                                                        .outlineVariant,
                                                    width: 1.5,
                                                  ),
                                                ),
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(16),
                                                  borderSide: BorderSide(
                                                    color: theme.colorScheme
                                                        .outlineVariant,
                                                    width: 1.5,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Visibility(
                                        visible: activeTab == 'signUp',
                                        child: const SizedBox(height: 20),
                                      ),

                                      // USERNAME field
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            localization.username,
                                            style: GoogleFonts.manrope(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: theme
                                                  .colorScheme.onSurfaceVariant,
                                              letterSpacing: 1.0,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          TextField(
                                            controller: activeTab == 'signUp'
                                                ? _usernameController
                                                : _signInNameController,
                                            style: GoogleFonts.manrope(
                                              color:
                                                  theme.colorScheme.onSurface,
                                            ),
                                            onChanged: (val) {
                                              if (activeTab == 'signUp') {
                                                _checkUsernameAvailability(val);
                                              } else {
                                                final normalized =
                                                    val.trim().toLowerCase();
                                                if (val != normalized) {
                                                  _signInNameController.value =
                                                      TextEditingValue(
                                                    text: normalized,
                                                    selection:
                                                        TextSelection.collapsed(
                                                      offset: normalized.length,
                                                    ),
                                                  );
                                                }
                                              }
                                              setState(() {});
                                            },
                                            decoration: InputDecoration(
                                              prefixIcon: Icon(
                                                Icons.alternate_email,
                                                color: theme.colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                              hintText:
                                                  localization.chooseUsername,
                                              hintStyle: GoogleFonts.manrope(
                                                color: theme.colorScheme
                                                    .onSurfaceVariant
                                                    .withValues(alpha: 0.5),
                                              ),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                                borderSide: BorderSide(
                                                  color: activeTab ==
                                                              'signUp' &&
                                                          usernameError != null
                                                      ? Colors.red
                                                      : activeTab == 'signUp' &&
                                                              usernameAvailable
                                                          ? Colors.green
                                                          : theme.colorScheme
                                                              .outlineVariant,
                                                  width: 1.5,
                                                ),
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                                borderSide: BorderSide(
                                                  color: activeTab ==
                                                              'signUp' &&
                                                          usernameError != null
                                                      ? Colors.red
                                                      : activeTab == 'signUp' &&
                                                              usernameAvailable
                                                          ? Colors.green
                                                          : theme.colorScheme
                                                              .outlineVariant,
                                                  width: 1.5,
                                                ),
                                              ),
                                            ),
                                          ),
                                          // Username validation message
                                          if (activeTab == 'signUp' &&
                                              usernameError != null)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: 6,
                                              ),
                                              child: Text(
                                                usernameError,
                                                style: GoogleFonts.manrope(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.red,
                                                ),
                                              ),
                                            )
                                          else if (activeTab == 'signUp' &&
                                              usernameAvailable)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: 6,
                                              ),
                                              child: Text(
                                                localization.usernameAvailable,
                                                style: GoogleFonts.manrope(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.green,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 20),

                                      // PASSWORD field
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            localization.password,
                                            style: GoogleFonts.manrope(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: theme
                                                  .colorScheme.onSurfaceVariant,
                                              letterSpacing: 1.0,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          TextField(
                                            controller: activeTab == 'signUp'
                                                ? _signUpPasswordController
                                                : _signInPasswordController,
                                            obscureText: activeTab == 'signUp'
                                                ? !signUpPasswordVisible
                                                : !signInPasswordVisible,
                                            style: GoogleFonts.manrope(
                                              color:
                                                  theme.colorScheme.onSurface,
                                            ),
                                            onChanged: (_) => setState(() {}),
                                            decoration: InputDecoration(
                                              prefixIcon: Icon(
                                                Icons.lock_outline,
                                                color: theme.colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                              suffixIcon: IconButton(
                                                icon: Icon(
                                                  (activeTab == 'signUp'
                                                          ? signUpPasswordVisible
                                                          : signInPasswordVisible)
                                                      ? Icons.visibility
                                                      : Icons.visibility_off,
                                                  color: theme.colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                                onPressed: () {
                                                  if (activeTab == 'signUp') {
                                                    ref
                                                        .read(
                                                            signUpPasswordVisibilityProvider
                                                                .notifier)
                                                        .setState(
                                                            !signUpPasswordVisible);
                                                  } else {
                                                    ref
                                                        .read(
                                                            signInPasswordVisibilityProvider
                                                                .notifier)
                                                        .setState(
                                                            !signInPasswordVisible);
                                                  }
                                                },
                                              ),
                                              hintText:
                                                  localization.passwordHint,
                                              hintStyle: GoogleFonts.manrope(
                                                color: theme.colorScheme
                                                    .onSurfaceVariant
                                                    .withValues(alpha: 0.5),
                                              ),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                                borderSide: BorderSide(
                                                  color: theme.colorScheme
                                                      .outlineVariant,
                                                  width: 1.5,
                                                ),
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                                borderSide: BorderSide(
                                                  color: activeTab ==
                                                              'signUp' &&
                                                          _signUpPasswordController
                                                              .text
                                                              .isNotEmpty &&
                                                          _signUpPasswordController
                                                                  .text.length <
                                                              4
                                                      ? Colors.red
                                                      : theme.colorScheme
                                                          .outlineVariant,
                                                  width: 1.5,
                                                ),
                                              ),
                                            ),
                                          ),

                                          // Minimum password length message for Sign Up
                                          if (activeTab == 'signUp' &&
                                              _signUpPasswordController
                                                  .text.isNotEmpty &&
                                              _signUpPasswordController
                                                      .text.length <
                                                  4)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  top: 6, left: 4),
                                              child: Text(
                                                'Password must be at least 4 characters',
                                                style: GoogleFonts.manrope(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.red,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),

                                      // Sign In error message
                                      if (activeTab == 'signIn' &&
                                          signInError != null)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 12),
                                          child: Text(
                                            signInError,
                                            style: GoogleFonts.manrope(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.red,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      const SizedBox(height: 20),

                                      Stack(
                                        children: [
                                          // Invisible layout preserver for Sign Up widgets
                                          Column(
                                            children: [
                                              // LANGUAGE and AGE GROUP Dropdowns
                                              Visibility(
                                                visible: activeTab == 'signUp',
                                                child: Row(
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            localization
                                                                .chooseLanguage
                                                                .toUpperCase(),
                                                            softWrap: true,
                                                            style: GoogleFonts
                                                                .manrope(
                                                              fontSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w800,
                                                              color: theme
                                                                  .colorScheme
                                                                  .onSurfaceVariant,
                                                              letterSpacing:
                                                                  1.0,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            height: 8,
                                                          ),
                                                          //  Container(
                                                          //     padding:
                                                          //         const EdgeInsets
                                                          //             .symmetric(
                                                          //             horizontal:
                                                          //                 16),
                                                          //     decoration:
                                                          //         BoxDecoration(
                                                          //       border:
                                                          //           Border.all(
                                                          //         color: theme
                                                          //             .colorScheme
                                                          //             .outlineVariant,
                                                          //         width: 1.5,
                                                          //       ),
                                                          //       borderRadius:
                                                          //           BorderRadius
                                                          //               .circular(
                                                          //                   16),
                                                          //     ),
                                                          //     child:
                                                          //         DropdownButtonHideUnderline(
                                                          //       child:
                                                          //           DropdownButton<
                                                          //               String>(
                                                          //         value:
                                                          //             selectedLanguage,
                                                          //         isExpanded:
                                                          //             true,
                                                          //         dropdownColor: theme
                                                          //             .colorScheme
                                                          //             .surfaceContainerHighest,
                                                          //         icon: Icon(
                                                          //           Icons
                                                          //               .keyboard_arrow_down,
                                                          //           color: theme
                                                          //               .colorScheme
                                                          //               .onSurfaceVariant,
                                                          //         ),
                                                          //         style:
                                                          //             GoogleFonts
                                                          //                 .manrope(
                                                          //           color: theme
                                                          //               .colorScheme
                                                          //               .onSurface,
                                                          //           fontWeight:
                                                          //               FontWeight
                                                          //                   .w500,
                                                          //           fontSize: 14,
                                                          //         ),
                                                          //         onChanged:
                                                          //             (value) {
                                                          //           if (value !=
                                                          //               null) {
                                                          //             ref
                                                          //                 .read(selectedLanguageProvider
                                                          //                     .notifier)
                                                          //                 .setState(
                                                          //                     value);
                                                          //           }
                                                          //         },
                                                          //         items: [
                                                          //           DropdownMenuItem(
                                                          //             value:
                                                          //                 'English',
                                                          //             child: Text(
                                                          //                 localization
                                                          //                     .english),
                                                          //           ),
                                                          //           DropdownMenuItem(
                                                          //             value:
                                                          //                 'Spanish',
                                                          //             child: Text(
                                                          //                 localization
                                                          //                     .spanish),
                                                          //           ),
                                                          //           DropdownMenuItem(
                                                          //             value:
                                                          //                 'Telugu',
                                                          //             child: Text(
                                                          //                 localization
                                                          //                     .telugu),
                                                          //           ),
                                                          //           DropdownMenuItem(
                                                          //             value:
                                                          //                 'French',
                                                          //             child: Text(
                                                          //                 localization
                                                          //                     .french),
                                                          //           ),
                                                          //           DropdownMenuItem(
                                                          //             value:
                                                          //                 'Hindi',
                                                          //             child: Text(
                                                          //                 localization
                                                          //                     .hindi),
                                                          //           ),
                                                          //           DropdownMenuItem(
                                                          //             value:
                                                          //                 'Portuguese',
                                                          //             child: Text(
                                                          //                 localization
                                                          //                     .portuguese),
                                                          //           ),
                                                          //           DropdownMenuItem(
                                                          //             value:
                                                          //                 'German',
                                                          //             child: Text(
                                                          //                 localization
                                                          //                     .german),
                                                          //           ),
                                                          //           DropdownMenuItem(
                                                          //             value:
                                                          //                 'Italian',
                                                          //             child: Text(
                                                          //                 localization
                                                          //                     .italian),
                                                          //           ),
                                                          //           DropdownMenuItem(
                                                          //             value:
                                                          //                 'Korean',
                                                          //             child: Text(
                                                          //                 localization
                                                          //                     .korean),
                                                          //           ),
                                                          //           DropdownMenuItem(
                                                          //             value:
                                                          //                 'Japanese',
                                                          //             child: Text(
                                                          //                 localization
                                                          //                     .japanese),
                                                          //           ),
                                                          //           DropdownMenuItem(
                                                          //             value:
                                                          //                 'Chinese',
                                                          //             child: Text(
                                                          //                 localization
                                                          //                     .chinese),
                                                          //           ),
                                                          //           DropdownMenuItem(
                                                          //             value:
                                                          //                 'Arabic',
                                                          //             child: Text(
                                                          //                 localization
                                                          //                     .arabic),
                                                          //           ),
                                                          //         ],
                                                          //       ),
                                                          //     ),
                                                          //   ),
                                                          Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                              horizontal: 16,
                                                            ),
                                                            decoration:
                                                                BoxDecoration(
                                                              border:
                                                                  Border.all(
                                                                color: theme
                                                                    .colorScheme
                                                                    .outlineVariant,
                                                                width: 1.5,
                                                              ),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                16,
                                                              ),
                                                            ),
                                                            child:
                                                                DropdownButtonHideUnderline(
                                                              child:
                                                                  DropdownButton<
                                                                      String>(
                                                                value:
                                                                    selectedLanguage,
                                                                isExpanded:
                                                                    true,
                                                                dropdownColor: theme
                                                                    .colorScheme
                                                                    .surfaceContainerHighest,
                                                                icon: Icon(
                                                                  Icons
                                                                      .keyboard_arrow_down,
                                                                  color: theme
                                                                      .colorScheme
                                                                      .onSurfaceVariant,
                                                                ),
                                                                style:
                                                                    GoogleFonts
                                                                        .manrope(
                                                                  color: theme
                                                                      .colorScheme
                                                                      .onSurface,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                  fontSize: 14,
                                                                ),
                                                                onChanged:
                                                                    (val) async {
                                                                  if (val !=
                                                                      null) {
                                                                    ref
                                                                        .read(
                                                                          languageSelectionProvider
                                                                              .notifier,
                                                                        )
                                                                        .changeLanguage(
                                                                            val);
                                                                  }
                                                                },
                                                                items: [
                                                                  _buildLanguageMenuItem(
                                                                    'English',
                                                                    localization
                                                                        .english,
                                                                    'US',
                                                                  ),
                                                                  _buildLanguageMenuItem(
                                                                    'Spanish',
                                                                    localization
                                                                        .spanish,
                                                                    'ES',
                                                                  ),
                                                                  _buildLanguageMenuItem(
                                                                    'Telugu',
                                                                    localization
                                                                        .telugu,
                                                                    'IN',
                                                                  ),
                                                                  _buildLanguageMenuItem(
                                                                    'French',
                                                                    localization
                                                                        .french,
                                                                    'FR',
                                                                  ),
                                                                  _buildLanguageMenuItem(
                                                                    'Hindi',
                                                                    localization
                                                                        .hindi,
                                                                    'IN',
                                                                  ),
                                                                  _buildLanguageMenuItem(
                                                                    'Portuguese',
                                                                    localization
                                                                        .portuguese,
                                                                    'PT',
                                                                  ),
                                                                  _buildLanguageMenuItem(
                                                                    'German',
                                                                    localization
                                                                        .german,
                                                                    'DE',
                                                                  ),
                                                                  _buildLanguageMenuItem(
                                                                    'Italian',
                                                                    localization
                                                                        .italian,
                                                                    'IT',
                                                                  ),
                                                                  _buildLanguageMenuItem(
                                                                    'Korean',
                                                                    localization
                                                                        .korean,
                                                                    'KR',
                                                                  ),
                                                                  _buildLanguageMenuItem(
                                                                    'Japanese',
                                                                    localization
                                                                        .japanese,
                                                                    'JP',
                                                                  ),
                                                                  _buildLanguageMenuItem(
                                                                    'Chinese',
                                                                    localization
                                                                        .chinese,
                                                                    'CN',
                                                                  ),
                                                                  _buildLanguageMenuItem(
                                                                    'Arabic',
                                                                    localization
                                                                        .arabic,
                                                                    'SA',
                                                                  ),
                                                                ],
                                                                selectedItemBuilder:
                                                                    (context) =>
                                                                        [
                                                                  _buildLanguageDisplay(
                                                                      localization
                                                                          .english,
                                                                      'US'),
                                                                  _buildLanguageDisplay(
                                                                      localization
                                                                          .spanish,
                                                                      'ES'),
                                                                  _buildLanguageDisplay(
                                                                      localization
                                                                          .telugu,
                                                                      'IN'),
                                                                  _buildLanguageDisplay(
                                                                      localization
                                                                          .french,
                                                                      'FR'),
                                                                  _buildLanguageDisplay(
                                                                      localization
                                                                          .hindi,
                                                                      'IN'),
                                                                  _buildLanguageDisplay(
                                                                      localization
                                                                          .portuguese,
                                                                      'PT'),
                                                                  _buildLanguageDisplay(
                                                                      localization
                                                                          .german,
                                                                      'DE'),
                                                                  _buildLanguageDisplay(
                                                                      localization
                                                                          .italian,
                                                                      'IT'),
                                                                  _buildLanguageDisplay(
                                                                      localization
                                                                          .korean,
                                                                      'KR'),
                                                                  _buildLanguageDisplay(
                                                                      localization
                                                                          .japanese,
                                                                      'JP'),
                                                                  _buildLanguageDisplay(
                                                                      localization
                                                                          .chinese,
                                                                      'CN'),
                                                                  _buildLanguageDisplay(
                                                                      localization
                                                                          .arabic,
                                                                      'SA'),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    const SizedBox(width: 16),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            localization
                                                                .ageGroup,
                                                            style: GoogleFonts
                                                                .manrope(
                                                              fontSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w800,
                                                              color: theme
                                                                  .colorScheme
                                                                  .onSurfaceVariant,
                                                              letterSpacing:
                                                                  1.0,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            height: 8,
                                                          ),
                                                          Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                              horizontal: 16,
                                                            ),
                                                            decoration:
                                                                BoxDecoration(
                                                              border:
                                                                  Border.all(
                                                                color: theme
                                                                    .colorScheme
                                                                    .outlineVariant,
                                                                width: 1.5,
                                                              ),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                16,
                                                              ),
                                                            ),
                                                            child:
                                                                DropdownButtonHideUnderline(
                                                              child:
                                                                  DropdownButton<
                                                                      String>(
                                                                value:
                                                                    selectedAgeGroup,
                                                                isExpanded:
                                                                    true,
                                                                dropdownColor: theme
                                                                    .colorScheme
                                                                    .surfaceContainerHighest,
                                                                icon: Icon(
                                                                  Icons
                                                                      .keyboard_arrow_down,
                                                                  color: theme
                                                                      .colorScheme
                                                                      .onSurfaceVariant,
                                                                ),
                                                                style:
                                                                    GoogleFonts
                                                                        .manrope(
                                                                  color: theme
                                                                      .colorScheme
                                                                      .onSurface,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                  fontSize: 14,
                                                                ),
                                                                onChanged:
                                                                    (val) {
                                                                  if (val !=
                                                                      null) {
                                                                    ref
                                                                        .read(
                                                                          selectedAgeGroupProvider
                                                                              .notifier,
                                                                        )
                                                                        .setState(
                                                                          val,
                                                                        );
                                                                  }
                                                                },
                                                                items: [
                                                                  DropdownMenuItem(
                                                                    value:
                                                                        '18-24',
                                                                    child: Text(
                                                                      localization
                                                                          .ageGroup18to24,
                                                                    ),
                                                                  ),
                                                                  DropdownMenuItem(
                                                                    value:
                                                                        '25-34',
                                                                    child: Text(
                                                                      localization
                                                                          .ageGroup25to34,
                                                                    ),
                                                                  ),
                                                                  DropdownMenuItem(
                                                                    value:
                                                                        '35+',
                                                                    child: Text(
                                                                      localization
                                                                          .ageGroup35Plus,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Visibility(
                                                visible: activeTab == 'signUp',
                                                child:
                                                    const SizedBox(height: 24),
                                              ),

                                              // Country Selection
                                              Visibility(
                                                visible: activeTab == 'signUp',
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      localization
                                                          .countryAsterisk,
                                                      style:
                                                          GoogleFonts.manrope(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        color: theme.colorScheme
                                                            .onSurfaceVariant,
                                                        letterSpacing: 1.0,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 8),
                                                    // DropdownMenu<String>(
                                                    //   initialSelection:
                                                    //       selectedCountry,
                                                    //   onSelected:
                                                    //       (String? value) {
                                                    //     ref
                                                    //         .read(
                                                    //             selectedCountryProvider
                                                    //                 .notifier)
                                                    //         .setState(value);
                                                    //   },
                                                    //   expandedInsets:
                                                    //       EdgeInsets.zero,
                                                    //   hintText: localization
                                                    //       .selectYourCountry,
                                                    //   textStyle:
                                                    //       GoogleFonts.manrope(
                                                    //     color: theme.colorScheme
                                                    //         .onSurface,
                                                    //   ),
                                                    //   inputDecorationTheme:
                                                    //       InputDecorationTheme(
                                                    //     border:
                                                    //         OutlineInputBorder(
                                                    //       borderRadius:
                                                    //           BorderRadius
                                                    //               .circular(16),
                                                    //       borderSide:
                                                    //           BorderSide(
                                                    //         color: theme
                                                    //             .colorScheme
                                                    //             .outlineVariant,
                                                    //         width: 1.5,
                                                    //       ),
                                                    //     ),
                                                    //     enabledBorder:
                                                    //         OutlineInputBorder(
                                                    //       borderRadius:
                                                    //           BorderRadius
                                                    //               .circular(16),
                                                    //       borderSide:
                                                    //           BorderSide(
                                                    //         color: theme
                                                    //             .colorScheme
                                                    //             .outlineVariant,
                                                    //         width: 1.5,
                                                    //       ),
                                                    //     ),
                                                    //   ),
                                                    //   dropdownMenuEntries:
                                                    //       appCountries.map<
                                                    //           DropdownMenuEntry<
                                                    //               String>>((String
                                                    //           value) {
                                                    //     final countryCode =
                                                    //         countryCodeToName
                                                    //             .entries
                                                    //             .firstWhere(
                                                    //               (entry) =>
                                                    //                   entry
                                                    //                       .value ==
                                                    //                   value,
                                                    //             )
                                                    //             .key;
                                                    //     return DropdownMenuEntry<
                                                    //         String>(
                                                    //       value: value,
                                                    //       label: value,
                                                    //       leadingIcon: CountryFlag
                                                    //           .fromCountryCode(
                                                    //         countryCode,
                                                    //         height: 20,
                                                    //         width: 28,
                                                    //       ),
                                                    //     );
                                                    //   }).toList(),
                                                    // ),

                                                    Container(
                                                      decoration: BoxDecoration(
                                                        border: Border.all(
                                                          color: theme
                                                              .colorScheme
                                                              .outlineVariant,
                                                          width: 1.5,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(16),
                                                      ),
                                                      child: InkWell(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(16),
                                                        onTap:
                                                            _openCountryPicker,
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            horizontal: 16,
                                                            vertical: 17,
                                                          ),
                                                          child: Row(
                                                            children: [
                                                              if (selectedCountry !=
                                                                      null &&
                                                                  _countryNameToCode[
                                                                          selectedCountry] !=
                                                                      null) ...[
                                                                CountryFlag
                                                                    .fromCountryCode(
                                                                  _countryNameToCode[
                                                                      selectedCountry]!,
                                                                  height: 20,
                                                                  width: 28,
                                                                ),
                                                                const SizedBox(
                                                                    width: 12),
                                                              ],
                                                              Expanded(
                                                                child: Text(
                                                                  selectedCountry ??
                                                                      localization
                                                                          .selectYourCountry,
                                                                  maxLines: 1,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                  style: GoogleFonts
                                                                      .manrope(
                                                                    fontSize:
                                                                        14,
                                                                    color: selectedCountry ==
                                                                            null
                                                                        ? theme
                                                                            .colorScheme
                                                                            .onSurfaceVariant
                                                                        : theme
                                                                            .colorScheme
                                                                            .onSurface,
                                                                  ),
                                                                ),
                                                              ),
                                                              Icon(
                                                                Icons
                                                                    .keyboard_arrow_down,
                                                                color: theme
                                                                    .colorScheme
                                                                    .onSurfaceVariant,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Visibility(
                                                visible: activeTab == 'signUp',
                                                child:
                                                    const SizedBox(height: 24),
                                              ),

                                              // Allow Notifications Switch
                                              Visibility(
                                                visible: activeTab == 'signUp',
                                                child: Row(
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        localization
                                                            .allowNotifications,
                                                        style:
                                                            GoogleFonts.manrope(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: theme
                                                              .colorScheme
                                                              .onSurface,
                                                        ),
                                                      ),
                                                    ),
                                                    Switch(
                                                      value: allowNotifications,
                                                      onChanged: (val) async {
                                                        if (val) {
                                                          final status =
                                                              await Permission
                                                                  .notification
                                                                  .request();
                                                          if (status
                                                              .isGranted) {
                                                            ref
                                                                .read(
                                                                  allowNotificationsProvider
                                                                      .notifier,
                                                                )
                                                                .toggle(true);
                                                          } else {
                                                            ref
                                                                .read(
                                                                  allowNotificationsProvider
                                                                      .notifier,
                                                                )
                                                                .toggle(false);
                                                            if (context
                                                                .mounted) {
                                                              ScaffoldMessenger
                                                                  .of(
                                                                context,
                                                              ).showSnackBar(
                                                                SnackBar(
                                                                  content: Text(
                                                                    localization
                                                                        .notificationDenied,
                                                                  ),
                                                                ),
                                                              );
                                                            }
                                                          }
                                                        } else {
                                                          ref
                                                              .read(
                                                                allowNotificationsProvider
                                                                    .notifier,
                                                              )
                                                              .toggle(false);
                                                        }
                                                        final prefs = ref.read(
                                                          sharedPreferencesProvider,
                                                        );
                                                        await prefs.setBool(
                                                          'notificationsPrompted',
                                                          true,
                                                        );
                                                      },
                                                      activeThumbColor: theme
                                                          .colorScheme.primary,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Visibility(
                                                visible: activeTab == 'signUp',
                                                child:
                                                    const SizedBox(height: 32),
                                              ),

                                              // Terms & Conditions Checkbox
                                              Visibility(
                                                visible: activeTab == 'signUp',
                                                child: Row(
                                                  children: [
                                                    Checkbox(
                                                      value: acceptedTerms,
                                                      onChanged: (val) {
                                                        if (val != null) {
                                                          ref
                                                              .read(
                                                                acceptedTermsProvider
                                                                    .notifier,
                                                              )
                                                              .setState(val);
                                                        }
                                                      },
                                                      activeColor: theme
                                                          .colorScheme.primary,
                                                    ),
                                                    Expanded(
                                                      child: Wrap(
                                                        children: [
                                                          Text(
                                                            localization
                                                                .agreeToTerms,
                                                            style: GoogleFonts
                                                                .manrope(
                                                              fontSize: 13,
                                                              color: theme
                                                                  .colorScheme
                                                                  .onSurface,
                                                            ),
                                                          ),
                                                          InkWell(
                                                            onTap: () =>
                                                                showTermsConditionsDialog(
                                                              context,
                                                            ),
                                                            child: Text(
                                                              localization
                                                                  .termsAndConditions,
                                                              style: GoogleFonts
                                                                  .manrope(
                                                                fontSize: 13,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                                color: theme
                                                                    .colorScheme
                                                                    .primary,
                                                                decoration:
                                                                    TextDecoration
                                                                        .underline,
                                                              ),
                                                            ),
                                                          ),
                                                          Text(
                                                            localization.and,
                                                            style: GoogleFonts
                                                                .manrope(
                                                              fontSize: 13,
                                                              color: theme
                                                                  .colorScheme
                                                                  .onSurface,
                                                            ),
                                                          ),
                                                          InkWell(
                                                            onTap: () =>
                                                                showPrivacyPolicyDialog(
                                                              context,
                                                            ),
                                                            child: Text(
                                                              localization
                                                                  .privacyPolicy,
                                                              style: GoogleFonts
                                                                  .manrope(
                                                                fontSize: 13,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                                color: theme
                                                                    .colorScheme
                                                                    .primary,
                                                                decoration:
                                                                    TextDecoration
                                                                        .underline,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Visibility(
                                                visible: activeTab == 'signUp',
                                                child:
                                                    const SizedBox(height: 32),
                                              ),
                                            ],
                                          ),
                                          // Sign In specific widgets using the empty space
                                          Visibility(
                                            visible: activeTab == 'signIn',
                                            child: Column(
                                              children: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        SizedBox(
                                                          height: 24,
                                                          width: 24,
                                                          child: Checkbox(
                                                            value: _rememberMe,
                                                            onChanged: (val) {
                                                              if (val != null) {
                                                                setState(() {
                                                                  _rememberMe =
                                                                      val;
                                                                });
                                                              }
                                                            },
                                                            activeColor: theme
                                                                .colorScheme
                                                                .primary,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            width: 8),
                                                        Text(
                                                          localization
                                                              .rememberMe,
                                                          style: GoogleFonts
                                                              .manrope(
                                                            fontSize: 13,
                                                            color: theme
                                                                .colorScheme
                                                                .onSurface,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    TextButton(
                                                      onPressed: () {
                                                        ref
                                                            .read(
                                                              authTabProvider
                                                                  .notifier,
                                                            )
                                                            .setState('signIn');
                                                        router.push(
                                                          '/forgot-password',
                                                        );
                                                      },
                                                      style:
                                                          TextButton.styleFrom(
                                                        padding:
                                                            EdgeInsets.zero,
                                                        minimumSize: const Size(
                                                          50,
                                                          30,
                                                        ),
                                                        tapTargetSize:
                                                            MaterialTapTargetSize
                                                                .shrinkWrap,
                                                      ),
                                                      child: Text(
                                                        localization
                                                            .forgotPassword,
                                                        style:
                                                            GoogleFonts.manrope(
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: theme
                                                              .colorScheme
                                                              .primary,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 32),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: Divider(
                                                        color: theme.colorScheme
                                                            .outlineVariant,
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 16.0,
                                                      ),
                                                      child: Text(
                                                        localization.orText,
                                                        style:
                                                            GoogleFonts.manrope(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: theme
                                                              .colorScheme
                                                              .onSurfaceVariant,
                                                        ),
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Divider(
                                                        color: theme.colorScheme
                                                            .outlineVariant,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 32),
                                                Center(
                                                  child: Wrap(
                                                    alignment:
                                                        WrapAlignment.center,
                                                    children: [
                                                      Text(
                                                        '${localization.dontHaveAccount} ',
                                                        style:
                                                            GoogleFonts.manrope(
                                                          fontSize: 14,
                                                          color: theme
                                                              .colorScheme
                                                              .onSurface,
                                                        ),
                                                      ),
                                                      InkWell(
                                                        onTap: () {
                                                          ref
                                                              .read(
                                                                authTabProvider
                                                                    .notifier,
                                                              )
                                                              .setState(
                                                                  'signUp');
                                                        },
                                                        child: Text(
                                                          localization.signUp,
                                                          style: GoogleFonts
                                                              .manrope(
                                                            fontSize: 14,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: theme
                                                                .colorScheme
                                                                .primary,
                                                            decoration:
                                                                TextDecoration
                                                                    .underline,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      // Create Account / Sign In button
                                      SizedBox(
                                        width: double.infinity,
                                        child: isLoading
                                            ? const Center(
                                                child:
                                                    CircularProgressIndicator(),
                                              )
                                            : OnboardingButton(
                                                text: activeTab == 'signUp'
                                                    ? '${localization.createAccount} →'
                                                    : '${localization.signInButton} →',
                                                fontSize: 15,
                                                onPressed: activeTab == 'signUp'
                                                    ? ((!_fullNameController
                                                                .text
                                                                .trim()
                                                                .isNotEmpty ||
                                                            !usernameAvailable ||
                                                            _signUpPasswordController
                                                                    .text
                                                                    .length <
                                                                4 ||
                                                            !acceptedTerms)
                                                        ? null // Disabled when validations fail
                                                        : () {
                                                            if (selectedCountry ==
                                                                null) {
                                                              if (context
                                                                  .mounted) {
                                                                ScaffoldMessenger.of(
                                                                        context)
                                                                    .showSnackBar(
                                                                  SnackBar(
                                                                    content: Text(
                                                                        'Please select your country.'),
                                                                    backgroundColor:
                                                                        Colors
                                                                            .red,
                                                                  ),
                                                                );
                                                              }
                                                              return;
                                                            }
                                                            final fullName =
                                                                _fullNameController
                                                                    .text
                                                                    .trim();
                                                            final username =
                                                                _usernameController
                                                                    .text
                                                                    .trim()
                                                                    .toLowerCase();
                                                            final password =
                                                                _signUpPasswordController
                                                                    .text;

                                                            final signUpData =
                                                                SignUpData(
                                                              fullName:
                                                                  fullName,
                                                              username:
                                                                  username,
                                                              password:
                                                                  password,
                                                              language:
                                                                  selectedLanguage,
                                                              ageGroup:
                                                                  selectedAgeGroup!,
                                                              country:
                                                                  selectedCountry,
                                                              acceptedTerms:
                                                                  acceptedTerms,
                                                            );

                                                            ref
                                                                .read(signUpDataProvider
                                                                    .notifier)
                                                                .set(
                                                                    signUpData);

                                                            if (context
                                                                .mounted) {
                                                              router.go(
                                                                  '/security-questions');
                                                            }
                                                          })
                                                    : () async {
                                                        final username =
                                                            _signInNameController
                                                                .text
                                                                .trim()
                                                                .toLowerCase();
                                                        final password =
                                                            _signInPasswordController
                                                                .text;

                                                        // Validate fields
                                                        if (username.isEmpty) {
                                                          ref
                                                              .read(
                                                                signInErrorProvider
                                                                    .notifier,
                                                              )
                                                              .setState(
                                                                localization
                                                                    .usernameRequired,
                                                              );
                                                          return;
                                                        }
                                                        if (password.isEmpty) {
                                                          ref
                                                              .read(
                                                                signInErrorProvider
                                                                    .notifier,
                                                              )
                                                              .setState(
                                                                localization
                                                                    .passwordRequired,
                                                              );
                                                          return;
                                                        }

                                                        ref
                                                            .read(
                                                              signInErrorProvider
                                                                  .notifier,
                                                            )
                                                            .setState(null);
                                                        ref
                                                            .read(
                                                              authLoadingProvider
                                                                  .notifier,
                                                            )
                                                            .setState(true);

                                                        try {
                                                          final authService =
                                                              ref.read(
                                                            authServiceProvider,
                                                          );
                                                          final success =
                                                              await authService
                                                                  .signIn(
                                                            username: username,
                                                            password: password,
                                                          );

                                                          if (success) {
                                                            final prefs =
                                                                ref.read(
                                                              sharedPreferencesProvider,
                                                            );
                                                            await prefs.setBool(
                                                              'is_logged_in',
                                                              true,
                                                            );
                                                            await prefs.setBool(
                                                              'remember_me',
                                                              _rememberMe,
                                                            );
                                                            await prefs
                                                                .setString(
                                                              'current_username',
                                                              username,
                                                            );

                                                            if (context
                                                                .mounted) {
                                                              // Invalidate profile providers so they fetch for the newly logged-in user
                                                              ref.invalidate(
                                                                  profileProvider);
                                                              ref.invalidate(
                                                                  userProfileStreamProvider);

                                                              // Preload the profile before navigation checks
                                                              UserProfileModel?
                                                                  profile;
                                                              try {
                                                                profile = await ref.read(
                                                                    profileProvider
                                                                        .future);
                                                              } catch (_) {}

                                                              if (context
                                                                  .mounted) {
                                                                String
                                                                    actualRoute =
                                                                    '/journey-selection';
                                                                if (profile !=
                                                                    null) {
                                                                  if (profile
                                                                          .role ==
                                                                      'mentor') {
                                                                    actualRoute =
                                                                        '/mentor-home';
                                                                  } else if (profile
                                                                          .role ==
                                                                      'admin') {
                                                                    actualRoute =
                                                                        '/admin';
                                                                  }
                                                                }

                                                                // Force to mentor-acceptance if disciple was just accepted by a mentor
                                                                if (profile !=
                                                                        null &&
                                                                    profile.role !=
                                                                        'mentor' &&
                                                                    profile.role !=
                                                                        'admin' &&
                                                                    profile.mentorConnected ==
                                                                        true &&
                                                                    !profile
                                                                        .mentorAcceptanceSeen) {
                                                                  actualRoute =
                                                                      '/mentor-acceptance';
                                                                }

                                                                final isGranted =
                                                                    await Permission
                                                                        .notification
                                                                        .isGranted;
                                                                final isPrompted =
                                                                    prefs.getBool(
                                                                          'notificationsPrompted',
                                                                        ) ??
                                                                        false;

                                                                if (isGranted ||
                                                                    isPrompted) {
                                                                  router.go(
                                                                      actualRoute);
                                                                } else {
                                                                  router.go(
                                                                    '/notification-permission?nextRoute=$actualRoute',
                                                                  );
                                                                }
                                                              }
                                                            }
                                                          } else {
                                                            ref
                                                                .read(
                                                                  signInErrorProvider
                                                                      .notifier,
                                                                )
                                                                .setState(
                                                                  localization
                                                                      .invalidCredentials,
                                                                );
                                                          }
                                                        } catch (e) {
                                                          ref
                                                              .read(
                                                                signInErrorProvider
                                                                    .notifier,
                                                              )
                                                              .setState(
                                                                e is AccountDeactivatedException
                                                                    ? e.message
                                                                    : localization
                                                                        .invalidCredentials,
                                                              );
                                                        } finally {
                                                          ref
                                                              .read(
                                                                authLoadingProvider
                                                                    .notifier,
                                                              )
                                                              .setState(false);
                                                        }
                                                      },
                                              ),
                                      ),
                                      const SizedBox(height: 16),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountryPickerSheet extends StatefulWidget {
  final List<String> countries;
  final String? selectedCountry;
  final ScrollController scrollController;
  final double savedScrollOffset;
  const _CountryPickerSheet({
    required this.countries,
    required this.selectedCountry,
    required this.scrollController,
    required this.savedScrollOffset,
  });

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  late List<String> filteredCountries;

  late final Map<String, String> countryNameToCode;

  @override
  void initState() {
    super.initState();

    filteredCountries = widget.countries;

    countryNameToCode = {
      for (final entry in countryCodeToName.entries) entry.value: entry.key,
    };

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.scrollController.hasClients) return;

      final position = widget.scrollController.position;

      if (!position.hasContentDimensions) return;

      final offset =
          widget.savedScrollOffset.clamp(0.0, position.maxScrollExtent);

      widget.scrollController.jumpTo(offset);
    });
  }

  void _searchCountries(String query) {
    setState(() {
      filteredCountries = widget.countries
          .where(
            (country) => country.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(
          children: [
            Text(
              'Select Country',
              style: GoogleFonts.manrope(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              onChanged: _searchCountries,
              decoration: InputDecoration(
                hintText: 'Search country...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                controller: widget.scrollController,
                itemCount: filteredCountries.length,
                itemBuilder: (context, index) {
                  final country = filteredCountries[index];

                  final countryCode = countryNameToCode[country];

                  final isSelected = country == widget.selectedCountry;

                  return ListTile(
                    dense: true,
                    leading: countryCode == null
                        ? const SizedBox(width: 28, height: 20)
                        : CountryFlag.fromCountryCode(
                            countryCode,
                            height: 20,
                            width: 28,
                          ),
                    title: Text(
                      country,
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    trailing: isSelected
                        ? Icon(
                            Icons.check_circle,
                            color: theme.colorScheme.primary,
                          )
                        : null,
                    onTap: () {
                      Navigator.pop(context, country);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
