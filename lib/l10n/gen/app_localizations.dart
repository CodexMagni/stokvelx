import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'StokvelX'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'YOUR MONEY. YOUR COMMUNITY. YOUR RULES.'**
  String get tagline;

  /// No description provided for @roleAdministrator.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get roleAdministrator;

  /// No description provided for @roleTreasurer.
  ///
  /// In en, this message translates to:
  /// **'Treasurer'**
  String get roleTreasurer;

  /// No description provided for @roleChairperson.
  ///
  /// In en, this message translates to:
  /// **'Chairperson'**
  String get roleChairperson;

  /// No description provided for @roleSecretary.
  ///
  /// In en, this message translates to:
  /// **'Secretary'**
  String get roleSecretary;

  /// No description provided for @roleMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get roleMember;

  /// No description provided for @categoryGrocery.
  ///
  /// In en, this message translates to:
  /// **'Grocery Stokvel'**
  String get categoryGrocery;

  /// No description provided for @categoryBurial.
  ///
  /// In en, this message translates to:
  /// **'Burial Society'**
  String get categoryBurial;

  /// No description provided for @categorySavings.
  ///
  /// In en, this message translates to:
  /// **'Savings Stokvel'**
  String get categorySavings;

  /// No description provided for @categoryInvestment.
  ///
  /// In en, this message translates to:
  /// **'Investment Stokvel'**
  String get categoryInvestment;

  /// No description provided for @categoryRotational.
  ///
  /// In en, this message translates to:
  /// **'Rotational Payout Stokvel'**
  String get categoryRotational;

  /// No description provided for @categorySchoolFees.
  ///
  /// In en, this message translates to:
  /// **'School Fees Stokvel'**
  String get categorySchoolFees;

  /// No description provided for @categoryProperty.
  ///
  /// In en, this message translates to:
  /// **'Property Stokvel'**
  String get categoryProperty;

  /// No description provided for @categoryHoliday.
  ///
  /// In en, this message translates to:
  /// **'Holiday Stokvel'**
  String get categoryHoliday;

  /// No description provided for @categoryEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency Support Stokvel'**
  String get categoryEmergency;

  /// No description provided for @categoryCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom Stokvel'**
  String get categoryCustom;

  /// No description provided for @frequencyWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get frequencyWeekly;

  /// No description provided for @frequencyFortnightly.
  ///
  /// In en, this message translates to:
  /// **'Fortnightly'**
  String get frequencyFortnightly;

  /// No description provided for @frequencyMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get frequencyMonthly;

  /// No description provided for @frequencyCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get frequencyCustom;

  /// No description provided for @statusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusConfirmed;

  /// No description provided for @statusPendingCheck.
  ///
  /// In en, this message translates to:
  /// **'Pending check'**
  String get statusPendingCheck;

  /// No description provided for @statusPaidOut.
  ///
  /// In en, this message translates to:
  /// **'Paid out'**
  String get statusPaidOut;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @statusWaitingToSend.
  ///
  /// In en, this message translates to:
  /// **'Waiting to send'**
  String get statusWaitingToSend;

  /// No description provided for @memberActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get memberActive;

  /// No description provided for @memberPending.
  ///
  /// In en, this message translates to:
  /// **'Pending approval'**
  String get memberPending;

  /// No description provided for @memberSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get memberSuspended;

  /// No description provided for @memberResigned.
  ///
  /// In en, this message translates to:
  /// **'Resigned'**
  String get memberResigned;

  /// No description provided for @memberRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get memberRemoved;

  /// No description provided for @proposalTypePayout.
  ///
  /// In en, this message translates to:
  /// **'Payout proposal'**
  String get proposalTypePayout;

  /// No description provided for @proposalTypeContribution.
  ///
  /// In en, this message translates to:
  /// **'Contribution change'**
  String get proposalTypeContribution;

  /// No description provided for @proposalTypeRules.
  ///
  /// In en, this message translates to:
  /// **'Rule change'**
  String get proposalTypeRules;

  /// No description provided for @proposalTypeInvestment.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get proposalTypeInvestment;

  /// No description provided for @proposalTypeLoanPolicy.
  ///
  /// In en, this message translates to:
  /// **'Loan policy'**
  String get proposalTypeLoanPolicy;

  /// No description provided for @proposalTypeExpenditure.
  ///
  /// In en, this message translates to:
  /// **'Exceptional expense'**
  String get proposalTypeExpenditure;

  /// No description provided for @signoffWaitingForVote.
  ///
  /// In en, this message translates to:
  /// **'Waiting for vote'**
  String get signoffWaitingForVote;

  /// No description provided for @signoffPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting sign-off'**
  String get signoffPending;

  /// No description provided for @signoffApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get signoffApproved;

  /// No description provided for @signoffRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get signoffRejected;

  /// No description provided for @voteApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get voteApprove;

  /// No description provided for @voteReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get voteReject;

  /// No description provided for @voteAbstain.
  ///
  /// In en, this message translates to:
  /// **'Abstain'**
  String get voteAbstain;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline or the connection dropped. Check your data or Wi-Fi and try again.'**
  String get errorNetwork;

  /// No description provided for @errorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please log in again.'**
  String get errorSessionExpired;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Only the administrator can do this.'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find that. It may have been removed.'**
  String get errorNotFound;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Some details aren\'t right. Check them and try again.'**
  String get errorValidation;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'This was already done. Refresh to see the latest.'**
  String get errorConflict;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'StokvelX is having trouble right now. Please try again in a few minutes.'**
  String get errorServer;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// No description provided for @memberAtRisk.
  ///
  /// In en, this message translates to:
  /// **'At risk · {count} missed'**
  String memberAtRisk(int count);

  /// No description provided for @durationDaysHours.
  ///
  /// In en, this message translates to:
  /// **'{days} d {hours} h'**
  String durationDaysHours(int days, int hours);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navVault.
  ///
  /// In en, this message translates to:
  /// **'Vault'**
  String get navVault;

  /// No description provided for @navCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get navCommunity;

  /// No description provided for @navLoans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get navLoans;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @contributeFabLabel.
  ///
  /// In en, this message translates to:
  /// **'Contribute to your stokvel'**
  String get contributeFabLabel;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @splashFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t start StokvelX. Check your connection and try again.'**
  String get splashFailed;

  /// No description provided for @builtInSouthAfrica.
  ///
  /// In en, this message translates to:
  /// **'Built in South Africa'**
  String get builtInSouthAfrica;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get changeLanguage;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @welcomeHeadline1.
  ///
  /// In en, this message translates to:
  /// **'Your Money.'**
  String get welcomeHeadline1;

  /// No description provided for @welcomeHeadline2.
  ///
  /// In en, this message translates to:
  /// **'Your Community.'**
  String get welcomeHeadline2;

  /// No description provided for @welcomeHeadline3.
  ///
  /// In en, this message translates to:
  /// **'Your Rules.'**
  String get welcomeHeadline3;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Run your stokvel with clear records, fair votes and contributions every member can see.'**
  String get welcomeBody;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// No description provided for @joinWithCode.
  ///
  /// In en, this message translates to:
  /// **'Join a group with a 5-digit code'**
  String get joinWithCode;

  /// No description provided for @sampleGroupName.
  ///
  /// In en, this message translates to:
  /// **'Ubuntu Savings Circle'**
  String get sampleGroupName;

  /// No description provided for @groupVault.
  ///
  /// In en, this message translates to:
  /// **'Group vault'**
  String get groupVault;

  /// No description provided for @languageComingSoon.
  ///
  /// In en, this message translates to:
  /// **'{language} is coming soon. StokvelX is in English for now.'**
  String languageComingSoon(String language);

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to see your groups, contributions and votes.'**
  String get loginSubtitle;

  /// No description provided for @loginWith.
  ///
  /// In en, this message translates to:
  /// **'Log in with'**
  String get loginWith;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @saMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'South African mobile number'**
  String get saMobileNumber;

  /// No description provided for @otpHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a one-time PIN to verify it\'s you.'**
  String get otpHint;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @rememberDevice.
  ///
  /// In en, this message translates to:
  /// **'Remember this device'**
  String get rememberDevice;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordComingNext.
  ///
  /// In en, this message translates to:
  /// **'Password reset by one-time PIN opens in the next release. Your administrator can help in the meantime.'**
  String get forgotPasswordComingNext;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @useFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint'**
  String get useFingerprint;

  /// No description provided for @fingerprintSubtitle.
  ///
  /// In en, this message translates to:
  /// **'An extra check on this device'**
  String get fingerprintSubtitle;

  /// No description provided for @newToStokvelX.
  ///
  /// In en, this message translates to:
  /// **'New to StokvelX?'**
  String get newToStokvelX;

  /// No description provided for @loginWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'That mobile number or password isn\'t right. Try again.'**
  String get loginWrongCredentials;

  /// No description provided for @biometricReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you to open StokvelX'**
  String get biometricReason;

  /// No description provided for @biometricNeedsPassword.
  ///
  /// In en, this message translates to:
  /// **'Log in with your password once to use your fingerprint on this device.'**
  String get biometricNeedsPassword;

  /// No description provided for @validationMobileRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number.'**
  String get validationMobileRequired;

  /// No description provided for @validationMobileInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid South African mobile number, e.g. 082 456 7890.'**
  String get validationMobileInvalid;

  /// No description provided for @validationEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address.'**
  String get validationEmailRequired;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get validationEmailInvalid;

  /// No description provided for @validationPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get validationPasswordRequired;

  /// No description provided for @joinGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a group'**
  String get joinGroupTitle;

  /// No description provided for @joinEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the group code'**
  String get joinEnterCode;

  /// No description provided for @joinCodeExplainer.
  ///
  /// In en, this message translates to:
  /// **'Ask your group administrator for the 5-digit code. It changes every 5 hours.'**
  String get joinCodeExplainer;

  /// No description provided for @joinCodeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'5-digit group code'**
  String get joinCodeFieldLabel;

  /// No description provided for @joinVerifying.
  ///
  /// In en, this message translates to:
  /// **'Checking the code…'**
  String get joinVerifying;

  /// No description provided for @joinCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code isn\'t valid or has expired. Ask your administrator for the current code.'**
  String get joinCodeInvalid;

  /// No description provided for @joinNextYouWill.
  ///
  /// In en, this message translates to:
  /// **'Next, you will'**
  String get joinNextYouWill;

  /// No description provided for @joinNextProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get joinNextProfile;

  /// No description provided for @joinNextId.
  ///
  /// In en, this message translates to:
  /// **'Upload your ID (PNG, JPG, WEBP or PDF, up to 2 MB)'**
  String get joinNextId;

  /// No description provided for @joinNextAgreement.
  ///
  /// In en, this message translates to:
  /// **'Read and sign the membership agreement'**
  String get joinNextAgreement;

  /// No description provided for @joinNextApproval.
  ///
  /// In en, this message translates to:
  /// **'Wait for the administrator to approve you'**
  String get joinNextApproval;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @joinStepTwoTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile, ID and agreement'**
  String get joinStepTwoTitle;

  /// No description provided for @joinStepTwoBody.
  ///
  /// In en, this message translates to:
  /// **'Step 2 (profile, ID upload and signing the membership agreement) is the next part of the app to be built. Your code is verified; nothing has been submitted yet.'**
  String get joinStepTwoBody;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @groupOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get groupOpen;

  /// No description provided for @groupFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get groupFull;

  /// No description provided for @contribution.
  ///
  /// In en, this message translates to:
  /// **'Contribution'**
  String get contribution;

  /// No description provided for @frequencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequencyLabel;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// No description provided for @joinStep.
  ///
  /// In en, this message translates to:
  /// **'STEP {step} OF {total}'**
  String joinStep(int step, int total);

  /// No description provided for @joinCodeVerified.
  ///
  /// In en, this message translates to:
  /// **'Code verified — valid for another {time}'**
  String joinCodeVerified(String time);

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, Chief!'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, Chief!'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, Chief!'**
  String get greetingEvening;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsComingNext.
  ///
  /// In en, this message translates to:
  /// **'The notification centre opens in the next release.'**
  String get notificationsComingNext;

  /// No description provided for @switchGroup.
  ///
  /// In en, this message translates to:
  /// **'Switch group'**
  String get switchGroup;

  /// No description provided for @yourGroups.
  ///
  /// In en, this message translates to:
  /// **'Your groups'**
  String get yourGroups;

  /// No description provided for @noGroupYet.
  ///
  /// In en, this message translates to:
  /// **'You\'re not in a group yet. Ask an administrator for a 5-digit code.'**
  String get noGroupYet;

  /// No description provided for @recentOperations.
  ///
  /// In en, this message translates to:
  /// **'Recent operations'**
  String get recentOperations;

  /// No description provided for @fullRecords.
  ///
  /// In en, this message translates to:
  /// **'Full records'**
  String get fullRecords;

  /// No description provided for @noOperationsYet.
  ///
  /// In en, this message translates to:
  /// **'No operations yet. Your first contribution will show here.'**
  String get noOperationsYet;

  /// No description provided for @contribute.
  ///
  /// In en, this message translates to:
  /// **'Contribute'**
  String get contribute;

  /// No description provided for @communityPulse.
  ///
  /// In en, this message translates to:
  /// **'Community pulse'**
  String get communityPulse;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @showAmounts.
  ///
  /// In en, this message translates to:
  /// **'Show amounts'**
  String get showAmounts;

  /// No description provided for @hideAmounts.
  ///
  /// In en, this message translates to:
  /// **'Hide amounts'**
  String get hideAmounts;

  /// No description provided for @totalGroupBalance.
  ///
  /// In en, this message translates to:
  /// **'Total group balance'**
  String get totalGroupBalance;

  /// No description provided for @yourContributions.
  ///
  /// In en, this message translates to:
  /// **'Your contributions'**
  String get yourContributions;

  /// No description provided for @goalProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress towards savings goal'**
  String get goalProgress;

  /// No description provided for @testnetLedger.
  ///
  /// In en, this message translates to:
  /// **'Testnet ledger · Avalanche Fuji'**
  String get testnetLedger;

  /// No description provided for @noTestnetTransactions.
  ///
  /// In en, this message translates to:
  /// **'No testnet transactions yet.'**
  String get noTestnetTransactions;

  /// No description provided for @requestLoan.
  ///
  /// In en, this message translates to:
  /// **'Request loan'**
  String get requestLoan;

  /// No description provided for @sendMoney.
  ///
  /// In en, this message translates to:
  /// **'Send money'**
  String get sendMoney;

  /// No description provided for @requestPayout.
  ///
  /// In en, this message translates to:
  /// **'Request payout'**
  String get requestPayout;

  /// No description provided for @inviteMember.
  ///
  /// In en, this message translates to:
  /// **'Invite member'**
  String get inviteMember;

  /// No description provided for @viewReports.
  ///
  /// In en, this message translates to:
  /// **'View reports'**
  String get viewReports;

  /// No description provided for @encouragementSent.
  ///
  /// In en, this message translates to:
  /// **'Encouragement sent.'**
  String get encouragementSent;

  /// No description provided for @react.
  ///
  /// In en, this message translates to:
  /// **'React'**
  String get react;

  /// No description provided for @removeReaction.
  ///
  /// In en, this message translates to:
  /// **'Remove reaction'**
  String get removeReaction;

  /// No description provided for @sendEncouragement.
  ///
  /// In en, this message translates to:
  /// **'Send encouragement'**
  String get sendEncouragement;

  /// No description provided for @notificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'Notifications, unread'**
  String get notificationsUnread;

  /// No description provided for @queuedContributions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 contribution is waiting to send} other{{count} contributions are waiting to send}}'**
  String queuedContributions(int count);

  /// No description provided for @goalPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of {goal} goal'**
  String goalPercent(int percent, String goal);

  /// No description provided for @featureComingNext.
  ///
  /// In en, this message translates to:
  /// **'{feature} opens in the next release.'**
  String featureComingNext(String feature);

  /// No description provided for @statement.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get statement;

  /// No description provided for @statementRequested.
  ///
  /// In en, this message translates to:
  /// **'Your statement is being prepared. We\'ll notify you when it\'s ready to download.'**
  String get statementRequested;

  /// No description provided for @verifiedBalanceZar.
  ///
  /// In en, this message translates to:
  /// **'Verified balance · ZAR'**
  String get verifiedBalanceZar;

  /// No description provided for @collectedThisMonth.
  ///
  /// In en, this message translates to:
  /// **'collected this month'**
  String get collectedThisMonth;

  /// No description provided for @availableFunds.
  ///
  /// In en, this message translates to:
  /// **'Available funds'**
  String get availableFunds;

  /// No description provided for @reservedForPayouts.
  ///
  /// In en, this message translates to:
  /// **'Reserved for payouts'**
  String get reservedForPayouts;

  /// No description provided for @outstandingLoans.
  ///
  /// In en, this message translates to:
  /// **'Outstanding loans'**
  String get outstandingLoans;

  /// No description provided for @totalRepayments.
  ///
  /// In en, this message translates to:
  /// **'Total repayments'**
  String get totalRepayments;

  /// No description provided for @totalContributions.
  ///
  /// In en, this message translates to:
  /// **'Total contributions'**
  String get totalContributions;

  /// No description provided for @collectionRate.
  ///
  /// In en, this message translates to:
  /// **'Collection rate'**
  String get collectionRate;

  /// No description provided for @rotateCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Rotate the join code now?'**
  String get rotateCodeTitle;

  /// No description provided for @rotateCodeBody.
  ///
  /// In en, this message translates to:
  /// **'The current code stops working immediately. Anyone you\'ve already sent it to will need the new code. This is logged.'**
  String get rotateCodeBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @rotateNow.
  ///
  /// In en, this message translates to:
  /// **'Rotate now'**
  String get rotateNow;

  /// No description provided for @codeRotated.
  ///
  /// In en, this message translates to:
  /// **'New join code issued.'**
  String get codeRotated;

  /// No description provided for @groupJoinCode.
  ///
  /// In en, this message translates to:
  /// **'Group join code'**
  String get groupJoinCode;

  /// No description provided for @rotatesEvery5h.
  ///
  /// In en, this message translates to:
  /// **'Rotates every 5 h'**
  String get rotatesEvery5h;

  /// No description provided for @expiresIn.
  ///
  /// In en, this message translates to:
  /// **'Expires in'**
  String get expiresIn;

  /// No description provided for @timeLeftOnCode.
  ///
  /// In en, this message translates to:
  /// **'Time left on this code'**
  String get timeLeftOnCode;

  /// No description provided for @copyInvite.
  ///
  /// In en, this message translates to:
  /// **'Copy invite'**
  String get copyInvite;

  /// No description provided for @inviteCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite copied. Paste it into WhatsApp or SMS.'**
  String get inviteCopied;

  /// No description provided for @rotationNote.
  ///
  /// In en, this message translates to:
  /// **'Only administrators can rotate the code. Every rotation is logged.'**
  String get rotationNote;

  /// No description provided for @records.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get records;

  /// No description provided for @ledger.
  ///
  /// In en, this message translates to:
  /// **'Ledger'**
  String get ledger;

  /// No description provided for @tabVerifiedZar.
  ///
  /// In en, this message translates to:
  /// **'Verified ZAR'**
  String get tabVerifiedZar;

  /// No description provided for @tabTestnet.
  ///
  /// In en, this message translates to:
  /// **'Testnet'**
  String get tabTestnet;

  /// No description provided for @noVerifiedRecords.
  ///
  /// In en, this message translates to:
  /// **'No verified records yet.'**
  String get noVerifiedRecords;

  /// No description provided for @noPendingRecords.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting for the treasurer.'**
  String get noPendingRecords;

  /// No description provided for @matched.
  ///
  /// In en, this message translates to:
  /// **'Matched'**
  String get matched;

  /// No description provided for @testnetTabNote.
  ///
  /// In en, this message translates to:
  /// **'Fuji TEST records are kept apart from rand. Open the latest receipt from Home.'**
  String get testnetTabNote;

  /// No description provided for @testnetOpenFromHome.
  ///
  /// In en, this message translates to:
  /// **'Tap the testnet strip on Home to open the latest receipt.'**
  String get testnetOpenFromHome;

  /// No description provided for @tabPending.
  ///
  /// In en, this message translates to:
  /// **'Pending · {count}'**
  String tabPending(int count);

  /// No description provided for @joinCodeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Join code {digits}'**
  String joinCodeSemantics(String digits);

  /// No description provided for @inviteMessage.
  ///
  /// In en, this message translates to:
  /// **'Join {group} on StokvelX. Open the app, tap “Join a group” and enter code {code}. The code changes every 5 hours.'**
  String inviteMessage(String group, String code);

  /// No description provided for @otherAmount.
  ///
  /// In en, this message translates to:
  /// **'Other amount'**
  String get otherAmount;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @proofTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That file is bigger than 2 MB. Choose a smaller image or PDF.'**
  String get proofTooLarge;

  /// No description provided for @contributionQueuedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved — waiting to send'**
  String get contributionQueuedTitle;

  /// No description provided for @contributionQueuedBody.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. We kept your payment record on this phone and will send it as soon as you\'re connected. It hasn\'t reached the treasurer yet.'**
  String get contributionQueuedBody;

  /// No description provided for @contributionRecordedTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded as Pending'**
  String get contributionRecordedTitle;

  /// No description provided for @contributionRecordedBody.
  ///
  /// In en, this message translates to:
  /// **'The treasurer will match it to the bank record. You\'ll get a notification once it\'s confirmed.'**
  String get contributionRecordedBody;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @payWith.
  ///
  /// In en, this message translates to:
  /// **'Pay with'**
  String get payWith;

  /// No description provided for @payShap.
  ///
  /// In en, this message translates to:
  /// **'PayShap'**
  String get payShap;

  /// No description provided for @payShapSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Instant, using your bank\'s PayShap'**
  String get payShapSubtitle;

  /// No description provided for @eftTransfer.
  ///
  /// In en, this message translates to:
  /// **'EFT bank transfer'**
  String get eftTransfer;

  /// No description provided for @eftSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Can take up to 2 working days'**
  String get eftSubtitle;

  /// No description provided for @paymentInstructions.
  ///
  /// In en, this message translates to:
  /// **'Payment instructions'**
  String get paymentInstructions;

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get accountName;

  /// No description provided for @bank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get bank;

  /// No description provided for @accountNumber.
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get accountNumber;

  /// No description provided for @yourReference.
  ///
  /// In en, this message translates to:
  /// **'Your reference — use it exactly'**
  String get yourReference;

  /// No description provided for @copyReference.
  ///
  /// In en, this message translates to:
  /// **'Copy reference'**
  String get copyReference;

  /// No description provided for @referenceCopied.
  ///
  /// In en, this message translates to:
  /// **'Reference copied.'**
  String get referenceCopied;

  /// No description provided for @uploadProof.
  ///
  /// In en, this message translates to:
  /// **'Upload proof of payment'**
  String get uploadProof;

  /// No description provided for @uploadProofHint.
  ///
  /// In en, this message translates to:
  /// **'Optional · PNG, JPG or PDF up to 2 MB'**
  String get uploadProofHint;

  /// No description provided for @proofAttached.
  ///
  /// In en, this message translates to:
  /// **'Attached · checked by the treasurer'**
  String get proofAttached;

  /// No description provided for @removeFile.
  ///
  /// In en, this message translates to:
  /// **'Remove file'**
  String get removeFile;

  /// No description provided for @pendingNotice.
  ///
  /// In en, this message translates to:
  /// **'Your contribution shows as Pending until the treasurer matches it to the bank record. A screenshot alone never marks it as paid.'**
  String get pendingNotice;

  /// No description provided for @pendingWord.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pendingWord;

  /// No description provided for @iHavePaid.
  ///
  /// In en, this message translates to:
  /// **'I\'ve made the payment'**
  String get iHavePaid;

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueOn(String date);

  /// No description provided for @flat.
  ///
  /// In en, this message translates to:
  /// **'flat'**
  String get flat;

  /// No description provided for @reducingBalance.
  ///
  /// In en, this message translates to:
  /// **'reducing balance'**
  String get reducingBalance;

  /// No description provided for @activeLoan.
  ///
  /// In en, this message translates to:
  /// **'Active loan'**
  String get activeLoan;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remaining;

  /// No description provided for @nextInstalment.
  ///
  /// In en, this message translates to:
  /// **'Next instalment'**
  String get nextInstalment;

  /// No description provided for @loanRepaid.
  ///
  /// In en, this message translates to:
  /// **'Loan repaid so far'**
  String get loanRepaid;

  /// No description provided for @repayNow.
  ///
  /// In en, this message translates to:
  /// **'Repay now'**
  String get repayNow;

  /// No description provided for @settleEarly.
  ///
  /// In en, this message translates to:
  /// **'Settle early'**
  String get settleEarly;

  /// No description provided for @loanSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Application sent. It\'s now Under Review by your administrator.'**
  String get loanSubmitted;

  /// No description provided for @loanCalculator.
  ///
  /// In en, this message translates to:
  /// **'Loan calculator'**
  String get loanCalculator;

  /// No description provided for @repayOver.
  ///
  /// In en, this message translates to:
  /// **'Repay over'**
  String get repayOver;

  /// No description provided for @repaymentPeriod.
  ///
  /// In en, this message translates to:
  /// **'Repayment period'**
  String get repaymentPeriod;

  /// No description provided for @serviceCharge.
  ///
  /// In en, this message translates to:
  /// **'Service charge'**
  String get serviceCharge;

  /// No description provided for @lowerCharge.
  ///
  /// In en, this message translates to:
  /// **'Lower charge'**
  String get lowerCharge;

  /// No description provided for @raiseCharge.
  ///
  /// In en, this message translates to:
  /// **'Raise charge'**
  String get raiseCharge;

  /// No description provided for @flatExplainer.
  ///
  /// In en, this message translates to:
  /// **'Flat charge: worked out once on the amount you borrow, not on the remaining balance. Repaid monthly.'**
  String get flatExplainer;

  /// No description provided for @reducingExplainer.
  ///
  /// In en, this message translates to:
  /// **'Reducing balance: each month\'s charge is worked out on what you still owe, so it gets smaller as you repay.'**
  String get reducingExplainer;

  /// No description provided for @principal.
  ///
  /// In en, this message translates to:
  /// **'Principal'**
  String get principal;

  /// No description provided for @totalRepayable.
  ///
  /// In en, this message translates to:
  /// **'Total repayable'**
  String get totalRepayable;

  /// No description provided for @eachInstalment.
  ///
  /// In en, this message translates to:
  /// **'Each instalment'**
  String get eachInstalment;

  /// No description provided for @repaymentSchedule.
  ///
  /// In en, this message translates to:
  /// **'Repayment schedule'**
  String get repaymentSchedule;

  /// No description provided for @instalment.
  ///
  /// In en, this message translates to:
  /// **'Instalment'**
  String get instalment;

  /// No description provided for @balanceAfter.
  ///
  /// In en, this message translates to:
  /// **'Balance after'**
  String get balanceAfter;

  /// No description provided for @addGuarantor.
  ///
  /// In en, this message translates to:
  /// **'Add a guarantor'**
  String get addGuarantor;

  /// No description provided for @underReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Your application goes to Under Review. Only the group administrator can approve it, after affordability and group liquidity checks.'**
  String get underReviewNote;

  /// No description provided for @groupRule.
  ///
  /// In en, this message translates to:
  /// **'Group rule: {rate}% {method}'**
  String groupRule(String rate, String method);

  /// No description provided for @repayingProgress.
  ///
  /// In en, this message translates to:
  /// **'Repaying · {paid} of {total}'**
  String repayingProgress(int paid, int total);

  /// No description provided for @groupLimit.
  ///
  /// In en, this message translates to:
  /// **'Group limit {amount}'**
  String groupLimit(String amount);

  /// No description provided for @monthsShort.
  ///
  /// In en, this message translates to:
  /// **'{count} mo'**
  String monthsShort(int count);

  /// No description provided for @guarantorCapacity.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Optional · no members have capacity} =1{Optional · 1 member has capacity} other{Optional · {count} members have capacity}}'**
  String guarantorCapacity(int count);

  /// No description provided for @applyFor.
  ///
  /// In en, this message translates to:
  /// **'Apply for {amount}'**
  String applyFor(String amount);

  /// No description provided for @searchMembers.
  ///
  /// In en, this message translates to:
  /// **'Search members'**
  String get searchMembers;

  /// No description provided for @invite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get invite;

  /// No description provided for @filterMembers.
  ///
  /// In en, this message translates to:
  /// **'Filter members'**
  String get filterMembers;

  /// No description provided for @noMembersInFilter.
  ///
  /// In en, this message translates to:
  /// **'No members here.'**
  String get noMembersInFilter;

  /// No description provided for @paymentConsistency.
  ///
  /// In en, this message translates to:
  /// **'Payment consistency'**
  String get paymentConsistency;

  /// No description provided for @atRiskExplainer.
  ///
  /// In en, this message translates to:
  /// **'One more missed month makes them eligible for removal, after a 7-day grace period. The administrator reviews every case first.'**
  String get atRiskExplainer;

  /// No description provided for @offerPaymentPlan.
  ///
  /// In en, this message translates to:
  /// **'Offer payment plan'**
  String get offerPaymentPlan;

  /// No description provided for @sendReminder.
  ///
  /// In en, this message translates to:
  /// **'Send reminder'**
  String get sendReminder;

  /// No description provided for @paymentPlanOffered.
  ///
  /// In en, this message translates to:
  /// **'Payment plan offered.'**
  String get paymentPlanOffered;

  /// No description provided for @reminderSent.
  ///
  /// In en, this message translates to:
  /// **'Reminder sent.'**
  String get reminderSent;

  /// No description provided for @nextMeeting.
  ///
  /// In en, this message translates to:
  /// **'Next meeting'**
  String get nextMeeting;

  /// No description provided for @illAttend.
  ///
  /// In en, this message translates to:
  /// **'I\'ll attend'**
  String get illAttend;

  /// No description provided for @attendingConfirmed.
  ///
  /// In en, this message translates to:
  /// **'You\'re attending'**
  String get attendingConfirmed;

  /// No description provided for @viewAgenda.
  ///
  /// In en, this message translates to:
  /// **'View agenda'**
  String get viewAgenda;

  /// No description provided for @discoverPublicStokvels.
  ///
  /// In en, this message translates to:
  /// **'Discover public stokvels'**
  String get discoverPublicStokvels;

  /// No description provided for @discoverSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Grocery, burial, property, education and more'**
  String get discoverSubtitle;

  /// No description provided for @votesNeedYou.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 vote needs you} other{{count} votes need you}}'**
  String votesNeedYou(int count);

  /// No description provided for @voteClosesIn.
  ///
  /// In en, this message translates to:
  /// **'{title} · closes in {time}'**
  String voteClosesIn(String title, String time);

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String filterAll(int count);

  /// No description provided for @filterActive.
  ///
  /// In en, this message translates to:
  /// **'Active {count}'**
  String filterActive(int count);

  /// No description provided for @filterAtRisk.
  ///
  /// In en, this message translates to:
  /// **'At risk {count}'**
  String filterAtRisk(int count);

  /// No description provided for @filterPending.
  ///
  /// In en, this message translates to:
  /// **'Pending {count}'**
  String filterPending(int count);

  /// No description provided for @missedContributionsTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} has missed {count, plural, =1{1 contribution} other{{count} contributions}}'**
  String missedContributionsTitle(String name, int count);

  /// No description provided for @capitalStaysTheirs.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s contributions stay {name}\'s:'**
  String capitalStaysTheirs(String name);

  /// No description provided for @meetingWhere.
  ///
  /// In en, this message translates to:
  /// **'{time} · {venue}'**
  String meetingWhere(String time, String venue);

  /// No description provided for @meetingWhereWithVideo.
  ///
  /// In en, this message translates to:
  /// **'{time} · {venue} · also on video'**
  String meetingWhereWithVideo(String time, String venue);

  /// No description provided for @voteTitle.
  ///
  /// In en, this message translates to:
  /// **'Vote'**
  String get voteTitle;

  /// No description provided for @confirmVoteBody.
  ///
  /// In en, this message translates to:
  /// **'Votes can\'t be changed once cast. Your vote is recorded in the group\'s audit history.'**
  String get confirmVoteBody;

  /// No description provided for @voteRecorded.
  ///
  /// In en, this message translates to:
  /// **'Your vote has been recorded.'**
  String get voteRecorded;

  /// No description provided for @votingClosed.
  ///
  /// In en, this message translates to:
  /// **'Voting closed'**
  String get votingClosed;

  /// No description provided for @resultsSoFar.
  ///
  /// In en, this message translates to:
  /// **'Results so far'**
  String get resultsSoFar;

  /// No description provided for @abstained.
  ///
  /// In en, this message translates to:
  /// **'Abstained'**
  String get abstained;

  /// No description provided for @yourVote.
  ///
  /// In en, this message translates to:
  /// **'Your vote'**
  String get yourVote;

  /// No description provided for @highValueSignoff.
  ///
  /// In en, this message translates to:
  /// **'High-value payout sign-off'**
  String get highValueSignoff;

  /// No description provided for @highValueSignoffNote.
  ///
  /// In en, this message translates to:
  /// **'Payouts over R20,000 need two officials after the vote passes.'**
  String get highValueSignoffNote;

  /// No description provided for @recentDecisions.
  ///
  /// In en, this message translates to:
  /// **'Recent decisions'**
  String get recentDecisions;

  /// No description provided for @noDecisionsYet.
  ///
  /// In en, this message translates to:
  /// **'No decisions yet.'**
  String get noDecisionsYet;

  /// No description provided for @confirmVoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Vote “{choice}”?'**
  String confirmVoteTitle(String choice);

  /// No description provided for @confirmVote.
  ///
  /// In en, this message translates to:
  /// **'Yes, {choice}'**
  String confirmVote(String choice);

  /// No description provided for @closesIn.
  ///
  /// In en, this message translates to:
  /// **'Closes in {time}'**
  String closesIn(String time);

  /// No description provided for @proposedBy.
  ///
  /// In en, this message translates to:
  /// **'Proposed by {name}, {role} · {date}'**
  String proposedBy(String name, String role, String date);

  /// No description provided for @votedOfEligible.
  ///
  /// In en, this message translates to:
  /// **'{cast} of {eligible} eligible voted'**
  String votedOfEligible(int cast, int eligible);

  /// No description provided for @approveCount.
  ///
  /// In en, this message translates to:
  /// **'Approve · {count}'**
  String approveCount(int count);

  /// No description provided for @rejectCount.
  ///
  /// In en, this message translates to:
  /// **'Reject · {count}'**
  String rejectCount(int count);

  /// No description provided for @youVoted.
  ///
  /// In en, this message translates to:
  /// **'You voted: {choice}'**
  String youVoted(String choice);

  /// No description provided for @decisionPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed {percent}% · {date}'**
  String decisionPassed(int percent, String date);

  /// No description provided for @decisionRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected {percent}% · {date}'**
  String decisionRejected(int percent, String date);

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @paymentHistory.
  ///
  /// In en, this message translates to:
  /// **'Payment history'**
  String get paymentHistory;

  /// No description provided for @documentsAndContracts.
  ///
  /// In en, this message translates to:
  /// **'Documents and contracts'**
  String get documentsAndContracts;

  /// No description provided for @financialReports.
  ///
  /// In en, this message translates to:
  /// **'Financial reports'**
  String get financialReports;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @helpAndSupport.
  ///
  /// In en, this message translates to:
  /// **'Help and support'**
  String get helpAndSupport;

  /// No description provided for @idVerified.
  ///
  /// In en, this message translates to:
  /// **'ID verified'**
  String get idVerified;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @logOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out of StokvelX?'**
  String get logOutConfirmTitle;

  /// No description provided for @logOutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need your password to log in again on this device.'**
  String get logOutConfirmBody;

  /// No description provided for @testnetReceipt.
  ///
  /// In en, this message translates to:
  /// **'Testnet receipt'**
  String get testnetReceipt;

  /// No description provided for @testNetworkPhrase.
  ///
  /// In en, this message translates to:
  /// **'test network'**
  String get testNetworkPhrase;

  /// No description provided for @testnetWarning.
  ///
  /// In en, this message translates to:
  /// **'This is a test network record. TEST tokens are not rand, have no guaranteed value and are kept apart from your ZAR balances.'**
  String get testnetWarning;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied.'**
  String get copied;

  /// No description provided for @awaitingConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Awaiting confirmation'**
  String get awaitingConfirmation;

  /// No description provided for @network.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get network;

  /// No description provided for @transactionHash.
  ///
  /// In en, this message translates to:
  /// **'Transaction hash'**
  String get transactionHash;

  /// No description provided for @fromLabel.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromLabel;

  /// No description provided for @toGroupVault.
  ///
  /// In en, this message translates to:
  /// **'To (group vault)'**
  String get toGroupVault;

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @stokvelxReference.
  ///
  /// In en, this message translates to:
  /// **'StokvelX reference'**
  String get stokvelxReference;

  /// No description provided for @copyHash.
  ///
  /// In en, this message translates to:
  /// **'Copy hash'**
  String get copyHash;

  /// No description provided for @explorer.
  ///
  /// In en, this message translates to:
  /// **'Explorer'**
  String get explorer;

  /// No description provided for @explorerLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open a browser, so the Fuji explorer link was copied instead.'**
  String get explorerLinkCopied;

  /// No description provided for @downloadReceipt.
  ///
  /// In en, this message translates to:
  /// **'Download receipt'**
  String get downloadReceipt;

  /// No description provided for @versionFooter.
  ///
  /// In en, this message translates to:
  /// **'StokvelX v{version} · Your Money. Your Community. Your Rules.'**
  String versionFooter(String version);

  /// No description provided for @confirmedBlocks.
  ///
  /// In en, this message translates to:
  /// **'Confirmed · {count} blocks'**
  String confirmedBlocks(int count);

  /// No description provided for @networkValue.
  ///
  /// In en, this message translates to:
  /// **'{name} · Chain ID {chainId}'**
  String networkValue(String name, int chainId);

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your real details. Your stokvel needs to know who you are.'**
  String get registerSubtitle;

  /// No description provided for @fullLegalName.
  ///
  /// In en, this message translates to:
  /// **'Full legal name'**
  String get fullLegalName;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'As it appears on your ID.'**
  String get fullNameHint;

  /// No description provided for @validationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your full legal name.'**
  String get validationNameRequired;

  /// No description provided for @validationNameLength.
  ///
  /// In en, this message translates to:
  /// **'Use 2 to 120 characters.'**
  String get validationNameLength;

  /// No description provided for @mobileSignupHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a 6-digit code to this number.'**
  String get mobileSignupHint;

  /// No description provided for @validationPasswordRule.
  ///
  /// In en, this message translates to:
  /// **'Use 8 to 128 characters with at least one letter and one number.'**
  String get validationPasswordRule;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @validationConfirmRequired.
  ///
  /// In en, this message translates to:
  /// **'Type your password again.'**
  String get validationConfirmRequired;

  /// No description provided for @validationPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get validationPasswordMismatch;

  /// No description provided for @passwordStrengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Password strength: weak'**
  String get passwordStrengthWeak;

  /// No description provided for @passwordStrengthFair.
  ///
  /// In en, this message translates to:
  /// **'Password strength: fair'**
  String get passwordStrengthFair;

  /// No description provided for @passwordStrengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Password strength: strong'**
  String get passwordStrengthStrong;

  /// No description provided for @profilePhotoOptional.
  ///
  /// In en, this message translates to:
  /// **'Profile photo (optional)'**
  String get profilePhotoOptional;

  /// No description provided for @profilePhotoHint.
  ///
  /// In en, this message translates to:
  /// **'JPG, PNG or WEBP, up to 2 MB. Helps your group recognise you.'**
  String get profilePhotoHint;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get addPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @photoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo smaller than 2 MB.'**
  String get photoTooLarge;

  /// No description provided for @photoWrongType.
  ///
  /// In en, this message translates to:
  /// **'Choose a JPG, PNG or WEBP photo.'**
  String get photoWrongType;

  /// No description provided for @acceptTerms.
  ///
  /// In en, this message translates to:
  /// **'I accept the Terms of Use and the Privacy Policy.'**
  String get acceptTerms;

  /// No description provided for @readTerms.
  ///
  /// In en, this message translates to:
  /// **'Read the Terms of Use'**
  String get readTerms;

  /// No description provided for @readPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Read the Privacy Policy'**
  String get readPrivacy;

  /// No description provided for @validationTermsRequired.
  ///
  /// In en, this message translates to:
  /// **'Accept the Terms of Use and the Privacy Policy to continue.'**
  String get validationTermsRequired;

  /// No description provided for @createAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccountAction;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @phoneTaken.
  ///
  /// In en, this message translates to:
  /// **'An account with this mobile number already exists.'**
  String get phoneTaken;

  /// No description provided for @emailTaken.
  ///
  /// In en, this message translates to:
  /// **'An account with this email address already exists.'**
  String get emailTaken;

  /// No description provided for @errorTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in a few minutes.'**
  String get errorTooMany;

  /// No description provided for @couldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link.'**
  String get couldNotOpenLink;

  /// No description provided for @verifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your number'**
  String get verifyTitle;

  /// No description provided for @verifySentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {phone}.'**
  String verifySentTo(String phone);

  /// No description provided for @changeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get changeNumber;

  /// No description provided for @otpCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get otpCodeLabel;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String resendIn(int seconds);

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @codeResent.
  ///
  /// In en, this message translates to:
  /// **'We sent you a new code.'**
  String get codeResent;

  /// No description provided for @codeWrongAttempts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{That code is not right. 1 try left.} other{That code is not right. {count} tries left.}}'**
  String codeWrongAttempts(int count);

  /// No description provided for @codeWrong.
  ///
  /// In en, this message translates to:
  /// **'That code is not right.'**
  String get codeWrong;

  /// No description provided for @codeExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Ask for a new code.'**
  String get codeExpired;

  /// No description provided for @codeLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong codes. Ask for a new code.'**
  String get codeLocked;

  /// No description provided for @checkingCode.
  ///
  /// In en, this message translates to:
  /// **'Checking your code…'**
  String get checkingCode;

  /// No description provided for @photoUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your account is ready, but your photo did not upload. You can add it later.'**
  String get photoUploadFailed;

  /// No description provided for @continueToHome.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueToHome;

  /// No description provided for @verifyNumberFirst.
  ///
  /// In en, this message translates to:
  /// **'Verify your mobile number first.'**
  String get verifyNumberFirst;

  /// No description provided for @verifyNow.
  ///
  /// In en, this message translates to:
  /// **'Verify now'**
  String get verifyNow;

  /// No description provided for @verifyUseMobile.
  ///
  /// In en, this message translates to:
  /// **'Log in with your mobile number to verify it.'**
  String get verifyUseMobile;

  /// No description provided for @createStokvel.
  ///
  /// In en, this message translates to:
  /// **'Create a stokvel'**
  String get createStokvel;

  /// No description provided for @createStokvelComingNext.
  ///
  /// In en, this message translates to:
  /// **'Creating a stokvel in the app is coming in the next step. For now, join one with a code from its administrator.'**
  String get createStokvelComingNext;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
