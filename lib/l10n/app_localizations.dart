import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_te.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale('te'),
    Locale('zh')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'In Discipleship'**
  String get appName;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to In Discipleship'**
  String get welcome;

  /// No description provided for @welcomeDescription.
  ///
  /// In en, this message translates to:
  /// **'A guided discipleship journey helping families and mentors grow together in Christ.'**
  String get welcomeDescription;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get chooseLanguage;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select your preferred language'**
  String get selectLanguage;

  /// No description provided for @pleaseSelectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Please select a language.'**
  String get pleaseSelectLanguage;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @getStartedArrow.
  ///
  /// In en, this message translates to:
  /// **'Get Started →'**
  String get getStartedArrow;

  /// No description provided for @availableLanguages.
  ///
  /// In en, this message translates to:
  /// **'Available in multiple languages'**
  String get availableLanguages;

  /// No description provided for @continueText.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueText;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @skippingOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Skipping onboarding...'**
  String get skippingOnboarding;

  /// No description provided for @leadYourHome.
  ///
  /// In en, this message translates to:
  /// **'Lead Your Home\nwith Purpose'**
  String get leadYourHome;

  /// No description provided for @leadYourHomeDesc.
  ///
  /// In en, this message translates to:
  /// **'In Discipleship helps mentors guide families and children through a 12-week journey of faith, scripture, and spiritual growth.'**
  String get leadYourHomeDesc;

  /// No description provided for @growTogether.
  ///
  /// In en, this message translates to:
  /// **'Grow Together\nin Faith'**
  String get growTogether;

  /// No description provided for @growTogetherDesc.
  ///
  /// In en, this message translates to:
  /// **'Build lasting habits of prayer, scripture, and meaningful conversations as your family grows closer to Christ every day.'**
  String get growTogetherDesc;

  /// No description provided for @familyToMovement.
  ///
  /// In en, this message translates to:
  /// **'From Family to\nMovement.'**
  String get familyToMovement;

  /// No description provided for @familyToMovementDesc.
  ///
  /// In en, this message translates to:
  /// **'As your family grows in Christ, you can mentor others and multiply disciples.'**
  String get familyToMovementDesc;

  /// No description provided for @becomeLightBearer.
  ///
  /// In en, this message translates to:
  /// **'Become a Light Bearer.'**
  String get becomeLightBearer;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @beginJourney.
  ///
  /// In en, this message translates to:
  /// **'Begin the Journey'**
  String get beginJourney;

  /// No description provided for @privacyMatters.
  ///
  /// In en, this message translates to:
  /// **'Your privacy matters.'**
  String get privacyMatters;

  /// No description provided for @privacyAnonymous.
  ///
  /// In en, this message translates to:
  /// **'You can use a username to remain anonymous on the path.'**
  String get privacyAnonymous;

  /// No description provided for @nameNickname.
  ///
  /// In en, this message translates to:
  /// **'NAME / NICKNAME'**
  String get nameNickname;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'PASSWORD'**
  String get password;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @ageGroup.
  ///
  /// In en, this message translates to:
  /// **'AGE GROUP'**
  String get ageGroup;

  /// No description provided for @allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow app notifications?'**
  String get allowNotifications;

  /// No description provided for @notificationDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission was denied.'**
  String get notificationDenied;

  /// No description provided for @notificationsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications Disabled'**
  String get notificationsDisabled;

  /// No description provided for @enableNotificationsMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enable notifications from device settings.'**
  String get enableNotificationsMessage;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @deviceDetected.
  ///
  /// In en, this message translates to:
  /// **'Device Detected:'**
  String get deviceDetected;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signInButton;

  /// No description provided for @emailUsername.
  ///
  /// In en, this message translates to:
  /// **'   USERNAME'**
  String get emailUsername;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'BACK'**
  String get back;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get spanish;

  /// No description provided for @french.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get french;

  /// No description provided for @hindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get hindi;

  /// No description provided for @telugu.
  ///
  /// In en, this message translates to:
  /// **'Telugu'**
  String get telugu;

  /// No description provided for @portuguese.
  ///
  /// In en, this message translates to:
  /// **'Portuguese'**
  String get portuguese;

  /// No description provided for @german.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get german;

  /// No description provided for @italian.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get italian;

  /// No description provided for @korean.
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get korean;

  /// No description provided for @japanese.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get japanese;

  /// No description provided for @chinese.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get chinese;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @ageGroup18to24.
  ///
  /// In en, this message translates to:
  /// **'18-24'**
  String get ageGroup18to24;

  /// No description provided for @ageGroup25to34.
  ///
  /// In en, this message translates to:
  /// **'25-34'**
  String get ageGroup25to34;

  /// No description provided for @ageGroup35Plus.
  ///
  /// In en, this message translates to:
  /// **'35+'**
  String get ageGroup35Plus;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'Aurelian Voyager'**
  String get nameHint;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get emailHint;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'••••••••'**
  String get passwordHint;

  /// No description provided for @haveYouCompletedJourney.
  ///
  /// In en, this message translates to:
  /// **'Have you completed the 12-week discipleship journey?'**
  String get haveYouCompletedJourney;

  /// No description provided for @yesCompleted.
  ///
  /// In en, this message translates to:
  /// **'Yes, I have completed it'**
  String get yesCompleted;

  /// No description provided for @continueToDashboard.
  ///
  /// In en, this message translates to:
  /// **'CONTINUE TO DASHBOARD →'**
  String get continueToDashboard;

  /// No description provided for @noGuidance.
  ///
  /// In en, this message translates to:
  /// **'No, Continue my journey'**
  String get noGuidance;

  /// No description provided for @findAMentor.
  ///
  /// In en, this message translates to:
  /// **'START YOUR DISCIPLESHIP →'**
  String get findAMentor;

  /// No description provided for @helpsPersonalize.
  ///
  /// In en, this message translates to:
  /// **'THIS HELPS PERSONALIZE YOUR JOURNEY.'**
  String get helpsPersonalize;

  /// No description provided for @introTitlePart1.
  ///
  /// In en, this message translates to:
  /// **'You Are Called'**
  String get introTitlePart1;

  /// No description provided for @introTitlePart2.
  ///
  /// In en, this message translates to:
  /// **'to Lead.'**
  String get introTitlePart2;

  /// No description provided for @introDescription.
  ///
  /// In en, this message translates to:
  /// **'Welcome to your discipleship journey. We are here to help you grow, connect, and lead others to Christ.'**
  String get introDescription;

  /// No description provided for @introductoryVideo.
  ///
  /// In en, this message translates to:
  /// **'INTRODUCTORY VIDEO'**
  String get introductoryVideo;

  /// No description provided for @beginYourJourney.
  ///
  /// In en, this message translates to:
  /// **'BEGIN YOUR JOURNEY'**
  String get beginYourJourney;

  /// No description provided for @usernameNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Username not available'**
  String get usernameNotAvailable;

  /// No description provided for @usernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Username is required'**
  String get usernameRequired;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordRequired;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid username or password'**
  String get invalidCredentials;

  /// No description provided for @stayEncouragedDaily.
  ///
  /// In en, this message translates to:
  /// **'Stay Encouraged Daily'**
  String get stayEncouragedDaily;

  /// No description provided for @notificationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Receive gentle reminders for lessons, prayer, community events, and spiritual growth.'**
  String get notificationSubtitle;

  /// No description provided for @enableNotificationsButton.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get enableNotificationsButton;

  /// No description provided for @maybeLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe Later'**
  String get maybeLater;

  /// No description provided for @changeAnytimeSettings.
  ///
  /// In en, this message translates to:
  /// **'You can change this anytime in Settings.'**
  String get changeAnytimeSettings;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get goodEvening;

  /// No description provided for @todaysJourney.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S JOURNEY'**
  String get todaysJourney;

  /// No description provided for @weekStr.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get weekStr;

  /// No description provided for @dayStr.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get dayStr;

  /// No description provided for @resumeLesson.
  ///
  /// In en, this message translates to:
  /// **'Resume Lesson'**
  String get resumeLesson;

  /// No description provided for @minRemaining.
  ///
  /// In en, this message translates to:
  /// **'min remaining'**
  String get minRemaining;

  /// No description provided for @yourProgress.
  ///
  /// In en, this message translates to:
  /// **'Your Progress'**
  String get yourProgress;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get completed;

  /// No description provided for @dayStreak.
  ///
  /// In en, this message translates to:
  /// **'DAY STREAK'**
  String get dayStreak;

  /// No description provided for @badgesEarned.
  ///
  /// In en, this message translates to:
  /// **'Badges Earned'**
  String get badgesEarned;

  /// No description provided for @communityUpdates.
  ///
  /// In en, this message translates to:
  /// **'Community Updates'**
  String get communityUpdates;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'May your journey today be filled with purpose and light.'**
  String get welcomeMessage;

  /// No description provided for @drawerHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get drawerHome;

  /// No description provided for @dashboardGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get dashboardGreetingMorning;

  /// No description provided for @dashboardGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get dashboardGreetingAfternoon;

  /// No description provided for @dashboardGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get dashboardGreetingEvening;

  /// No description provided for @weekDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Week 12 • Day 3'**
  String get weekDayLabel;

  /// No description provided for @journeyTitle.
  ///
  /// In en, this message translates to:
  /// **'The Sermon on the Mount: Inner Righteousness'**
  String get journeyTitle;

  /// No description provided for @journeyDescription.
  ///
  /// In en, this message translates to:
  /// **'Explore how Jesus challenges us to move beyond external compliance to an inner transformation of the heart.'**
  String get journeyDescription;

  /// No description provided for @lessonTimeRemaining.
  ///
  /// In en, this message translates to:
  /// **'15 mins left'**
  String get lessonTimeRemaining;

  /// No description provided for @badges.
  ///
  /// In en, this message translates to:
  /// **'BADGES'**
  String get badges;

  /// No description provided for @communityPost1Title.
  ///
  /// In en, this message translates to:
  /// **'New discussion in Cohort Alpha'**
  String get communityPost1Title;

  /// No description provided for @communityPost1Description.
  ///
  /// In en, this message translates to:
  /// **'Sarah started a discussion on Chapter 4 and found the perspective on grace really insightful.'**
  String get communityPost1Description;

  /// No description provided for @communityPost1Time.
  ///
  /// In en, this message translates to:
  /// **'2 hours ago'**
  String get communityPost1Time;

  /// No description provided for @communityPost2Title.
  ///
  /// In en, this message translates to:
  /// **'Prayer Request: Healing'**
  String get communityPost2Title;

  /// No description provided for @communityPost2Description.
  ///
  /// In en, this message translates to:
  /// **'Please pray for my mother\'s upcoming surgery this Friday. Believing for strength and recovery.'**
  String get communityPost2Description;

  /// No description provided for @communityPost2Time.
  ///
  /// In en, this message translates to:
  /// **'5 hours ago'**
  String get communityPost2Time;

  /// No description provided for @communityPost3Title.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Live Session'**
  String get communityPost3Title;

  /// No description provided for @communityPost3Description.
  ///
  /// In en, this message translates to:
  /// **'Join Pastor David for a live Q&A on this week\'s material. Thursday at 7 PM EST.'**
  String get communityPost3Description;

  /// No description provided for @communityPost3Time.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get communityPost3Time;

  /// No description provided for @startMyJourney.
  ///
  /// In en, this message translates to:
  /// **'Start My Journey'**
  String get startMyJourney;

  /// No description provided for @exploreCommunity.
  ///
  /// In en, this message translates to:
  /// **'Explore Community'**
  String get exploreCommunity;

  /// No description provided for @findMentorTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a Mentor'**
  String get findMentorTitle;

  /// No description provided for @findMentorDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose from available mentors in your language to guide your spiritual journey.'**
  String get findMentorDesc;

  /// No description provided for @searchMentorHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or keyword...'**
  String get searchMentorHint;

  /// No description provided for @filterLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get filterLanguage;

  /// No description provided for @filterRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get filterRegion;

  /// No description provided for @filterAvailability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get filterAvailability;

  /// No description provided for @roleSeniorGuide.
  ///
  /// In en, this message translates to:
  /// **'Senior Guide'**
  String get roleSeniorGuide;

  /// No description provided for @roleGuide.
  ///
  /// In en, this message translates to:
  /// **'Guide'**
  String get roleGuide;

  /// No description provided for @yrsExp.
  ///
  /// In en, this message translates to:
  /// **'Yrs Exp'**
  String get yrsExp;

  /// No description provided for @mandarin.
  ///
  /// In en, this message translates to:
  /// **'Mandarin'**
  String get mandarin;

  /// No description provided for @mentorSarahQuote.
  ///
  /// In en, this message translates to:
  /// **'I specialize in guiding seekers through the early stages of the discipleship journey, focusing...'**
  String get mentorSarahQuote;

  /// No description provided for @mentorDavidQuote.
  ///
  /// In en, this message translates to:
  /// **'Passionate about community building and integrating spiritual practices into busy...'**
  String get mentorDavidQuote;

  /// No description provided for @mentorElenaQuote.
  ///
  /// In en, this message translates to:
  /// **'Dedicated to contemplative prayer and silent retreats. I offer a gentle, listening approach.'**
  String get mentorElenaQuote;

  /// No description provided for @connectButton.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get connectButton;

  /// No description provided for @viewProfileButton.
  ///
  /// In en, this message translates to:
  /// **'View Profile'**
  String get viewProfileButton;

  /// No description provided for @continueWithoutMentor.
  ///
  /// In en, this message translates to:
  /// **'Continue without mentor'**
  String get continueWithoutMentor;

  /// No description provided for @needMentorHeader.
  ///
  /// In en, this message translates to:
  /// **'GUIDANCE'**
  String get needMentorHeader;

  /// No description provided for @needMentorTitle.
  ///
  /// In en, this message translates to:
  /// **'Do You Need a Mentor?'**
  String get needMentorTitle;

  /// No description provided for @needMentorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find the right support that helps you complete the 12-week discipleship journey and grow in faith through mentorship, community, and Scripture.'**
  String get needMentorSubtitle;

  /// No description provided for @benefitsOfMentorTitle.
  ///
  /// In en, this message translates to:
  /// **'Mentor Capabilities'**
  String get benefitsOfMentorTitle;

  /// No description provided for @benefit1Title.
  ///
  /// In en, this message translates to:
  /// **'Guidance and Accountability'**
  String get benefit1Title;

  /// No description provided for @benefit1Desc.
  ///
  /// In en, this message translates to:
  /// **'Receive encouragement, direction, and support throughout your discipleship journey.'**
  String get benefit1Desc;

  /// No description provided for @benefit2Title.
  ///
  /// In en, this message translates to:
  /// **'Grow Through Community'**
  String get benefit2Title;

  /// No description provided for @benefit2Desc.
  ///
  /// In en, this message translates to:
  /// **'Learn alongside others and build meaningful Christ-centered relationships.'**
  String get benefit2Desc;

  /// No description provided for @benefit3Title.
  ///
  /// In en, this message translates to:
  /// **'Stay Consistent'**
  String get benefit3Title;

  /// No description provided for @benefit3Desc.
  ///
  /// In en, this message translates to:
  /// **'Develop healthy spiritual habits and remain focused throughout the 12-week journey.'**
  String get benefit3Desc;

  /// No description provided for @yesNeedMentor.
  ///
  /// In en, this message translates to:
  /// **'Yes, I Need a Mentor for My Journey'**
  String get yesNeedMentor;

  /// No description provided for @noContinueAlone.
  ///
  /// In en, this message translates to:
  /// **'No, Check My Progress'**
  String get noContinueAlone;

  /// No description provided for @mentorGraduationHeader.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT CREATED'**
  String get mentorGraduationHeader;

  /// No description provided for @mentorGraduationTitle.
  ///
  /// In en, this message translates to:
  /// **'You Are Now a Mentor'**
  String get mentorGraduationTitle;

  /// No description provided for @mentorGraduationDesc.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! You have completed the 12-week discipleship journey and are now ready to guide others.'**
  String get mentorGraduationDesc;

  /// No description provided for @mentorGraduationCapabilitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Mentor Capabilities'**
  String get mentorGraduationCapabilitiesTitle;

  /// No description provided for @mentorGraduationCap1Title.
  ///
  /// In en, this message translates to:
  /// **'Lead discipleship groups'**
  String get mentorGraduationCap1Title;

  /// No description provided for @mentorGraduationCap1Desc.
  ///
  /// In en, this message translates to:
  /// **'Facilitate weekly meetings and spiritual growth.'**
  String get mentorGraduationCap1Desc;

  /// No description provided for @mentorGraduationCap2Title.
  ///
  /// In en, this message translates to:
  /// **'Invite new families'**
  String get mentorGraduationCap2Title;

  /// No description provided for @mentorGraduationCap2Desc.
  ///
  /// In en, this message translates to:
  /// **'Expand the community by welcoming new members.'**
  String get mentorGraduationCap2Desc;

  /// No description provided for @mentorGraduationCap3Title.
  ///
  /// In en, this message translates to:
  /// **'Guide the 12-week journey'**
  String get mentorGraduationCap3Title;

  /// No description provided for @mentorGraduationCap3Desc.
  ///
  /// In en, this message translates to:
  /// **'Lead others through the structured spiritual path.'**
  String get mentorGraduationCap3Desc;

  /// No description provided for @mentorGraduationCTA.
  ///
  /// In en, this message translates to:
  /// **'Enter the App'**
  String get mentorGraduationCTA;

  /// No description provided for @mentorGraduationFooterLabel.
  ///
  /// In en, this message translates to:
  /// **'FAITH JOURNEY CONTINUED'**
  String get mentorGraduationFooterLabel;

  /// No description provided for @notifMentorMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'New Message from Mentor'**
  String get notifMentorMessageTitle;

  /// No description provided for @notifDailyPrayerTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Prayer'**
  String get notifDailyPrayerTitle;

  /// No description provided for @notifCommunityWorshipTitle.
  ///
  /// In en, this message translates to:
  /// **'Community Worship'**
  String get notifCommunityWorshipTitle;

  /// No description provided for @notifLessonReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Lesson Reminder'**
  String get notifLessonReminderTitle;

  /// No description provided for @notifCommunityUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Community Update'**
  String get notifCommunityUpdateTitle;

  /// No description provided for @notifMentorMessageDesc.
  ///
  /// In en, this message translates to:
  /// **'Your mentor has sent you a new message.'**
  String get notifMentorMessageDesc;

  /// No description provided for @notifDailyPrayerDesc.
  ///
  /// In en, this message translates to:
  /// **'Time for your daily prayer.'**
  String get notifDailyPrayerDesc;

  /// No description provided for @notifCommunityWorshipDesc.
  ///
  /// In en, this message translates to:
  /// **'Join the community worship session.'**
  String get notifCommunityWorshipDesc;

  /// No description provided for @notifLessonReminderDesc.
  ///
  /// In en, this message translates to:
  /// **'Don\'t forget to complete your lesson for today.'**
  String get notifLessonReminderDesc;

  /// No description provided for @notifCommunityUpdateDesc.
  ///
  /// In en, this message translates to:
  /// **'New post in your community.'**
  String get notifCommunityUpdateDesc;

  /// No description provided for @notifMentorMessageTime.
  ///
  /// In en, this message translates to:
  /// **'2m ago'**
  String get notifMentorMessageTime;

  /// No description provided for @notifDailyPrayerTime.
  ///
  /// In en, this message translates to:
  /// **'1h ago'**
  String get notifDailyPrayerTime;

  /// No description provided for @notifCommunityWorshipTime.
  ///
  /// In en, this message translates to:
  /// **'3h ago'**
  String get notifCommunityWorshipTime;

  /// No description provided for @notifLessonReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get notifLessonReminderTime;

  /// No description provided for @notifCommunityUpdateTime.
  ///
  /// In en, this message translates to:
  /// **'2 days ago'**
  String get notifCommunityUpdateTime;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark All As Read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notificationsToday;

  /// No description provided for @notificationsEarlierThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Earlier This Week'**
  String get notificationsEarlierThisWeek;

  /// No description provided for @notificationsOlder.
  ///
  /// In en, this message translates to:
  /// **'Older'**
  String get notificationsOlder;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSeason.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get navSeason;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get navLevel;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @yourDiscipleshipJourney.
  ///
  /// In en, this message translates to:
  /// **'Your Discipleship\\nJourney'**
  String get yourDiscipleshipJourney;

  /// No description provided for @journeyStages.
  ///
  /// In en, this message translates to:
  /// **'Journey Stages'**
  String get journeyStages;

  /// No description provided for @weekCompleted.
  ///
  /// In en, this message translates to:
  /// **'completed'**
  String get weekCompleted;

  /// No description provided for @weekActive.
  ///
  /// In en, this message translates to:
  /// **'active'**
  String get weekActive;

  /// No description provided for @weekLocked.
  ///
  /// In en, this message translates to:
  /// **'locked'**
  String get weekLocked;

  /// No description provided for @myFlocks.
  ///
  /// In en, this message translates to:
  /// **'My Flocks'**
  String get myFlocks;

  /// No description provided for @explorerGroup.
  ///
  /// In en, this message translates to:
  /// **'Explorer Group'**
  String get explorerGroup;

  /// No description provided for @adultDiscipleship.
  ///
  /// In en, this message translates to:
  /// **'Adult Discipleship'**
  String get adultDiscipleship;

  /// No description provided for @disciple_austin.
  ///
  /// In en, this message translates to:
  /// **'Austin Rivers'**
  String get disciple_austin;

  /// No description provided for @disciple_milli.
  ///
  /// In en, this message translates to:
  /// **'Milli Grace'**
  String get disciple_milli;

  /// No description provided for @disciple_james.
  ///
  /// In en, this message translates to:
  /// **'James Wilson'**
  String get disciple_james;

  /// No description provided for @manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  /// No description provided for @manageFlocks.
  ///
  /// In en, this message translates to:
  /// **'Manage Flocks'**
  String get manageFlocks;

  /// No description provided for @elijahFamilies.
  ///
  /// In en, this message translates to:
  /// **'Elijah Families'**
  String get elijahFamilies;

  /// No description provided for @familiesWalkingWithYou.
  ///
  /// In en, this message translates to:
  /// **'families walking with you'**
  String get familiesWalkingWithYou;

  /// No description provided for @viewFamilies.
  ///
  /// In en, this message translates to:
  /// **'View Families'**
  String get viewFamilies;

  /// No description provided for @elishaPeople.
  ///
  /// In en, this message translates to:
  /// **'Elisha People'**
  String get elishaPeople;

  /// No description provided for @levelBadge.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get levelBadge;

  /// No description provided for @viewAllFlockMembers.
  ///
  /// In en, this message translates to:
  /// **'View all elisha people'**
  String get viewAllFlockMembers;

  /// No description provided for @community.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get community;

  /// No description provided for @pendingInvitations.
  ///
  /// In en, this message translates to:
  /// **'Pending Invitations'**
  String get pendingInvitations;

  /// No description provided for @viewCommunity.
  ///
  /// In en, this message translates to:
  /// **'View Community'**
  String get viewCommunity;

  /// No description provided for @continueCurrentWeek.
  ///
  /// In en, this message translates to:
  /// **'Continue Current Week'**
  String get continueCurrentWeek;

  /// No description provided for @startJourney.
  ///
  /// In en, this message translates to:
  /// **'Start Journey'**
  String get startJourney;

  /// No description provided for @membersCount.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get membersCount;

  /// No description provided for @seasonProgressWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Current Week'**
  String get seasonProgressWeekTitle;

  /// No description provided for @seasonProgressOverall.
  ///
  /// In en, this message translates to:
  /// **'Overall Progress'**
  String get seasonProgressOverall;

  /// No description provided for @seasonProgressCompleted.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get seasonProgressCompleted;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @growthHigh.
  ///
  /// In en, this message translates to:
  /// **'High Growth'**
  String get growthHigh;

  /// No description provided for @growthSteady.
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get growthSteady;

  /// No description provided for @discipleshipJourneyDesc.
  ///
  /// In en, this message translates to:
  /// **'A 12-week journey to grow in Christ together.'**
  String get discipleshipJourneyDesc;

  /// No description provided for @currentStatus.
  ///
  /// In en, this message translates to:
  /// **'CURRENT STATUS'**
  String get currentStatus;

  /// No description provided for @weekCompletedMsg.
  ///
  /// In en, this message translates to:
  /// **'Week 3 completed'**
  String get weekCompletedMsg;

  /// No description provided for @youAreDoingGreat.
  ///
  /// In en, this message translates to:
  /// **'You\'re doing great!'**
  String get youAreDoingGreat;

  /// No description provided for @checkIn.
  ///
  /// In en, this message translates to:
  /// **'CHECK IN'**
  String get checkIn;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'CONNECT'**
  String get connect;

  /// No description provided for @discover.
  ///
  /// In en, this message translates to:
  /// **'DISCOVER'**
  String get discover;

  /// No description provided for @challenge.
  ///
  /// In en, this message translates to:
  /// **'CHALLENGE'**
  String get challenge;

  /// No description provided for @thirsty.
  ///
  /// In en, this message translates to:
  /// **'THIRSTY'**
  String get thirsty;

  /// No description provided for @currentlyActive.
  ///
  /// In en, this message translates to:
  /// **'CURRENTLY ACTIVE'**
  String get currentlyActive;

  /// No description provided for @stepsCompleted.
  ///
  /// In en, this message translates to:
  /// **'2 OF 5 STEPS COMPLETED'**
  String get stepsCompleted;

  /// No description provided for @viewLess.
  ///
  /// In en, this message translates to:
  /// **'View Less ^'**
  String get viewLess;

  /// No description provided for @membersLabel.
  ///
  /// In en, this message translates to:
  /// **'members'**
  String get membersLabel;

  /// No description provided for @manageLabel.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manageLabel;

  /// No description provided for @elijahFamiliesTitle.
  ///
  /// In en, this message translates to:
  /// **'Elijah Families'**
  String get elijahFamiliesTitle;

  /// No description provided for @familiesWalking.
  ///
  /// In en, this message translates to:
  /// **'2 families walking with you'**
  String get familiesWalking;

  /// No description provided for @mentorshipDesc.
  ///
  /// In en, this message translates to:
  /// **'Mentorship and shared prayer'**
  String get mentorshipDesc;

  /// No description provided for @elishaPeopleTitle.
  ///
  /// In en, this message translates to:
  /// **'Elisha People'**
  String get elishaPeopleTitle;

  /// No description provided for @statusJoinedToday.
  ///
  /// In en, this message translates to:
  /// **'Joined today'**
  String get statusJoinedToday;

  /// No description provided for @statusSteady.
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get statusSteady;

  /// No description provided for @growthNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get growthNew;

  /// No description provided for @viewAllMembers.
  ///
  /// In en, this message translates to:
  /// **'View all elisha people'**
  String get viewAllMembers;

  /// No description provided for @communityTitle.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get communityTitle;

  /// No description provided for @pendingInvites.
  ///
  /// In en, this message translates to:
  /// **'Pending Invitations'**
  String get pendingInvites;

  /// No description provided for @viewCommunityBtn.
  ///
  /// In en, this message translates to:
  /// **'View Community'**
  String get viewCommunityBtn;

  /// No description provided for @continueWeek.
  ///
  /// In en, this message translates to:
  /// **'Continue Current Week'**
  String get continueWeek;

  /// No description provided for @week1Title.
  ///
  /// In en, this message translates to:
  /// **'Seeker'**
  String get week1Title;

  /// No description provided for @week1Desc.
  ///
  /// In en, this message translates to:
  /// **'Exploring the foundations of faith.'**
  String get week1Desc;

  /// No description provided for @week2Title.
  ///
  /// In en, this message translates to:
  /// **'Apprentice'**
  String get week2Title;

  /// No description provided for @week2Desc.
  ///
  /// In en, this message translates to:
  /// **'Learning the way of the teacher.'**
  String get week2Desc;

  /// No description provided for @week3Title.
  ///
  /// In en, this message translates to:
  /// **'Explorer'**
  String get week3Title;

  /// No description provided for @week3Desc.
  ///
  /// In en, this message translates to:
  /// **'Diving deeper into the Word.'**
  String get week3Desc;

  /// No description provided for @week4Title.
  ///
  /// In en, this message translates to:
  /// **'Pathfinder'**
  String get week4Title;

  /// No description provided for @week4Desc.
  ///
  /// In en, this message translates to:
  /// **'Discovering God\'s direction.'**
  String get week4Desc;

  /// No description provided for @week5Title.
  ///
  /// In en, this message translates to:
  /// **'Builder'**
  String get week5Title;

  /// No description provided for @week5Desc.
  ///
  /// In en, this message translates to:
  /// **'Building spiritual habits.'**
  String get week5Desc;

  /// No description provided for @week6Title.
  ///
  /// In en, this message translates to:
  /// **'Pioneer'**
  String get week6Title;

  /// No description provided for @week6Desc.
  ///
  /// In en, this message translates to:
  /// **'Stepping forward in faith.'**
  String get week6Desc;

  /// No description provided for @week7Title.
  ///
  /// In en, this message translates to:
  /// **'Trailblazer'**
  String get week7Title;

  /// No description provided for @week7Desc.
  ///
  /// In en, this message translates to:
  /// **'Leading through example.'**
  String get week7Desc;

  /// No description provided for @week8Title.
  ///
  /// In en, this message translates to:
  /// **'Guardian'**
  String get week8Title;

  /// No description provided for @week8Desc.
  ///
  /// In en, this message translates to:
  /// **'Protecting and strengthening faith.'**
  String get week8Desc;

  /// No description provided for @week9Title.
  ///
  /// In en, this message translates to:
  /// **'Ambassador'**
  String get week9Title;

  /// No description provided for @week9Desc.
  ///
  /// In en, this message translates to:
  /// **'Representing Christ to others.'**
  String get week9Desc;

  /// No description provided for @week10Title.
  ///
  /// In en, this message translates to:
  /// **'Guide'**
  String get week10Title;

  /// No description provided for @week10Desc.
  ///
  /// In en, this message translates to:
  /// **'Helping others grow spiritually.'**
  String get week10Desc;

  /// No description provided for @week11Title.
  ///
  /// In en, this message translates to:
  /// **'Champion'**
  String get week11Title;

  /// No description provided for @week11Desc.
  ///
  /// In en, this message translates to:
  /// **'Persevering through challenges.'**
  String get week11Desc;

  /// No description provided for @week12Title.
  ///
  /// In en, this message translates to:
  /// **'Light Bearer'**
  String get week12Title;

  /// No description provided for @week12Desc.
  ///
  /// In en, this message translates to:
  /// **'Living as a disciple-maker.'**
  String get week12Desc;

  /// No description provided for @week1Purpose.
  ///
  /// In en, this message translates to:
  /// **'Introduce the foundations of faith and help users begin their discipleship journey.'**
  String get week1Purpose;

  /// No description provided for @week2Purpose.
  ///
  /// In en, this message translates to:
  /// **'Teach the habits and mindset of following Jesus daily.'**
  String get week2Purpose;

  /// No description provided for @week3Purpose.
  ///
  /// In en, this message translates to:
  /// **'Help disciples dive deeper into Scripture, reflection, and spiritual growth.'**
  String get week3Purpose;

  /// No description provided for @week4Purpose.
  ///
  /// In en, this message translates to:
  /// **'Guide disciples in discovering God\'s direction and purpose for their lives.'**
  String get week4Purpose;

  /// No description provided for @week5Purpose.
  ///
  /// In en, this message translates to:
  /// **'Strengthen spiritual disciplines and establish a firm faith foundation.'**
  String get week5Purpose;

  /// No description provided for @week6Purpose.
  ///
  /// In en, this message translates to:
  /// **'Encourage stepping out in faith and trusting God in new challenges.'**
  String get week6Purpose;

  /// No description provided for @week7Purpose.
  ///
  /// In en, this message translates to:
  /// **'Develop leadership through example and faithful living.'**
  String get week7Purpose;

  /// No description provided for @week8Purpose.
  ///
  /// In en, this message translates to:
  /// **'Equip disciples to protect and strengthen their faith journey.'**
  String get week8Purpose;

  /// No description provided for @week9Purpose.
  ///
  /// In en, this message translates to:
  /// **'Teach disciples to represent Christ through words and actions.'**
  String get week9Purpose;

  /// No description provided for @week10Purpose.
  ///
  /// In en, this message translates to:
  /// **'Prepare disciples to help others grow in their walk with Christ.'**
  String get week10Purpose;

  /// No description provided for @week11Purpose.
  ///
  /// In en, this message translates to:
  /// **'Build perseverance, resilience, and spiritual maturity.'**
  String get week11Purpose;

  /// No description provided for @week12Purpose.
  ///
  /// In en, this message translates to:
  /// **'Commission disciples to become disciple-makers and mentor others.'**
  String get week12Purpose;

  /// No description provided for @seasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Discipleship Journey'**
  String get seasonTitle;

  /// No description provided for @seasonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A 12-week journey to grow in Christ together.'**
  String get seasonSubtitle;

  /// No description provided for @todayWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Seeker'**
  String get todayWeekTitle;

  /// No description provided for @todayWeekSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Week 3 of the Discipleship Journey'**
  String get todayWeekSubtitle;

  /// No description provided for @todayVideoTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Explorer Week'**
  String get todayVideoTitle;

  /// No description provided for @todayVideoDesc.
  ///
  /// In en, this message translates to:
  /// **'Watch this before starting your lessons'**
  String get todayVideoDesc;

  /// No description provided for @todayProgressMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'re doing great! Complete 2 more lessons to unlock your weekly reflection.'**
  String get todayProgressMessage;

  /// No description provided for @todayDay1Title.
  ///
  /// In en, this message translates to:
  /// **'What is a Disciple?'**
  String get todayDay1Title;

  /// No description provided for @todayDay2Title.
  ///
  /// In en, this message translates to:
  /// **'Are You Thirsty?'**
  String get todayDay2Title;

  /// No description provided for @todayDay3Title.
  ///
  /// In en, this message translates to:
  /// **'Come to Jesus as You Are'**
  String get todayDay3Title;

  /// No description provided for @todayDay4Title.
  ///
  /// In en, this message translates to:
  /// **'Find Salvation in Jesus'**
  String get todayDay4Title;

  /// No description provided for @todayDay5Title.
  ///
  /// In en, this message translates to:
  /// **'Live Your Peace in Christ'**
  String get todayDay5Title;

  /// No description provided for @todayCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get todayCompleted;

  /// No description provided for @todayActiveLesson.
  ///
  /// In en, this message translates to:
  /// **'Active Lesson'**
  String get todayActiveLesson;

  /// No description provided for @todayLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get todayLocked;

  /// No description provided for @todayReflectionJournal.
  ///
  /// In en, this message translates to:
  /// **'Reflection Journal'**
  String get todayReflectionJournal;

  /// No description provided for @todayWeeklyCelebration.
  ///
  /// In en, this message translates to:
  /// **'Weekly Celebration'**
  String get todayWeeklyCelebration;

  /// No description provided for @todayTapInReflection.
  ///
  /// In en, this message translates to:
  /// **'Tap-In Reflection'**
  String get todayTapInReflection;

  /// No description provided for @todayLaunchNextLesson.
  ///
  /// In en, this message translates to:
  /// **'Launch Next Lesson'**
  String get todayLaunchNextLesson;

  /// No description provided for @todayWeeklyProgress.
  ///
  /// In en, this message translates to:
  /// **'Weekly Progress'**
  String get todayWeeklyProgress;

  /// No description provided for @todayDailyLessons.
  ///
  /// In en, this message translates to:
  /// **'DAILY LESSONS'**
  String get todayDailyLessons;

  /// No description provided for @todayWeeklyTools.
  ///
  /// In en, this message translates to:
  /// **'WEEKLY TOOLS'**
  String get todayWeeklyTools;

  /// No description provided for @todaySessionHeader.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S SESSION'**
  String get todaySessionHeader;

  /// No description provided for @todayHeader.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayHeader;

  /// No description provided for @todayProgressBadge.
  ///
  /// In en, this message translates to:
  /// **'WEEK 3 — EXPLORER'**
  String get todayProgressBadge;

  /// No description provided for @todayProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Day 2 – Are You Thirsty?'**
  String get todayProgressTitle;

  /// No description provided for @todayProgressDesc.
  ///
  /// In en, this message translates to:
  /// **'Continue your spiritual journey by exploring the depths of biblical wisdom.'**
  String get todayProgressDesc;

  /// No description provided for @todayStagePreCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Pre-Check-In'**
  String get todayStagePreCheckIn;

  /// No description provided for @todayStagePreCheckInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Mentor\'s prep'**
  String get todayStagePreCheckInSubtitle;

  /// No description provided for @todayStageCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check-In'**
  String get todayStageCheckIn;

  /// No description provided for @todayStageCheckInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review yesterday\'s challenge'**
  String get todayStageCheckInSubtitle;

  /// No description provided for @todayStageConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get todayStageConnect;

  /// No description provided for @todayStageConnectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Bridge life to scripture'**
  String get todayStageConnectSubtitle;

  /// No description provided for @todayStageConnectBadge.
  ///
  /// In en, this message translates to:
  /// **'NEXT UP'**
  String get todayStageConnectBadge;

  /// No description provided for @todayStageConnectStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get todayStageConnectStart;

  /// No description provided for @todayStageDiscover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get todayStageDiscover;

  /// No description provided for @todayStageDiscoverSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore the Bible teaching'**
  String get todayStageDiscoverSubtitle;

  /// No description provided for @todayStageChallenge.
  ///
  /// In en, this message translates to:
  /// **'Challenge'**
  String get todayStageChallenge;

  /// No description provided for @todayStageChallengeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Apply lesson to life'**
  String get todayStageChallengeSubtitle;

  /// No description provided for @todayStageAreYouThirsty.
  ///
  /// In en, this message translates to:
  /// **'Are You Thirsty'**
  String get todayStageAreYouThirsty;

  /// No description provided for @todayStageAreYouThirstySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Additional study verses'**
  String get todayStageAreYouThirstySubtitle;

  /// No description provided for @todayContinueSession.
  ///
  /// In en, this message translates to:
  /// **'Continue Session →'**
  String get todayContinueSession;

  /// No description provided for @levelTitle.
  ///
  /// In en, this message translates to:
  /// **'Seeker'**
  String get levelTitle;

  /// No description provided for @levelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Week 3 of the Discipleship Journey'**
  String get levelSubtitle;

  /// No description provided for @levelHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to {weekTitle} Week'**
  String levelHeroTitle(String weekTitle);

  /// No description provided for @levelHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Watch this before starting your lessons'**
  String get levelHeroSubtitle;

  /// No description provided for @levelProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly Progress'**
  String get levelProgressTitle;

  /// No description provided for @levelProgressStatus.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} lessons'**
  String levelProgressStatus(Object completed, Object total);

  /// No description provided for @levelProgressDesc.
  ///
  /// In en, this message translates to:
  /// **'You\'re doing great! Complete 2 more lessons to unlock your weekly reflection.'**
  String get levelProgressDesc;

  /// No description provided for @levelDailyLessonsSection.
  ///
  /// In en, this message translates to:
  /// **'DAILY LESSONS'**
  String get levelDailyLessonsSection;

  /// No description provided for @levelDay1.
  ///
  /// In en, this message translates to:
  /// **'Day 1'**
  String get levelDay1;

  /// No description provided for @levelDay1Title.
  ///
  /// In en, this message translates to:
  /// **'What is a Disciple?'**
  String get levelDay1Title;

  /// No description provided for @levelDay2.
  ///
  /// In en, this message translates to:
  /// **'Day 2'**
  String get levelDay2;

  /// No description provided for @levelDay2Title.
  ///
  /// In en, this message translates to:
  /// **'Are You Thirsty?'**
  String get levelDay2Title;

  /// No description provided for @levelDay3.
  ///
  /// In en, this message translates to:
  /// **'Day 3'**
  String get levelDay3;

  /// No description provided for @levelDay3Title.
  ///
  /// In en, this message translates to:
  /// **'Come to Jesus as You Are'**
  String get levelDay3Title;

  /// No description provided for @levelDay4.
  ///
  /// In en, this message translates to:
  /// **'Day 4'**
  String get levelDay4;

  /// No description provided for @levelDay4Title.
  ///
  /// In en, this message translates to:
  /// **'Find Salvation in Jesus'**
  String get levelDay4Title;

  /// No description provided for @levelDay5.
  ///
  /// In en, this message translates to:
  /// **'Day 5'**
  String get levelDay5;

  /// No description provided for @levelDay5Title.
  ///
  /// In en, this message translates to:
  /// **'Live Your Peace in Christ'**
  String get levelDay5Title;

  /// No description provided for @levelWeeklyToolsSection.
  ///
  /// In en, this message translates to:
  /// **'WEEKLY TOOLS'**
  String get levelWeeklyToolsSection;

  /// No description provided for @levelToolReflectionJournal.
  ///
  /// In en, this message translates to:
  /// **'Reflection Journal'**
  String get levelToolReflectionJournal;

  /// No description provided for @levelToolWeeklyCelebration.
  ///
  /// In en, this message translates to:
  /// **'Weekly Celebration'**
  String get levelToolWeeklyCelebration;

  /// No description provided for @levelToolTapInReflection.
  ///
  /// In en, this message translates to:
  /// **'Tap-In Reflection'**
  String get levelToolTapInReflection;

  /// No description provided for @levelLaunchNextLesson.
  ///
  /// In en, this message translates to:
  /// **'Launch Next Lesson →'**
  String get levelLaunchNextLesson;

  /// No description provided for @levelLessonCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get levelLessonCompleted;

  /// No description provided for @levelLessonActive.
  ///
  /// In en, this message translates to:
  /// **'Active Lesson'**
  String get levelLessonActive;

  /// No description provided for @levelLessonLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get levelLessonLocked;

  /// No description provided for @preCheckInTitle.
  ///
  /// In en, this message translates to:
  /// **'Pre-Check-In'**
  String get preCheckInTitle;

  /// No description provided for @preCheckInProgressHeader.
  ///
  /// In en, this message translates to:
  /// **'WEEK 3 – EXPLORER | DAY 2'**
  String get preCheckInProgressHeader;

  /// No description provided for @preCheckInLessonBadge.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S LESSON'**
  String get preCheckInLessonBadge;

  /// No description provided for @preCheckInLessonTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s lesson is about Forgiveness'**
  String get preCheckInLessonTitle;

  /// No description provided for @preCheckInLessonDesc.
  ///
  /// In en, this message translates to:
  /// **'Reflect on how forgiveness transforms relationships and draws us closer to Christ.'**
  String get preCheckInLessonDesc;

  /// No description provided for @preCheckInChallengeTitle.
  ///
  /// In en, this message translates to:
  /// **'PRE-SESSION CHALLENGE'**
  String get preCheckInChallengeTitle;

  /// No description provided for @preCheckInChallengeDesc.
  ///
  /// In en, this message translates to:
  /// **'Take a moment before starting the session to prepare your heart and connect with others.'**
  String get preCheckInChallengeDesc;

  /// No description provided for @preCheckInChecklistPrayer.
  ///
  /// In en, this message translates to:
  /// **'🙏 Prayer — Pray for your group and today\'s lesson'**
  String get preCheckInChecklistPrayer;

  /// No description provided for @preCheckInChecklistOutreach.
  ///
  /// In en, this message translates to:
  /// **'📞 Outreach — Reach out to someone in your group'**
  String get preCheckInChecklistOutreach;

  /// No description provided for @preCheckInChecklistCall.
  ///
  /// In en, this message translates to:
  /// **'📱 Phone Call — Call or check in with a member'**
  String get preCheckInChecklistCall;

  /// No description provided for @preCheckInVerseTitle.
  ///
  /// In en, this message translates to:
  /// **'Key Bible Verse for the Day'**
  String get preCheckInVerseTitle;

  /// No description provided for @preCheckInVerseContent.
  ///
  /// In en, this message translates to:
  /// **'As Jesus was walking beside the Sea of Galilee, he saw two brothers, Simon called Peter and his brother Andrew. They were casting a net into the lake, for they were fishermen.\n\n\"Wait, follow me,\" Jesus said, \"And I will send you out to fish for people.\"\n\nAt once they left their nets and followed him.'**
  String get preCheckInVerseContent;

  /// No description provided for @preCheckInFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full Screen'**
  String get preCheckInFullScreen;

  /// No description provided for @preCheckInPrepareHeartTitle.
  ///
  /// In en, this message translates to:
  /// **'Prepare Your Heart'**
  String get preCheckInPrepareHeartTitle;

  /// No description provided for @preCheckInPrepareHeartContent1.
  ///
  /// In en, this message translates to:
  /// **'Today\'s lesson is about spiritual hunger.'**
  String get preCheckInPrepareHeartContent1;

  /// No description provided for @preCheckInPrepareHeartContent2.
  ///
  /// In en, this message translates to:
  /// **'Prepare yourself to guide your group with clarity and compassion.'**
  String get preCheckInPrepareHeartContent2;

  /// No description provided for @preCheckInPrayerTitle.
  ///
  /// In en, this message translates to:
  /// **'PRAYER REQUESTS'**
  String get preCheckInPrayerTitle;

  /// No description provided for @preCheckInPrayerHint.
  ///
  /// In en, this message translates to:
  /// **'Type your prayer request...'**
  String get preCheckInPrayerHint;

  /// No description provided for @preCheckInContinueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue to Check-In'**
  String get preCheckInContinueBtn;

  /// No description provided for @preCheckInSkipBtn.
  ///
  /// In en, this message translates to:
  /// **'SKIP PREPARATION'**
  String get preCheckInSkipBtn;

  /// No description provided for @profileJourneyLevel.
  ///
  /// In en, this message translates to:
  /// **'JOURNEY LEVEL'**
  String get profileJourneyLevel;

  /// No description provided for @profilePreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get profilePreferences;

  /// No description provided for @profileAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get profileAppearance;

  /// No description provided for @profileAppearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get profileAppearanceLight;

  /// No description provided for @profileAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccount;

  /// No description provided for @profilePrivacySettings.
  ///
  /// In en, this message translates to:
  /// **'Privacy Settings'**
  String get profilePrivacySettings;

  /// No description provided for @profileHelpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get profileHelpSupport;

  /// No description provided for @profileHelpSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Questions about your journey?'**
  String get profileHelpSupportSubtitle;

  /// No description provided for @profileVisitHelpCenter.
  ///
  /// In en, this message translates to:
  /// **'Visit Help Center'**
  String get profileVisitHelpCenter;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get profileLogout;

  /// No description provided for @profileLogoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get profileLogoutConfirmTitle;

  /// No description provided for @profileLogoutConfirmDesc.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get profileLogoutConfirmDesc;

  /// No description provided for @profileLogoutCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get profileLogoutCancel;

  /// No description provided for @dailyCompletionHeader.
  ///
  /// In en, this message translates to:
  /// **'🎉 Congratulations! You completed today\'s journey'**
  String get dailyCompletionHeader;

  /// No description provided for @dailyCompletionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You are growing in Christ every day.'**
  String get dailyCompletionSubtitle;

  /// No description provided for @dailyCompletionAchievementLabel.
  ///
  /// In en, this message translates to:
  /// **'ACHIEVEMENT UNLOCKED'**
  String get dailyCompletionAchievementLabel;

  /// No description provided for @dailyCompletionAchievementTitle.
  ///
  /// In en, this message translates to:
  /// **'Faithful Disciple – Day Completed'**
  String get dailyCompletionAchievementTitle;

  /// No description provided for @dailyCompletionProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'DAILY PROGRESS'**
  String get dailyCompletionProgressLabel;

  /// No description provided for @dailyCompletionProgressComplete.
  ///
  /// In en, this message translates to:
  /// **'100% Complete'**
  String get dailyCompletionProgressComplete;

  /// No description provided for @dailyCompletionStagePreCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Pre Check-In'**
  String get dailyCompletionStagePreCheckIn;

  /// No description provided for @dailyCompletionStageCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check-In'**
  String get dailyCompletionStageCheckIn;

  /// No description provided for @dailyCompletionStageConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get dailyCompletionStageConnect;

  /// No description provided for @dailyCompletionStageDiscover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get dailyCompletionStageDiscover;

  /// No description provided for @dailyCompletionStageChallenge.
  ///
  /// In en, this message translates to:
  /// **'Challenge'**
  String get dailyCompletionStageChallenge;

  /// No description provided for @dailyCompletionStageStillThirsty.
  ///
  /// In en, this message translates to:
  /// **'Still Thirsty'**
  String get dailyCompletionStageStillThirsty;

  /// Overall lesson day in the 12-week journey, with five lesson days per week.
  ///
  /// In en, this message translates to:
  /// **'Journey Day {day}'**
  String dailyCompletionJourneyDay(int day);

  /// No description provided for @dailyCompletionStreakDesc.
  ///
  /// In en, this message translates to:
  /// **'Keep going! Small steps each day move your journey forward.'**
  String get dailyCompletionStreakDesc;

  /// No description provided for @dailyCompletionReflectionLabel.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S REFLECTION'**
  String get dailyCompletionReflectionLabel;

  /// No description provided for @dailyCompletionReflectionQuestion.
  ///
  /// In en, this message translates to:
  /// **'What did God speak to you today?'**
  String get dailyCompletionReflectionQuestion;

  /// No description provided for @dailyCompletionReflectionHint.
  ///
  /// In en, this message translates to:
  /// **'Type your thoughts here...'**
  String get dailyCompletionReflectionHint;

  /// No description provided for @dailyCompletionContinueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue Tomorrow →'**
  String get dailyCompletionContinueBtn;

  /// No description provided for @dailyCompletionReviewBtn.
  ///
  /// In en, this message translates to:
  /// **'REVIEW TODAY\'S JOURNEY'**
  String get dailyCompletionReviewBtn;

  /// No description provided for @reviewJourneyHeader.
  ///
  /// In en, this message translates to:
  /// **'Review Today\'s Journey'**
  String get reviewJourneyHeader;

  /// No description provided for @reviewJourneySummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Day 2 – Are You Thirsty?'**
  String get reviewJourneySummaryTitle;

  /// No description provided for @reviewJourneyStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status:'**
  String get reviewJourneyStatusLabel;

  /// No description provided for @reviewJourneyCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get reviewJourneyCompleted;

  /// No description provided for @reviewJourneyCompletedStagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Completed Stages'**
  String get reviewJourneyCompletedStagesLabel;

  /// No description provided for @reviewJourneyReflectionSection.
  ///
  /// In en, this message translates to:
  /// **'Reflection'**
  String get reviewJourneyReflectionSection;

  /// No description provided for @reviewJourneyVerseSection.
  ///
  /// In en, this message translates to:
  /// **'Verse of the Day'**
  String get reviewJourneyVerseSection;

  /// No description provided for @reviewJourneyAchievementSection.
  ///
  /// In en, this message translates to:
  /// **'Achievement Earned'**
  String get reviewJourneyAchievementSection;

  /// No description provided for @reviewJourneyBackBtn.
  ///
  /// In en, this message translates to:
  /// **'Back to Today'**
  String get reviewJourneyBackBtn;

  /// No description provided for @reviewJourneyMockReflection.
  ///
  /// In en, this message translates to:
  /// **'God reminded me today that He is the living water and I don\'t need to thirst for anything else.'**
  String get reviewJourneyMockReflection;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @appearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceLight;

  /// No description provided for @appearanceDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceDark;

  /// No description provided for @appearanceSystem.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get appearanceSystem;

  /// No description provided for @appearanceChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose Appearance'**
  String get appearanceChoose;

  /// No description provided for @privacyAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Account Privacy'**
  String get privacyAccountSection;

  /// No description provided for @privacyProfileVisibility.
  ///
  /// In en, this message translates to:
  /// **'Profile Visibility'**
  String get privacyProfileVisibility;

  /// No description provided for @privacyCommunicationSection.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get privacyCommunicationSection;

  /// No description provided for @privacyReceiveMentorMsgs.
  ///
  /// In en, this message translates to:
  /// **'Receive Mentor Messages'**
  String get privacyReceiveMentorMsgs;

  /// No description provided for @privacyReceiveCommunityUpdates.
  ///
  /// In en, this message translates to:
  /// **'Receive Community Updates'**
  String get privacyReceiveCommunityUpdates;

  /// No description provided for @privacyDataSecuritySection.
  ///
  /// In en, this message translates to:
  /// **'Data & Security'**
  String get privacyDataSecuritySection;

  /// No description provided for @privacyChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get privacyChangePassword;

  /// No description provided for @privacyDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get privacyDeleteAccount;

  /// No description provided for @privacyDeleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get privacyDeleteAccountTitle;

  /// No description provided for @privacyDeleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get privacyDeleteAccountWarning;

  /// No description provided for @privacyDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get privacyDelete;

  /// No description provided for @privacyLegalSection.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get privacyLegalSection;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @privacyTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get privacyTerms;

  /// No description provided for @privacyPublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get privacyPublic;

  /// No description provided for @privacyCommunityOnly.
  ///
  /// In en, this message translates to:
  /// **'Community Only'**
  String get privacyCommunityOnly;

  /// No description provided for @privacyPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get privacyPrivate;

  /// No description provided for @checkInTitle.
  ///
  /// In en, this message translates to:
  /// **'Check In'**
  String get checkInTitle;

  /// No description provided for @markAttendance.
  ///
  /// In en, this message translates to:
  /// **'Mark Attendance'**
  String get markAttendance;

  /// No description provided for @tapToToggle.
  ///
  /// In en, this message translates to:
  /// **'Tap to Toggle'**
  String get tapToToggle;

  /// No description provided for @optionalReflectionQuestions.
  ///
  /// In en, this message translates to:
  /// **'Optional Reflection Questions'**
  String get optionalReflectionQuestions;

  /// No description provided for @checkInQuestion.
  ///
  /// In en, this message translates to:
  /// **'What did Jesus help you do with yesterday\'s Challenge?'**
  String get checkInQuestion;

  /// No description provided for @checkInObstacleQuestion.
  ///
  /// In en, this message translates to:
  /// **'Did you face any specific obstacles?'**
  String get checkInObstacleQuestion;

  /// No description provided for @checkInPresenceQuestion.
  ///
  /// In en, this message translates to:
  /// **'How did you sense God\'s presence?'**
  String get checkInPresenceQuestion;

  /// No description provided for @checkInGodSpokeQuestion.
  ///
  /// In en, this message translates to:
  /// **'How did God speak to you through this challenge?'**
  String get checkInGodSpokeQuestion;

  /// No description provided for @checkInReflectionHint.
  ///
  /// In en, this message translates to:
  /// **'Type your reflection here...'**
  String get checkInReflectionHint;

  /// No description provided for @markCompleteAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Mark Complete & Continue'**
  String get markCompleteAndContinue;

  /// No description provided for @stageCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check In'**
  String get stageCheckIn;

  /// No description provided for @stageConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get stageConnect;

  /// No description provided for @stageDiscover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get stageDiscover;

  /// No description provided for @stageChallenge.
  ///
  /// In en, this message translates to:
  /// **'Challenge'**
  String get stageChallenge;

  /// No description provided for @stageStillThirsty.
  ///
  /// In en, this message translates to:
  /// **'Still Thirsty'**
  String get stageStillThirsty;

  /// No description provided for @connectPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Connect Stage (Coming Soon)'**
  String get connectPlaceholder;

  /// No description provided for @prevChallengeFollowUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Previous Challenge Follow-Up'**
  String get prevChallengeFollowUpTitle;

  /// No description provided for @prevChallengeCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get prevChallengeCompleted;

  /// No description provided for @prevChallengeNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'Not Completed'**
  String get prevChallengeNotCompleted;

  /// No description provided for @connectTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connectTitle;

  /// No description provided for @connectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This step helps you connect everyday life experiences with the scripture lesson.'**
  String get connectSubtitle;

  /// No description provided for @discussionPrompt.
  ///
  /// In en, this message translates to:
  /// **'DISCUSSION PROMPT'**
  String get discussionPrompt;

  /// No description provided for @connectPromptQuestion.
  ///
  /// In en, this message translates to:
  /// **'If you could be anyone in the world, who would you choose and why?'**
  String get connectPromptQuestion;

  /// No description provided for @discussTogether.
  ///
  /// In en, this message translates to:
  /// **'DISCUSS TOGETHER'**
  String get discussTogether;

  /// No description provided for @connectQuestion1.
  ///
  /// In en, this message translates to:
  /// **'What is something exciting that happened to you this week?'**
  String get connectQuestion1;

  /// No description provided for @connectQuestion2.
  ///
  /// In en, this message translates to:
  /// **'How have you seen God working in your life recently?'**
  String get connectQuestion2;

  /// No description provided for @connectQuestion3.
  ///
  /// In en, this message translates to:
  /// **'What is one challenge you are currently facing?'**
  String get connectQuestion3;

  /// No description provided for @mentorNotes.
  ///
  /// In en, this message translates to:
  /// **'MENTOR NOTES'**
  String get mentorNotes;

  /// No description provided for @mentorNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Write down key points, prayer requests, or thoughts from your discussion...'**
  String get mentorNotesHint;

  /// No description provided for @backToCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check-In'**
  String get backToCheckIn;

  /// No description provided for @goToDiscover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get goToDiscover;

  /// No description provided for @discoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get discoverTitle;

  /// No description provided for @discoverReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'SCRIPTURE REFERENCE: MATTHEW 4:18–22'**
  String get discoverReferenceLabel;

  /// No description provided for @discoverDescription.
  ///
  /// In en, this message translates to:
  /// **'Use the scripture reading to focus your intentions and internal reflection as you read the passage.'**
  String get discoverDescription;

  /// No description provided for @discoverQuestion1.
  ///
  /// In en, this message translates to:
  /// **'What did Simon and Andrew leave behind to follow Jesus?'**
  String get discoverQuestion1;

  /// No description provided for @discoverQuestion2.
  ///
  /// In en, this message translates to:
  /// **'What does it mean to be a \"fisher of people\"?'**
  String get discoverQuestion2;

  /// No description provided for @discoverQuestion3.
  ///
  /// In en, this message translates to:
  /// **'What might Jesus be asking you to leave behind today?'**
  String get discoverQuestion3;

  /// No description provided for @reflectionQuestions.
  ///
  /// In en, this message translates to:
  /// **'Reflection Questions'**
  String get reflectionQuestions;

  /// No description provided for @sessionNotes.
  ///
  /// In en, this message translates to:
  /// **'Session Notes'**
  String get sessionNotes;

  /// No description provided for @addNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Add notes...'**
  String get addNotesHint;

  /// No description provided for @fullScreen.
  ///
  /// In en, this message translates to:
  /// **'FULL SCREEN'**
  String get fullScreen;

  /// No description provided for @markCompleteContinue.
  ///
  /// In en, this message translates to:
  /// **'Mark Complete & Continue'**
  String get markCompleteContinue;

  /// No description provided for @scriptureTitle.
  ///
  /// In en, this message translates to:
  /// **'Matthew 4:18–22'**
  String get scriptureTitle;

  /// No description provided for @scripturePassage.
  ///
  /// In en, this message translates to:
  /// **'As Jesus was walking beside the Sea of Galilee, he saw two brothers, Simon called Peter and his brother Andrew. They were casting a net into the lake, for they were fishermen. \"Come, follow me,\" Jesus said, \"and I will send you out to fish for people.\" At once they left their nets and followed him.'**
  String get scripturePassage;

  /// No description provided for @holyScripture.
  ///
  /// In en, this message translates to:
  /// **'HOLY SCRIPTURE'**
  String get holyScripture;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'DONE'**
  String get done;

  /// No description provided for @challengeTitle.
  ///
  /// In en, this message translates to:
  /// **'Challenge'**
  String get challengeTitle;

  /// No description provided for @challengeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Apply today\'s lesson to your life.'**
  String get challengeSubtitle;

  /// No description provided for @challengePrompt.
  ///
  /// In en, this message translates to:
  /// **'Jesus asked His disciples to leave their nets and follow Him. Is there something in your life that Jesus may be asking you to change or let go of today?'**
  String get challengePrompt;

  /// No description provided for @participantResponses.
  ///
  /// In en, this message translates to:
  /// **'PARTICIPANT RESPONSES'**
  String get participantResponses;

  /// No description provided for @yesOption.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yesOption;

  /// No description provided for @maybeOption.
  ///
  /// In en, this message translates to:
  /// **'Maybe'**
  String get maybeOption;

  /// No description provided for @noOption.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get noOption;

  /// No description provided for @challengeResponses.
  ///
  /// In en, this message translates to:
  /// **'Challenge Responses:'**
  String get challengeResponses;

  /// No description provided for @optionalReflection.
  ///
  /// In en, this message translates to:
  /// **'OPTIONAL REFLECTION'**
  String get optionalReflection;

  /// No description provided for @optionalReflectionHint.
  ///
  /// In en, this message translates to:
  /// **'Would anyone like to share why they chose their response?'**
  String get optionalReflectionHint;

  /// No description provided for @continueToStillThirsty.
  ///
  /// In en, this message translates to:
  /// **'Continue to Still Thirsty'**
  String get continueToStillThirsty;

  /// No description provided for @backToDiscover.
  ///
  /// In en, this message translates to:
  /// **'Back to Discover'**
  String get backToDiscover;

  /// No description provided for @stillThirstyTitle.
  ///
  /// In en, this message translates to:
  /// **'Still Thirsty'**
  String get stillThirstyTitle;

  /// No description provided for @stillThirstySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore additional Bible verses for deeper reflection.'**
  String get stillThirstySubtitle;

  /// No description provided for @todayScripture.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S SCRIPTURE'**
  String get todayScripture;

  /// No description provided for @scriptureMatthew1624.
  ///
  /// In en, this message translates to:
  /// **'Matthew 16:24'**
  String get scriptureMatthew1624;

  /// No description provided for @scriptureMatthew1624Subtitle.
  ///
  /// In en, this message translates to:
  /// **'The Cost of Discipleship'**
  String get scriptureMatthew1624Subtitle;

  /// No description provided for @scriptureMatthew281820.
  ///
  /// In en, this message translates to:
  /// **'Matthew 28:18-20'**
  String get scriptureMatthew281820;

  /// No description provided for @scriptureMatthew281820Subtitle.
  ///
  /// In en, this message translates to:
  /// **'The Great Commission'**
  String get scriptureMatthew281820Subtitle;

  /// No description provided for @scriptureJohn1335.
  ///
  /// In en, this message translates to:
  /// **'John 13:35'**
  String get scriptureJohn1335;

  /// No description provided for @scriptureJohn1335Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Love for One Another'**
  String get scriptureJohn1335Subtitle;

  /// No description provided for @scriptureJohn158.
  ///
  /// In en, this message translates to:
  /// **'John 15:8'**
  String get scriptureJohn158;

  /// No description provided for @scriptureJohn158Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Bearing Much Fruit'**
  String get scriptureJohn158Subtitle;

  /// No description provided for @flockVideoResponse.
  ///
  /// In en, this message translates to:
  /// **'FLOCK VIDEO RESPONSE'**
  String get flockVideoResponse;

  /// No description provided for @flockVideoResponseDesc.
  ///
  /// In en, this message translates to:
  /// **'Record a short video with your group sharing reflections from today\'s lesson.'**
  String get flockVideoResponseDesc;

  /// No description provided for @recordGroupResponse.
  ///
  /// In en, this message translates to:
  /// **'Record Group Response'**
  String get recordGroupResponse;

  /// No description provided for @captureMomentWithFlock.
  ///
  /// In en, this message translates to:
  /// **'Capture the moment with your flock'**
  String get captureMomentWithFlock;

  /// No description provided for @startRecording.
  ///
  /// In en, this message translates to:
  /// **'Start Recording'**
  String get startRecording;

  /// No description provided for @deeperReflection.
  ///
  /// In en, this message translates to:
  /// **'DEEPER REFLECTION'**
  String get deeperReflection;

  /// No description provided for @deeperReflectionQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which verse speaks to you the most today?'**
  String get deeperReflectionQuestion;

  /// No description provided for @deeperReflectionHint.
  ///
  /// In en, this message translates to:
  /// **'Write your reflections here...'**
  String get deeperReflectionHint;

  /// No description provided for @finishTodaysSession.
  ///
  /// In en, this message translates to:
  /// **'Finish Today\'s Session'**
  String get finishTodaysSession;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @enterFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get enterFullName;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @chooseUsername.
  ///
  /// In en, this message translates to:
  /// **'Choose a username'**
  String get chooseUsername;

  /// No description provided for @usernameAvailable.
  ///
  /// In en, this message translates to:
  /// **'✓ Username available'**
  String get usernameAvailable;

  /// No description provided for @usernameAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'✗ Username already exists'**
  String get usernameAlreadyExists;

  /// No description provided for @usernameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Username must be 3-20 chars (letters, numbers, _, .)'**
  String get usernameInvalid;

  /// No description provided for @agreeToTerms.
  ///
  /// In en, this message translates to:
  /// **'I agree to the '**
  String get agreeToTerms;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsAndConditions;

  /// No description provided for @and.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get and;

  /// No description provided for @acceptTermsError.
  ///
  /// In en, this message translates to:
  /// **'You must accept the Terms & Conditions to sign up'**
  String get acceptTermsError;

  /// No description provided for @levelDescSeeker.
  ///
  /// In en, this message translates to:
  /// **'Beginning the journey of faith and discovering God\'s truth.'**
  String get levelDescSeeker;

  /// No description provided for @levelDescApprentice.
  ///
  /// In en, this message translates to:
  /// **'Learning the ways of Jesus and building spiritual habits.'**
  String get levelDescApprentice;

  /// No description provided for @levelDescExplorer.
  ///
  /// In en, this message translates to:
  /// **'Diving deeper into Scripture and understanding God\'s Word.'**
  String get levelDescExplorer;

  /// No description provided for @levelDescPathfinder.
  ///
  /// In en, this message translates to:
  /// **'Learning to apply biblical principles in everyday life.'**
  String get levelDescPathfinder;

  /// No description provided for @levelDescBuilder.
  ///
  /// In en, this message translates to:
  /// **'Strengthening faith foundations and encouraging others.'**
  String get levelDescBuilder;

  /// No description provided for @levelDescPioneer.
  ///
  /// In en, this message translates to:
  /// **'Taking initiative in spiritual growth and discipleship.'**
  String get levelDescPioneer;

  /// No description provided for @levelDescTrailblazer.
  ///
  /// In en, this message translates to:
  /// **'Leading by example and helping others follow Christ.'**
  String get levelDescTrailblazer;

  /// No description provided for @levelDescGuardian.
  ///
  /// In en, this message translates to:
  /// **'Protecting and nurturing the spiritual growth of the group.'**
  String get levelDescGuardian;

  /// No description provided for @levelDescAmbassador.
  ///
  /// In en, this message translates to:
  /// **'Representing Christ through actions, character, and service.'**
  String get levelDescAmbassador;

  /// No description provided for @levelDescGuide.
  ///
  /// In en, this message translates to:
  /// **'Helping others navigate their discipleship journey.'**
  String get levelDescGuide;

  /// No description provided for @levelDescChampion.
  ///
  /// In en, this message translates to:
  /// **'Encouraging, equipping, and inspiring fellow believers.'**
  String get levelDescChampion;

  /// No description provided for @levelDescLightBearer.
  ///
  /// In en, this message translates to:
  /// **'Serving as a mature mentor and multiplying disciples.'**
  String get levelDescLightBearer;

  /// No description provided for @mentorProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Mentor Profile'**
  String get mentorProfileTitle;

  /// No description provided for @mentorRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Mentor / Light Bearer'**
  String get mentorRoleLabel;

  /// No description provided for @journeySummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Journey Summary'**
  String get journeySummaryTitle;

  /// No description provided for @weeksCompleted.
  ///
  /// In en, this message translates to:
  /// **'Weeks Completed'**
  String get weeksCompleted;

  /// No description provided for @disciplesMentored.
  ///
  /// In en, this message translates to:
  /// **'Disciples Mentored'**
  String get disciplesMentored;

  /// No description provided for @familiesConnected.
  ///
  /// In en, this message translates to:
  /// **'Families Connected'**
  String get familiesConnected;

  /// No description provided for @announcementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get announcementsTitle;

  /// No description provided for @newTrainingAvailable.
  ///
  /// In en, this message translates to:
  /// **'New Training Available'**
  String get newTrainingAvailable;

  /// No description provided for @communityPrayer.
  ///
  /// In en, this message translates to:
  /// **'Community Prayer'**
  String get communityPrayer;

  /// No description provided for @mentorRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Mentor Role'**
  String get mentorRoleTitle;

  /// No description provided for @mentorRole1.
  ///
  /// In en, this message translates to:
  /// **'Lead discipleship groups'**
  String get mentorRole1;

  /// No description provided for @mentorRole2.
  ///
  /// In en, this message translates to:
  /// **'Guide 12-week journey'**
  String get mentorRole2;

  /// No description provided for @mentorRole3.
  ///
  /// In en, this message translates to:
  /// **'Mentor families'**
  String get mentorRole3;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @updateMentorProfile.
  ///
  /// In en, this message translates to:
  /// **'Update Mentor Profile'**
  String get updateMentorProfile;

  /// No description provided for @helpAndSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpAndSupport;

  /// No description provided for @feedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedback;

  /// No description provided for @feedbackShareAction.
  ///
  /// In en, this message translates to:
  /// **'Share feedback'**
  String get feedbackShareAction;

  /// No description provided for @feedbackShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Your Feedback'**
  String get feedbackShareTitle;

  /// No description provided for @feedbackIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'We\'d love to hear from you!'**
  String get feedbackIntroTitle;

  /// No description provided for @feedbackIntroDescription.
  ///
  /// In en, this message translates to:
  /// **'Your feedback helps us make In Discipleship better.'**
  String get feedbackIntroDescription;

  /// No description provided for @feedbackExperienceQuestion.
  ///
  /// In en, this message translates to:
  /// **'How was your experience?'**
  String get feedbackExperienceQuestion;

  /// No description provided for @feedbackRatingVeryPoor.
  ///
  /// In en, this message translates to:
  /// **'Very poor'**
  String get feedbackRatingVeryPoor;

  /// No description provided for @feedbackRatingPoor.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get feedbackRatingPoor;

  /// No description provided for @feedbackRatingOkay.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get feedbackRatingOkay;

  /// No description provided for @feedbackRatingGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get feedbackRatingGood;

  /// No description provided for @feedbackRatingExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get feedbackRatingExcellent;

  /// No description provided for @feedbackTopicQuestion.
  ///
  /// In en, this message translates to:
  /// **'What is your feedback about?'**
  String get feedbackTopicQuestion;

  /// No description provided for @feedbackCategoryAppExperience.
  ///
  /// In en, this message translates to:
  /// **'App experience'**
  String get feedbackCategoryAppExperience;

  /// No description provided for @feedbackCategoryBibleLessons.
  ///
  /// In en, this message translates to:
  /// **'Bible lessons'**
  String get feedbackCategoryBibleLessons;

  /// No description provided for @feedbackCategoryMentorExperience.
  ///
  /// In en, this message translates to:
  /// **'Mentor experience'**
  String get feedbackCategoryMentorExperience;

  /// No description provided for @feedbackCategoryTechnicalIssue.
  ///
  /// In en, this message translates to:
  /// **'Technical issue'**
  String get feedbackCategoryTechnicalIssue;

  /// No description provided for @feedbackCategoryOtherSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Other suggestions'**
  String get feedbackCategoryOtherSuggestions;

  /// No description provided for @feedbackDetailsQuestion.
  ///
  /// In en, this message translates to:
  /// **'Tell us more'**
  String get feedbackDetailsQuestion;

  /// No description provided for @feedbackDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Write your feedback here...'**
  String get feedbackDetailsHint;

  /// No description provided for @feedbackSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Submit Feedback'**
  String get feedbackSubmitButton;

  /// No description provided for @feedbackRatingRequired.
  ///
  /// In en, this message translates to:
  /// **'Please rate your experience.'**
  String get feedbackRatingRequired;

  /// No description provided for @feedbackCategoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Please choose a feedback topic.'**
  String get feedbackCategoryRequired;

  /// No description provided for @feedbackDetailsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your feedback.'**
  String get feedbackDetailsRequired;

  /// No description provided for @feedbackSubmitSuccess.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your feedback!'**
  String get feedbackSubmitSuccess;

  /// No description provided for @feedbackSubmitError.
  ///
  /// In en, this message translates to:
  /// **'Could not submit feedback: {error}'**
  String feedbackSubmitError(String error);

  /// No description provided for @feedbackSignInRequired.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again before sending feedback.'**
  String get feedbackSignInRequired;

  /// No description provided for @feedbackProfileRequired.
  ///
  /// In en, this message translates to:
  /// **'Your profile name and username could not be loaded. Please try again.'**
  String get feedbackProfileRequired;

  /// No description provided for @feedbackProfileLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your profile. Please try again.'**
  String get feedbackProfileLoadError;

  /// No description provided for @feedbackRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get feedbackRetry;

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTitle;

  /// No description provided for @notesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your Connect and Session notes will appear here.'**
  String get notesEmpty;

  /// No description provided for @notesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load your notes or lesson progress.'**
  String get notesLoadError;

  /// No description provided for @notesConnectLabel.
  ///
  /// In en, this message translates to:
  /// **'Connect Notes'**
  String get notesConnectLabel;

  /// No description provided for @notesSessionLabel.
  ///
  /// In en, this message translates to:
  /// **'Session Notes'**
  String get notesSessionLabel;

  /// No description provided for @notesNoEntry.
  ///
  /// In en, this message translates to:
  /// **'No notes have been saved for this lesson yet.'**
  String get notesNoEntry;

  /// No description provided for @notesActions.
  ///
  /// In en, this message translates to:
  /// **'Note actions'**
  String get notesActions;

  /// No description provided for @notesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get notesEdit;

  /// No description provided for @notesDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get notesDelete;

  /// No description provided for @notesCompletedReadOnly.
  ///
  /// In en, this message translates to:
  /// **'This lesson is complete. These notes are read-only.'**
  String get notesCompletedReadOnly;

  /// No description provided for @notesCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get notesCancel;

  /// No description provided for @notesSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get notesSave;

  /// No description provided for @notesDeleteConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete this note? This action cannot be undone.'**
  String get notesDeleteConfirmation;

  /// No description provided for @notesUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Could not update note'**
  String get notesUpdateError;

  /// No description provided for @notesDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Could not delete note'**
  String get notesDeleteError;

  /// No description provided for @notesRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get notesRetry;

  /// No description provided for @appInformation.
  ///
  /// In en, this message translates to:
  /// **'App Information'**
  String get appInformation;

  /// No description provided for @announcementsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Messages from the In Discipleship team'**
  String get announcementsSubtitle;

  /// No description provided for @viewAllMessages.
  ///
  /// In en, this message translates to:
  /// **'VIEW ALL MESSAGES'**
  String get viewAllMessages;

  /// No description provided for @trainingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check out the latest discipleship resources'**
  String get trainingSubtitle;

  /// No description provided for @prayerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join us for the global prayer gathering'**
  String get prayerSubtitle;

  /// No description provided for @hoursAgo2.
  ///
  /// In en, this message translates to:
  /// **'2 hours ago'**
  String get hoursAgo2;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @communityHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get communityHeaderTitle;

  /// No description provided for @communityHeaderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'People walking this journey with you.'**
  String get communityHeaderSubtitle;

  /// No description provided for @communityImpactMentorsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mentors completed week'**
  String get communityImpactMentorsCompleted;

  /// No description provided for @communityImpactMentorsNear.
  ///
  /// In en, this message translates to:
  /// **'Mentors near you'**
  String get communityImpactMentorsNear;

  /// No description provided for @communityImpactActiveDisciples.
  ///
  /// In en, this message translates to:
  /// **'Active disciples today'**
  String get communityImpactActiveDisciples;

  /// No description provided for @communityElijahFamilies.
  ///
  /// In en, this message translates to:
  /// **'Elijah Families'**
  String get communityElijahFamilies;

  /// No description provided for @communityElishaPeople.
  ///
  /// In en, this message translates to:
  /// **'Elisha People'**
  String get communityElishaPeople;

  /// No description provided for @communityFeaturedVideo.
  ///
  /// In en, this message translates to:
  /// **'Featured Video'**
  String get communityFeaturedVideo;

  /// No description provided for @communityActivity.
  ///
  /// In en, this message translates to:
  /// **'Community Activity'**
  String get communityActivity;

  /// No description provided for @communityMentorsNearYou.
  ///
  /// In en, this message translates to:
  /// **'Mentors Near You'**
  String get communityMentorsNearYou;

  /// No description provided for @communityNewsEvents.
  ///
  /// In en, this message translates to:
  /// **'News & Events'**
  String get communityNewsEvents;

  /// No description provided for @communityPrayTogether.
  ///
  /// In en, this message translates to:
  /// **'Pray Together'**
  String get communityPrayTogether;

  /// No description provided for @communityPrayTogetherSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join your flock in prayer during the weekend.'**
  String get communityPrayTogetherSubtitle;

  /// No description provided for @communityStartWeekendPrayer.
  ///
  /// In en, this message translates to:
  /// **'Start Weekend Prayer Session'**
  String get communityStartWeekendPrayer;

  /// No description provided for @communityMembersAvailable.
  ///
  /// In en, this message translates to:
  /// **'members available to join'**
  String get communityMembersAvailable;

  /// No description provided for @communityViewAllEvents.
  ///
  /// In en, this message translates to:
  /// **'View All Events'**
  String get communityViewAllEvents;

  /// No description provided for @communityViewAllFlockMembers.
  ///
  /// In en, this message translates to:
  /// **'View all elisha people'**
  String get communityViewAllFlockMembers;

  /// No description provided for @communityViewFamilies.
  ///
  /// In en, this message translates to:
  /// **'View Families'**
  String get communityViewFamilies;

  /// No description provided for @communityViewDisciples.
  ///
  /// In en, this message translates to:
  /// **'View Disciples'**
  String get communityViewDisciples;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @passwordUpdateComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Password update functionality coming soon.'**
  String get passwordUpdateComingSoon;

  /// No description provided for @profileUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdatedSuccessfully;

  /// No description provided for @updateMentorProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Mentor Profile'**
  String get updateMentorProfileTitle;

  /// No description provided for @mentorTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get mentorTitleLabel;

  /// No description provided for @languagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get languagesLabel;

  /// No description provided for @yearsOfExperienceLabel.
  ///
  /// In en, this message translates to:
  /// **'Years of Experience'**
  String get yearsOfExperienceLabel;

  /// No description provided for @aboutYourselfLabel.
  ///
  /// In en, this message translates to:
  /// **'About Yourself'**
  String get aboutYourselfLabel;

  /// No description provided for @regionLabel.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get regionLabel;

  /// No description provided for @countryLabel.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get countryLabel;

  /// No description provided for @dailyAvailableTimingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily Available Timings'**
  String get dailyAvailableTimingsLabel;

  /// No description provided for @mentorProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Mentor profile updated successfully.'**
  String get mentorProfileUpdated;

  /// No description provided for @selectLanguagesHint.
  ///
  /// In en, this message translates to:
  /// **'Select languages'**
  String get selectLanguagesHint;

  /// No description provided for @addTimeSlot.
  ///
  /// In en, this message translates to:
  /// **'Add Time Slot'**
  String get addTimeSlot;

  /// No description provided for @startTime.
  ///
  /// In en, this message translates to:
  /// **'Start Time'**
  String get startTime;

  /// No description provided for @endTime.
  ///
  /// In en, this message translates to:
  /// **'End Time'**
  String get endTime;

  /// No description provided for @aboutYourselfHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us a bit about yourself (300-500 characters)...'**
  String get aboutYourselfHint;

  /// No description provided for @passwordSameAsOld.
  ///
  /// In en, this message translates to:
  /// **'New password cannot be the same as your current password.'**
  String get passwordSameAsOld;

  /// No description provided for @videoPlaceholderTitle.
  ///
  /// In en, this message translates to:
  /// **'Title Here'**
  String get videoPlaceholderTitle;

  /// No description provided for @videoPlaceholderDesc.
  ///
  /// In en, this message translates to:
  /// **'Description Here'**
  String get videoPlaceholderDesc;

  /// No description provided for @eventWorkshopTitle.
  ///
  /// In en, this message translates to:
  /// **'Discipleship Workshop'**
  String get eventWorkshopTitle;

  /// No description provided for @eventWorkshopTime.
  ///
  /// In en, this message translates to:
  /// **'Main Campus • 10:00 AM'**
  String get eventWorkshopTime;

  /// No description provided for @eventPrayerTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer Gathering'**
  String get eventPrayerTitle;

  /// No description provided for @eventPrayerTime.
  ///
  /// In en, this message translates to:
  /// **'Online • 7:00 PM'**
  String get eventPrayerTime;

  /// No description provided for @eventTrainingTitle.
  ///
  /// In en, this message translates to:
  /// **'Training Session'**
  String get eventTrainingTitle;

  /// No description provided for @eventTrainingTime.
  ///
  /// In en, this message translates to:
  /// **'Room 104 • 6:30 PM'**
  String get eventTrainingTime;

  /// No description provided for @yourNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'YOUR NOTES'**
  String get yourNotesTitle;

  /// No description provided for @anyClearLabel.
  ///
  /// In en, this message translates to:
  /// **'Any (Clear)'**
  String get anyClearLabel;

  /// No description provided for @errorSelectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one language'**
  String get errorSelectLanguage;

  /// No description provided for @errorAddTiming.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one available timing'**
  String get errorAddTiming;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String errorGeneric(String error);

  /// No description provided for @errorLoadingProfile.
  ///
  /// In en, this message translates to:
  /// **'Error loading profile: {error}'**
  String errorLoadingProfile(String error);

  /// No description provided for @comingSoonLabel.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get comingSoonLabel;

  /// Security question 1
  ///
  /// In en, this message translates to:
  /// **'What is the name of your favourite teacher?'**
  String get security_q1;

  /// Security question 2
  ///
  /// In en, this message translates to:
  /// **'What was your favourite subject in school?'**
  String get security_q2;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordDesc.
  ///
  /// In en, this message translates to:
  /// **'Please enter your username to reset your password.'**
  String get forgotPasswordDesc;

  /// No description provided for @accountNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find an account with that username.'**
  String get accountNotFound;

  /// No description provided for @accountNotFoundDesc.
  ///
  /// In en, this message translates to:
  /// **'If you\'re new here, create an account to begin your discipleship journey.'**
  String get accountNotFoundDesc;

  /// No description provided for @verifyIdentity.
  ///
  /// In en, this message translates to:
  /// **'Verify Identity'**
  String get verifyIdentity;

  /// No description provided for @verifyIdentityDesc.
  ///
  /// In en, this message translates to:
  /// **'Please answer your security questions to reset your password.'**
  String get verifyIdentityDesc;

  /// No description provided for @verifyIdentityFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t verify your identity using the answers provided.'**
  String get verifyIdentityFailed;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @resetPasswordDesc.
  ///
  /// In en, this message translates to:
  /// **'Please enter your new password below.'**
  String get resetPasswordDesc;

  /// No description provided for @updatePassword.
  ///
  /// In en, this message translates to:
  /// **'Update Password'**
  String get updatePassword;

  /// No description provided for @passwordCannotBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Password cannot be empty.'**
  String get passwordCannotBeEmpty;

  /// No description provided for @passwordUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password updated successfully.'**
  String get passwordUpdatedSuccess;

  /// No description provided for @failedToUpdatePassword.
  ///
  /// In en, this message translates to:
  /// **'Failed to update password'**
  String get failedToUpdatePassword;

  /// No description provided for @oneOrMoreAnswersIncorrect.
  ///
  /// In en, this message translates to:
  /// **'One or more answers are incorrect. Please try again.'**
  String get oneOrMoreAnswersIncorrect;

  /// No description provided for @tooManyFailedAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Please try again in 15 minute(s).'**
  String get tooManyFailedAttempts;

  /// No description provided for @enterUsername.
  ///
  /// In en, this message translates to:
  /// **'Enter your username'**
  String get enterUsername;

  /// No description provided for @createAccountBtn.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccountBtn;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to Sign In'**
  String get backToSignIn;

  /// No description provided for @continueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueBtn;

  /// No description provided for @verifyAnswersBtn.
  ///
  /// In en, this message translates to:
  /// **'Verify Answers'**
  String get verifyAnswersBtn;

  /// No description provided for @yourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get yourAnswer;

  /// No description provided for @invitesTitle.
  ///
  /// In en, this message translates to:
  /// **'Invites'**
  String get invitesTitle;

  /// No description provided for @pendingTab.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pendingTab;

  /// No description provided for @acceptedTab.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get acceptedTab;

  /// No description provided for @rejectedTab.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejectedTab;

  /// No description provided for @noPendingInvitations.
  ///
  /// In en, this message translates to:
  /// **'No Pending Invitations'**
  String get noPendingInvitations;

  /// No description provided for @noPendingInvitationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When disciples send mentor requests, they\'ll appear here for your review.'**
  String get noPendingInvitationsSubtitle;

  /// No description provided for @noAcceptedDisciples.
  ///
  /// In en, this message translates to:
  /// **'No Accepted Disciples'**
  String get noAcceptedDisciples;

  /// No description provided for @noRejectedRequests.
  ///
  /// In en, this message translates to:
  /// **'No Rejected Requests'**
  String get noRejectedRequests;

  /// No description provided for @invitesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review and manage disciple mentor requests.'**
  String get invitesSubtitle;

  /// No description provided for @noAcceptedDisciplesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accepted mentor requests will appear here.'**
  String get noAcceptedDisciplesSubtitle;

  /// No description provided for @noRejectedRequestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Rejected mentor requests will appear here.'**
  String get noRejectedRequestsSubtitle;

  /// No description provided for @acceptBtnLabel.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get acceptBtnLabel;

  /// No description provided for @rejectBtnLabel.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectBtnLabel;

  /// No description provided for @viewProfileBtnLabel.
  ///
  /// In en, this message translates to:
  /// **'View Profile'**
  String get viewProfileBtnLabel;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember Me'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @orText.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get orText;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @countryAsterisk.
  ///
  /// In en, this message translates to:
  /// **'COUNTRY *'**
  String get countryAsterisk;

  /// No description provided for @selectYourCountry.
  ///
  /// In en, this message translates to:
  /// **'Select your country'**
  String get selectYourCountry;

  /// No description provided for @welcomeName.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String welcomeName(Object name);

  /// No description provided for @welcomeMentor.
  ///
  /// In en, this message translates to:
  /// **'Welcome, Mentor'**
  String get welcomeMentor;

  /// No description provided for @areYouAvailableToday.
  ///
  /// In en, this message translates to:
  /// **'Are you available today?'**
  String get areYouAvailableToday;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @disciplesSeeAvailable.
  ///
  /// In en, this message translates to:
  /// **'Your disciples can see you\'re available today.'**
  String get disciplesSeeAvailable;

  /// No description provided for @disciplesSeeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your disciples will know you\'re unavailable today.'**
  String get disciplesSeeUnavailable;

  /// No description provided for @failedUpdateAvailability.
  ///
  /// In en, this message translates to:
  /// **'Failed to update availability status.'**
  String get failedUpdateAvailability;

  /// No description provided for @failedLoadStatus.
  ///
  /// In en, this message translates to:
  /// **'Failed to load status'**
  String get failedLoadStatus;

  /// No description provided for @failedLoadFamilies.
  ///
  /// In en, this message translates to:
  /// **'Failed to load families. Please try again.'**
  String get failedLoadFamilies;

  /// No description provided for @noFamiliesAssigned.
  ///
  /// In en, this message translates to:
  /// **'No families are assigned to you yet.'**
  String get noFamiliesAssigned;

  /// No description provided for @elijahFamiliesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Elijah Families'**
  String elijahFamiliesCount(Object count);

  /// No description provided for @organizeDisciplesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Organize your disciples into mentorship groups.'**
  String get organizeDisciplesSubtitle;

  /// No description provided for @disciplesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Disciples'**
  String disciplesCount(Object count);

  /// No description provided for @failedLoadDisciples.
  ///
  /// In en, this message translates to:
  /// **'Failed to load disciples. Please try again.'**
  String get failedLoadDisciples;

  /// No description provided for @noDisciplesAssigned.
  ///
  /// In en, this message translates to:
  /// **'No disciples are assigned to you yet.'**
  String get noDisciplesAssigned;

  /// No description provided for @weekDayFormat.
  ///
  /// In en, this message translates to:
  /// **'Week {week} • Day {day}'**
  String weekDayFormat(Object week, Object day);

  /// No description provided for @familyNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Family: {familyName}'**
  String familyNameLabel(Object familyName);

  /// No description provided for @noElijahFamilyAssigned.
  ///
  /// In en, this message translates to:
  /// **'No Elijah Family Assigned'**
  String get noElijahFamilyAssigned;

  /// No description provided for @failedLoadCommunity.
  ///
  /// In en, this message translates to:
  /// **'Failed to load community summary. Please try again.'**
  String get failedLoadCommunity;

  /// No description provided for @noCommunityInformation.
  ///
  /// In en, this message translates to:
  /// **'Community information will appear once your mentor community is available.'**
  String get noCommunityInformation;

  /// No description provided for @clearNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Notifications?'**
  String get clearNotificationsTitle;

  /// No description provided for @clearNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'This will remove all notifications from your notification list. This action cannot be undone.'**
  String get clearNotificationsDesc;

  /// No description provided for @clearBtn.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearBtn;

  /// No description provided for @markAllAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark All as Read'**
  String get markAllAsRead;

  /// No description provided for @clearAllNotifications.
  ///
  /// In en, this message translates to:
  /// **'Clear All Notifications'**
  String get clearAllNotifications;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotifications;

  /// No description provided for @errorLoadingNotifications.
  ///
  /// In en, this message translates to:
  /// **'Error loading notifications'**
  String get errorLoadingNotifications;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @minAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min ago'**
  String minAgo(Object minutes);

  /// No description provided for @hourAgo.
  ///
  /// In en, this message translates to:
  /// **'{hours} hour ago'**
  String hourAgo(Object hours);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours ago'**
  String hoursAgo(Object hours);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String daysAgo(Object days);

  /// No description provided for @notifMentorRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Mentor Request'**
  String get notifMentorRequestTitle;

  /// No description provided for @requestedToBeMentor.
  ///
  /// In en, this message translates to:
  /// **'requested you to be their mentor.'**
  String get requestedToBeMentor;

  /// No description provided for @requestedAsMentorFor.
  ///
  /// In en, this message translates to:
  /// **'requested you as a mentor for'**
  String get requestedAsMentorFor;

  /// No description provided for @navTeach.
  ///
  /// In en, this message translates to:
  /// **'Teach'**
  String get navTeach;

  /// No description provided for @yourElijahFamilies.
  ///
  /// In en, this message translates to:
  /// **'Your Elijah Families'**
  String get yourElijahFamilies;

  /// No description provided for @noElijahFamiliesYet.
  ///
  /// In en, this message translates to:
  /// **'You do not have any Elijah Families yet.'**
  String get noElijahFamiliesYet;

  /// No description provided for @noMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet.'**
  String get noMessagesYet;

  /// No description provided for @introVideoUrl.
  ///
  /// In en, this message translates to:
  /// **'https://youtu.be/Mft1_T87ytk?si=vamq8AnVy1Llqa3I'**
  String get introVideoUrl;

  /// No description provided for @journeyNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Journey Not Started'**
  String get journeyNotStarted;

  /// No description provided for @letsBeginYourDiscipleshipJourney.
  ///
  /// In en, this message translates to:
  /// **'Let\'s begin your discipleship journey!'**
  String get letsBeginYourDiscipleshipJourney;

  /// No description provided for @journeyCompleted.
  ///
  /// In en, this message translates to:
  /// **'Journey Completed'**
  String get journeyCompleted;

  /// No description provided for @congratulationsOnCompletingYourDiscipleshipJourney.
  ///
  /// In en, this message translates to:
  /// **'Congratulations on completing your discipleship journey!'**
  String get congratulationsOnCompletingYourDiscipleshipJourney;

  /// No description provided for @weekInProgress.
  ///
  /// In en, this message translates to:
  /// **'Week {weekNumber} In Progress'**
  String weekInProgress(int weekNumber);

  /// No description provided for @keepGrowingInYourDiscipleshipJourney.
  ///
  /// In en, this message translates to:
  /// **'Keep growing in your discipleship journey!'**
  String get keepGrowingInYourDiscipleshipJourney;

  /// No description provided for @letsBeginYourDiscipleshipJourneyComplete5Lessons.
  ///
  /// In en, this message translates to:
  /// **'Let\'s begin your discipleship journey! Complete 5 lessons to unlock your weekly reflection'**
  String get letsBeginYourDiscipleshipJourneyComplete5Lessons;

  /// No description provided for @amazingWorkFinishedAllLessons.
  ///
  /// In en, this message translates to:
  /// **'Amazing work! You have finished all lessons for the discipleship program.'**
  String get amazingWorkFinishedAllLessons;

  /// No description provided for @youreDoingGreatCompleteMoreLessons.
  ///
  /// In en, this message translates to:
  /// **'You\'re doing great! Complete {remainingLessons} more lessons to unlock your weekly reflection'**
  String youreDoingGreatCompleteMoreLessons(int remainingLessons);

  /// No description provided for @changeReminders.
  ///
  /// In en, this message translates to:
  /// **'Change Reminders'**
  String get changeReminders;

  /// No description provided for @changeRole.
  ///
  /// In en, this message translates to:
  /// **'Change Role'**
  String get changeRole;

  /// No description provided for @changeMentor.
  ///
  /// In en, this message translates to:
  /// **'Change Mentor'**
  String get changeMentor;

  /// No description provided for @changeMentorQuestion.
  ///
  /// In en, this message translates to:
  /// **'Change Mentor?'**
  String get changeMentorQuestion;

  /// No description provided for @reminderSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder Settings'**
  String get reminderSettingsTitle;

  /// No description provided for @prayerReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer Reminder'**
  String get prayerReminderTitle;

  /// No description provided for @prayerReminderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Receive a daily reminder to spend time in prayer.'**
  String get prayerReminderSubtitle;

  /// No description provided for @useAdminDefault.
  ///
  /// In en, this message translates to:
  /// **'Use Admin Default'**
  String get useAdminDefault;

  /// No description provided for @timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeLabel;

  /// No description provided for @dailyLessonReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Lesson Reminder'**
  String get dailyLessonReminderTitle;

  /// No description provided for @dailyLessonReminderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Receive a reminder to complete today\'s lesson.'**
  String get dailyLessonReminderSubtitle;

  /// No description provided for @failedToSave.
  ///
  /// In en, this message translates to:
  /// **'Failed to save settings'**
  String get failedToSave;

  /// No description provided for @finishLessonWarning.
  ///
  /// In en, this message translates to:
  /// **'Finish today\'s lesson before changing your role.\n\nYour progress will remain safe.'**
  String get finishLessonWarning;

  /// No description provided for @withMentorRole.
  ///
  /// In en, this message translates to:
  /// **'With Mentor'**
  String get withMentorRole;

  /// No description provided for @withMentorDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete your discipleship journey with the guidance of a mentor.'**
  String get withMentorDescription;

  /// No description provided for @withoutMentorRole.
  ///
  /// In en, this message translates to:
  /// **'Without Mentor'**
  String get withoutMentorRole;

  /// No description provided for @withoutMentorDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete your discipleship journey independently.'**
  String get withoutMentorDescription;

  /// No description provided for @leaveMentorTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave your current mentor?'**
  String get leaveMentorTitle;

  /// No description provided for @leaveMentorDescription.
  ///
  /// In en, this message translates to:
  /// **'Switching to the \"Without Mentor\" role will remove your mentor relationship. You can choose another mentor later if you switch back.'**
  String get leaveMentorDescription;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @leaveMentorButton.
  ///
  /// In en, this message translates to:
  /// **'Leave Mentor'**
  String get leaveMentorButton;

  /// No description provided for @currentRole.
  ///
  /// In en, this message translates to:
  /// **'Current Role'**
  String get currentRole;

  /// No description provided for @selectButton.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectButton;

  /// No description provided for @filterTimings.
  ///
  /// In en, this message translates to:
  /// **'Timings'**
  String get filterTimings;

  /// No description provided for @filterAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get filterAvailable;

  /// No description provided for @filterOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get filterOffline;

  /// No description provided for @statusOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get statusOnline;

  /// No description provided for @statusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get statusOffline;

  /// No description provided for @statusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get statusConnected;

  /// No description provided for @viewProfile.
  ///
  /// In en, this message translates to:
  /// **'View Profile'**
  String get viewProfile;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageTelugu.
  ///
  /// In en, this message translates to:
  /// **'Telugu'**
  String get languageTelugu;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get languageHindi;

  /// No description provided for @languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get languageSpanish;

  /// No description provided for @languageFrench.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get languageFrench;

  /// No description provided for @roleSenior.
  ///
  /// In en, this message translates to:
  /// **'Senior'**
  String get roleSenior;

  /// No description provided for @rolePeer.
  ///
  /// In en, this message translates to:
  /// **'Peer'**
  String get rolePeer;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'de', 'en', 'es', 'fr', 'hi', 'it', 'ja', 'ko', 'pt', 'te', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'de': return AppLocalizationsDe();
    case 'en': return AppLocalizationsEn();
    case 'es': return AppLocalizationsEs();
    case 'fr': return AppLocalizationsFr();
    case 'hi': return AppLocalizationsHi();
    case 'it': return AppLocalizationsIt();
    case 'ja': return AppLocalizationsJa();
    case 'ko': return AppLocalizationsKo();
    case 'pt': return AppLocalizationsPt();
    case 'te': return AppLocalizationsTe();
    case 'zh': return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
