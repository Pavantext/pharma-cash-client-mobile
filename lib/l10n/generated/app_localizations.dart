import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_te.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('kn'),
    Locale('te'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'PharmaCash'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Rupees that bring customers back'**
  String get appTagline;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get commonSaving;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get commonCopy;

  /// No description provided for @commonCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get commonCopied;

  /// No description provided for @commonOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get commonOptional;

  /// No description provided for @commonYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get commonYou;

  /// No description provided for @commonNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get commonNever;

  /// No description provided for @commonShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get commonShow;

  /// No description provided for @commonHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get commonHide;

  /// No description provided for @commonShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get commonShare;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @languageKn.
  ///
  /// In en, this message translates to:
  /// **'ಕನ್ನಡ'**
  String get languageKn;

  /// No description provided for @languageTe.
  ///
  /// In en, this message translates to:
  /// **'తెలుగు'**
  String get languageTe;

  /// No description provided for @loginEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Staff sign-in'**
  String get loginEyebrow;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Open the counter'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the mobile number your owner registered.'**
  String get loginSubtitle;

  /// No description provided for @loginPhone.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get loginPhone;

  /// No description provided for @loginPhonePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'98765 43210'**
  String get loginPhonePlaceholder;

  /// No description provided for @loginPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPassword;

  /// No description provided for @loginSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginSubmit;

  /// No description provided for @loginSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get loginSubmitting;

  /// No description provided for @loginOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get loginOr;

  /// No description provided for @loginNoAccount.
  ///
  /// In en, this message translates to:
  /// **'New here? Your owner creates staff accounts from the Team page.'**
  String get loginNoAccount;

  /// No description provided for @loginForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password? Ask your owner to reset it.'**
  String get loginForgot;

  /// No description provided for @loginWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String loginWelcome(String name);

  /// No description provided for @passwordEyebrow.
  ///
  /// In en, this message translates to:
  /// **'First sign-in'**
  String get passwordEyebrow;

  /// No description provided for @passwordTitle.
  ///
  /// In en, this message translates to:
  /// **'Make the password yours'**
  String get passwordTitle;

  /// No description provided for @passwordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your owner gave you a temporary password. Choose a new one that only you know.'**
  String get passwordSubtitle;

  /// No description provided for @passwordChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get passwordChangeTitle;

  /// No description provided for @passwordChangeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ll stay signed in here. Other devices will be signed out.'**
  String get passwordChangeSubtitle;

  /// No description provided for @passwordCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get passwordCurrent;

  /// No description provided for @passwordCurrentTemp.
  ///
  /// In en, this message translates to:
  /// **'Temporary password'**
  String get passwordCurrentTemp;

  /// No description provided for @passwordNext.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get passwordNext;

  /// No description provided for @passwordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Type the new password again'**
  String get passwordConfirm;

  /// No description provided for @passwordRulesLength.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordRulesLength;

  /// No description provided for @passwordRulesNotDigits.
  ///
  /// In en, this message translates to:
  /// **'Not only numbers'**
  String get passwordRulesNotDigits;

  /// No description provided for @passwordRulesNoPhone.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t contain your mobile number'**
  String get passwordRulesNoPhone;

  /// No description provided for @passwordRulesNoSpaces.
  ///
  /// In en, this message translates to:
  /// **'No spaces at the start or end'**
  String get passwordRulesNoSpaces;

  /// No description provided for @passwordRulesDifferent.
  ///
  /// In en, this message translates to:
  /// **'Different from the current one'**
  String get passwordRulesDifferent;

  /// No description provided for @passwordRulesMatches.
  ///
  /// In en, this message translates to:
  /// **'Both entries match'**
  String get passwordRulesMatches;

  /// No description provided for @passwordSubmit.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get passwordSubmit;

  /// No description provided for @passwordSaved.
  ///
  /// In en, this message translates to:
  /// **'Password saved'**
  String get passwordSaved;

  /// No description provided for @branchEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Today\'s counter'**
  String get branchEyebrow;

  /// No description provided for @branchTitle.
  ///
  /// In en, this message translates to:
  /// **'Where are you working today?'**
  String get branchTitle;

  /// No description provided for @branchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap your branch to go on duty.'**
  String get branchSubtitle;

  /// No description provided for @branchMain.
  ///
  /// In en, this message translates to:
  /// **'Main branch'**
  String get branchMain;

  /// No description provided for @branchOnDuty.
  ///
  /// In en, this message translates to:
  /// **'On duty'**
  String get branchOnDuty;

  /// No description provided for @branchSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip — I\'m only managing today'**
  String get branchSkip;

  /// No description provided for @branchStamped.
  ///
  /// In en, this message translates to:
  /// **'On duty at {branch}'**
  String branchStamped(String branch);

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get homeGreetingEvening;

  /// No description provided for @homeOnDutyAt.
  ///
  /// In en, this message translates to:
  /// **'On duty at'**
  String get homeOnDutyAt;

  /// No description provided for @homeSwitchBranch.
  ///
  /// In en, this message translates to:
  /// **'Switch branch'**
  String get homeSwitchBranch;

  /// No description provided for @homeNoBranch.
  ///
  /// In en, this message translates to:
  /// **'No branch chosen'**
  String get homeNoBranch;

  /// No description provided for @homeNoBranchHint.
  ///
  /// In en, this message translates to:
  /// **'Choose where you\'re working so your counter work is recorded there.'**
  String get homeNoBranchHint;

  /// No description provided for @homeChooseBranch.
  ///
  /// In en, this message translates to:
  /// **'Choose branch'**
  String get homeChooseBranch;

  /// No description provided for @homeCounterTitle.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get homeCounterTitle;

  /// No description provided for @homeCounterHint.
  ///
  /// In en, this message translates to:
  /// **'Giving and redeeming PharmaCash rupees for customers comes in the next update.'**
  String get homeCounterHint;

  /// No description provided for @homeComingNext.
  ///
  /// In en, this message translates to:
  /// **'Coming next'**
  String get homeComingNext;

  /// No description provided for @homeSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up PharmaCash'**
  String get homeSetupTitle;

  /// No description provided for @homeSetupProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String homeSetupProgress(int done, int total);

  /// No description provided for @homeSetupDone.
  ///
  /// In en, this message translates to:
  /// **'All set. Your pharmacies are ready.'**
  String get homeSetupDone;

  /// No description provided for @homeSetupBranches.
  ///
  /// In en, this message translates to:
  /// **'Add your branches'**
  String get homeSetupBranches;

  /// No description provided for @homeSetupStaff.
  ///
  /// In en, this message translates to:
  /// **'Add your first staff member'**
  String get homeSetupStaff;

  /// No description provided for @homeSetupPasswords.
  ///
  /// In en, this message translates to:
  /// **'Staff have set their own passwords'**
  String get homeSetupPasswords;

  /// No description provided for @homeSetupGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google once to link it'**
  String get homeSetupGoogle;

  /// No description provided for @homeTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'Team at a glance'**
  String get homeTeamTitle;

  /// No description provided for @homeStaffCount.
  ///
  /// In en, this message translates to:
  /// **'{count} staff'**
  String homeStaffCount(int count);

  /// No description provided for @homeOpenTeam.
  ///
  /// In en, this message translates to:
  /// **'Open team'**
  String get homeOpenTeam;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navTeam.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get navTeam;

  /// No description provided for @navBranches.
  ///
  /// In en, this message translates to:
  /// **'Branches'**
  String get navBranches;

  /// No description provided for @navMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get navMe;

  /// No description provided for @rolesAdmin.
  ///
  /// In en, this message translates to:
  /// **'Owner / Admin'**
  String get rolesAdmin;

  /// No description provided for @rolesStaff.
  ///
  /// In en, this message translates to:
  /// **'Counter staff'**
  String get rolesStaff;

  /// No description provided for @meCard.
  ///
  /// In en, this message translates to:
  /// **'Staff card'**
  String get meCard;

  /// No description provided for @meGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google linked'**
  String get meGoogle;

  /// No description provided for @meGoogleNot.
  ///
  /// In en, this message translates to:
  /// **'Google not linked'**
  String get meGoogleNot;

  /// No description provided for @meWorksAt.
  ///
  /// In en, this message translates to:
  /// **'Works at'**
  String get meWorksAt;

  /// No description provided for @meAllBranches.
  ///
  /// In en, this message translates to:
  /// **'All branches'**
  String get meAllBranches;

  /// No description provided for @mePreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get mePreferences;

  /// No description provided for @meSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get meSecurity;

  /// No description provided for @meChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get meChangePassword;

  /// No description provided for @meSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get meSignOut;

  /// No description provided for @meSignOutAll.
  ///
  /// In en, this message translates to:
  /// **'Sign out of all devices'**
  String get meSignOutAll;

  /// No description provided for @meSignOutAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'This signs you out on every phone and computer, including this one.'**
  String get meSignOutAllConfirm;

  /// No description provided for @meInstall.
  ///
  /// In en, this message translates to:
  /// **'Install on this phone'**
  String get meInstall;

  /// No description provided for @meInstallHint.
  ///
  /// In en, this message translates to:
  /// **'Opens like an app, straight from your home screen.'**
  String get meInstallHint;

  /// No description provided for @meInstallIos.
  ///
  /// In en, this message translates to:
  /// **'Tap the Share button, then “Add to Home Screen”.'**
  String get meInstallIos;

  /// No description provided for @teamTitle.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get teamTitle;

  /// No description provided for @teamSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} people'**
  String teamSubtitle(int count);

  /// No description provided for @teamAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get teamAll;

  /// No description provided for @teamEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get teamEveryone;

  /// No description provided for @teamAdmins.
  ///
  /// In en, this message translates to:
  /// **'Admins'**
  String get teamAdmins;

  /// No description provided for @teamStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get teamStaff;

  /// No description provided for @teamAdd.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get teamAdd;

  /// No description provided for @teamEmpty.
  ///
  /// In en, this message translates to:
  /// **'No one here yet'**
  String get teamEmpty;

  /// No description provided for @teamEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add staff so they can sign in at the counter.'**
  String get teamEmptyHint;

  /// No description provided for @teamStatusTempPassword.
  ///
  /// In en, this message translates to:
  /// **'Temporary password'**
  String get teamStatusTempPassword;

  /// No description provided for @teamStatusLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get teamStatusLocked;

  /// No description provided for @teamStatusInactive.
  ///
  /// In en, this message translates to:
  /// **'Turned off'**
  String get teamStatusInactive;

  /// No description provided for @teamStatusGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get teamStatusGoogle;

  /// No description provided for @teamFormTitle.
  ///
  /// In en, this message translates to:
  /// **'New team member'**
  String get teamFormTitle;

  /// No description provided for @teamFormName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get teamFormName;

  /// No description provided for @teamFormPhone.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get teamFormPhone;

  /// No description provided for @teamFormEmail.
  ///
  /// In en, this message translates to:
  /// **'Google email'**
  String get teamFormEmail;

  /// No description provided for @teamFormEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. Lets them sign in with Google.'**
  String get teamFormEmailHint;

  /// No description provided for @teamFormRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get teamFormRole;

  /// No description provided for @teamFormBranches.
  ///
  /// In en, this message translates to:
  /// **'Branches they work at'**
  String get teamFormBranches;

  /// No description provided for @teamFormBranchesHint.
  ///
  /// In en, this message translates to:
  /// **'Admins can work at every branch.'**
  String get teamFormBranchesHint;

  /// No description provided for @teamFormTempPassword.
  ///
  /// In en, this message translates to:
  /// **'Temporary password'**
  String get teamFormTempPassword;

  /// No description provided for @teamFormTempPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'They\'ll replace it with their own on first sign-in.'**
  String get teamFormTempPasswordHint;

  /// No description provided for @teamFormGenerate.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get teamFormGenerate;

  /// No description provided for @teamFormCreate.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get teamFormCreate;

  /// No description provided for @teamFormCreated.
  ///
  /// In en, this message translates to:
  /// **'{name} can now sign in'**
  String teamFormCreated(String name);

  /// No description provided for @teamShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share the sign-in details'**
  String get teamShareTitle;

  /// No description provided for @teamShareHint.
  ///
  /// In en, this message translates to:
  /// **'Send these to {name} on WhatsApp or tell them in person.'**
  String teamShareHint(String name);

  /// No description provided for @teamShareMessage.
  ///
  /// In en, this message translates to:
  /// **'PharmaCash sign-in\nMobile: {phone}\nTemporary password: {password}\nYou\'ll choose your own password after signing in.'**
  String teamShareMessage(String phone, String password);

  /// No description provided for @teamShareCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy details'**
  String get teamShareCopy;

  /// No description provided for @teamDetailDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get teamDetailDetails;

  /// No description provided for @teamDetailSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get teamDetailSaveChanges;

  /// No description provided for @teamDetailSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get teamDetailSaved;

  /// No description provided for @teamDetailAccess.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get teamDetailAccess;

  /// No description provided for @teamDetailActive.
  ///
  /// In en, this message translates to:
  /// **'Can sign in'**
  String get teamDetailActive;

  /// No description provided for @teamDetailActiveHint.
  ///
  /// In en, this message translates to:
  /// **'Turning this off signs them out everywhere.'**
  String get teamDetailActiveHint;

  /// No description provided for @teamDetailResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get teamDetailResetPassword;

  /// No description provided for @teamDetailResetHint.
  ///
  /// In en, this message translates to:
  /// **'Gives them a new temporary password and signs them out.'**
  String get teamDetailResetHint;

  /// No description provided for @teamDetailResetDone.
  ///
  /// In en, this message translates to:
  /// **'Password reset'**
  String get teamDetailResetDone;

  /// No description provided for @teamDetailSignOutEverywhere.
  ///
  /// In en, this message translates to:
  /// **'Sign out of all devices'**
  String get teamDetailSignOutEverywhere;

  /// No description provided for @teamDetailSignOutEverywhereHint.
  ///
  /// In en, this message translates to:
  /// **'Use this if a phone is lost or shared.'**
  String get teamDetailSignOutEverywhereHint;

  /// No description provided for @teamDetailSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Signed out everywhere'**
  String get teamDetailSignedOut;

  /// No description provided for @teamDetailLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked after too many wrong passwords. Resetting the password unlocks it.'**
  String get teamDetailLocked;

  /// No description provided for @teamDetailLastSignIn.
  ///
  /// In en, this message translates to:
  /// **'Last sign-in'**
  String get teamDetailLastSignIn;

  /// No description provided for @teamDetailNotFound.
  ///
  /// In en, this message translates to:
  /// **'This person isn\'t on your team.'**
  String get teamDetailNotFound;

  /// No description provided for @branchesTitle.
  ///
  /// In en, this message translates to:
  /// **'Branches'**
  String get branchesTitle;

  /// No description provided for @branchesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} pharmacies'**
  String branchesSubtitle(int count);

  /// No description provided for @branchesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add branch'**
  String get branchesAdd;

  /// No description provided for @branchesMain.
  ///
  /// In en, this message translates to:
  /// **'Main branch'**
  String get branchesMain;

  /// No description provided for @branchesClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get branchesClosed;

  /// No description provided for @branchesShowClosed.
  ///
  /// In en, this message translates to:
  /// **'Show closed'**
  String get branchesShowClosed;

  /// No description provided for @branchesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No branches yet'**
  String get branchesEmpty;

  /// No description provided for @branchesFormNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New branch'**
  String get branchesFormNewTitle;

  /// No description provided for @branchesFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit branch'**
  String get branchesFormEditTitle;

  /// No description provided for @branchesFormCode.
  ///
  /// In en, this message translates to:
  /// **'Branch code'**
  String get branchesFormCode;

  /// No description provided for @branchesFormCodeHint.
  ///
  /// In en, this message translates to:
  /// **'A short ID like MAYURA-CB. It can\'t be changed later.'**
  String get branchesFormCodeHint;

  /// No description provided for @branchesFormName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get branchesFormName;

  /// No description provided for @branchesFormArea.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get branchesFormArea;

  /// No description provided for @branchesFormAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get branchesFormAddress;

  /// No description provided for @branchesFormPhone.
  ///
  /// In en, this message translates to:
  /// **'Branch phone'**
  String get branchesFormPhone;

  /// No description provided for @branchesFormIsMain.
  ///
  /// In en, this message translates to:
  /// **'Main branch'**
  String get branchesFormIsMain;

  /// No description provided for @branchesFormOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get branchesFormOpen;

  /// No description provided for @branchesFormOpenHint.
  ///
  /// In en, this message translates to:
  /// **'Closed branches are hidden from staff.'**
  String get branchesFormOpenHint;

  /// No description provided for @branchesFormCreate.
  ///
  /// In en, this message translates to:
  /// **'Add branch'**
  String get branchesFormCreate;

  /// No description provided for @branchesFormCreated.
  ///
  /// In en, this message translates to:
  /// **'{name} added'**
  String branchesFormCreated(String name);

  /// No description provided for @branchesFormSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get branchesFormSaved;

  /// No description provided for @errorsInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'That mobile number and password don\'t match.'**
  String get errorsInvalidCredentials;

  /// No description provided for @errorsAccountLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong attempts. Try again in a few minutes, or ask your owner to reset your password.'**
  String get errorsAccountLocked;

  /// No description provided for @errorsAccountDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been turned off. Please talk to your owner.'**
  String get errorsAccountDisabled;

  /// No description provided for @errorsRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a minute and try again.'**
  String get errorsRateLimited;

  /// No description provided for @errorsNoBranchAccess.
  ///
  /// In en, this message translates to:
  /// **'You\'re not assigned to an open branch yet. Please ask your owner.'**
  String get errorsNoBranchAccess;

  /// No description provided for @errorsBranchAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'You can\'t work at that branch.'**
  String get errorsBranchAccessDenied;

  /// No description provided for @errorsBranchNotSelected.
  ///
  /// In en, this message translates to:
  /// **'Choose the branch you\'re working at first.'**
  String get errorsBranchNotSelected;

  /// No description provided for @errorsPasswordChangeRequired.
  ///
  /// In en, this message translates to:
  /// **'Set your own password to continue.'**
  String get errorsPasswordChangeRequired;

  /// No description provided for @errorsInvalidCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Your current password is wrong.'**
  String get errorsInvalidCurrentPassword;

  /// No description provided for @errorsWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Please choose a stronger password.'**
  String get errorsWeakPassword;

  /// No description provided for @errorsNoPasswordSet.
  ///
  /// In en, this message translates to:
  /// **'You sign in with Google. Ask your owner to set a password.'**
  String get errorsNoPasswordSet;

  /// No description provided for @errorsPhoneTaken.
  ///
  /// In en, this message translates to:
  /// **'Someone already uses this mobile number.'**
  String get errorsPhoneTaken;

  /// No description provided for @errorsEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'Someone already uses this email.'**
  String get errorsEmailTaken;

  /// No description provided for @errorsBranchCodeTaken.
  ///
  /// In en, this message translates to:
  /// **'A branch with this code already exists.'**
  String get errorsBranchCodeTaken;

  /// No description provided for @errorsLastAdmin.
  ///
  /// In en, this message translates to:
  /// **'There must always be at least one active admin.'**
  String get errorsLastAdmin;

  /// No description provided for @errorsCannotModifySelf.
  ///
  /// In en, this message translates to:
  /// **'You can\'t remove your own access.'**
  String get errorsCannotModifySelf;

  /// No description provided for @errorsAdminRequired.
  ///
  /// In en, this message translates to:
  /// **'Only the owner or an admin can do this.'**
  String get errorsAdminRequired;

  /// No description provided for @errorsGoogleAccountNotRegistered.
  ///
  /// In en, this message translates to:
  /// **'This Google account isn\'t registered. Ask your owner to add your email.'**
  String get errorsGoogleAccountNotRegistered;

  /// No description provided for @errorsGoogleEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Your Google email address isn\'t verified.'**
  String get errorsGoogleEmailNotVerified;

  /// No description provided for @errorsGoogleFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in didn\'t work. Please try again.'**
  String get errorsGoogleFailed;

  /// No description provided for @errorsSessionEnded.
  ///
  /// In en, this message translates to:
  /// **'Your session ended. Please sign in again.'**
  String get errorsSessionEnded;

  /// No description provided for @errorsOriginNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This app isn\'t allowed to reach the server yet.'**
  String get errorsOriginNotAllowed;

  /// No description provided for @errorsValidationError.
  ///
  /// In en, this message translates to:
  /// **'Some details look wrong. Please check and try again.'**
  String get errorsValidationError;

  /// No description provided for @errorsNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find that.'**
  String get errorsNotFound;

  /// No description provided for @errorsNetwork.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach PharmaCash. Check your internet connection.'**
  String get errorsNetwork;

  /// No description provided for @errorsGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorsGeneric;

  /// No description provided for @validationPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit Indian mobile number.'**
  String get validationPhone;

  /// No description provided for @validationName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name (at least 2 letters).'**
  String get validationName;

  /// No description provided for @validationEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get validationEmail;

  /// No description provided for @validationRequired.
  ///
  /// In en, this message translates to:
  /// **'This is needed.'**
  String get validationRequired;

  /// No description provided for @validationBranchCode.
  ///
  /// In en, this message translates to:
  /// **'Use 2–32 capital letters, numbers or dashes.'**
  String get validationBranchCode;

  /// No description provided for @validationBranchesRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one branch.'**
  String get validationBranchesRequired;

  /// No description provided for @offlineTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get offlineTitle;

  /// No description provided for @offlineBody.
  ///
  /// In en, this message translates to:
  /// **'PharmaCash needs the internet to sign in and save changes. It\'ll work again as soon as you\'re back online.'**
  String get offlineBody;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Who\'s using PharmaCash?'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose once — you can switch later.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'I\'m a customer'**
  String get welcomeCustomerTitle;

  /// No description provided for @welcomeCustomerHint.
  ///
  /// In en, this message translates to:
  /// **'See your PharmaCash and pay at the counter.'**
  String get welcomeCustomerHint;

  /// No description provided for @welcomeStaffTitle.
  ///
  /// In en, this message translates to:
  /// **'I work at the pharmacy'**
  String get welcomeStaffTitle;

  /// No description provided for @welcomeStaffHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in to the counter.'**
  String get welcomeStaffHint;

  /// No description provided for @switchToCustomer.
  ///
  /// In en, this message translates to:
  /// **'Use as a customer'**
  String get switchToCustomer;

  /// No description provided for @switchToStaff.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy staff sign-in'**
  String get switchToStaff;

  /// No description provided for @navMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get navMoney;

  /// No description provided for @navWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get navWallet;

  /// No description provided for @navPay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get navPay;

  /// No description provided for @counterGive.
  ///
  /// In en, this message translates to:
  /// **'Give rupees'**
  String get counterGive;

  /// No description provided for @counterGiveHint.
  ///
  /// In en, this message translates to:
  /// **'Reward a customer\'s purchase'**
  String get counterGiveHint;

  /// No description provided for @counterTake.
  ///
  /// In en, this message translates to:
  /// **'Take payment'**
  String get counterTake;

  /// No description provided for @counterTakeHint.
  ///
  /// In en, this message translates to:
  /// **'Customer pays with PharmaCash'**
  String get counterTakeHint;

  /// No description provided for @counterBalance.
  ///
  /// In en, this message translates to:
  /// **'Your balance {amount}'**
  String counterBalance(String amount);

  /// No description provided for @counterNeedsBranch.
  ///
  /// In en, this message translates to:
  /// **'Choose the branch you\'re working at first.'**
  String get counterNeedsBranch;

  /// No description provided for @customerReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to use'**
  String get customerReady;

  /// No description provided for @customerArriving.
  ///
  /// In en, this message translates to:
  /// **'Arriving'**
  String get customerArriving;

  /// No description provided for @customerExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'{amount} expires soon'**
  String customerExpiringSoon(String amount);

  /// No description provided for @customerNew.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get customerNew;

  /// No description provided for @customerNewHint.
  ///
  /// In en, this message translates to:
  /// **'Their wallet is created with this first give.'**
  String get customerNewHint;

  /// No description provided for @customerNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer\'s name'**
  String get customerNameLabel;

  /// No description provided for @customerPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer\'s mobile number'**
  String get customerPhoneLabel;

  /// No description provided for @counterFind.
  ///
  /// In en, this message translates to:
  /// **'Find customer'**
  String get counterFind;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @amountOther.
  ///
  /// In en, this message translates to:
  /// **'Other amount'**
  String get amountOther;

  /// No description provided for @amountYourBalance.
  ///
  /// In en, this message translates to:
  /// **'Your balance {amount}'**
  String amountYourBalance(String amount);

  /// No description provided for @amountMaxPerGive.
  ///
  /// In en, this message translates to:
  /// **'Most per give {amount}'**
  String amountMaxPerGive(String amount);

  /// No description provided for @giveTitle.
  ///
  /// In en, this message translates to:
  /// **'Give PharmaCash'**
  String get giveTitle;

  /// No description provided for @giveSubmit.
  ///
  /// In en, this message translates to:
  /// **'Give {amount}'**
  String giveSubmit(String amount);

  /// No description provided for @giveDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'{amount} given'**
  String giveDoneTitle(String amount);

  /// No description provided for @giveDoneUsable.
  ///
  /// In en, this message translates to:
  /// **'Usable from {when}'**
  String giveDoneUsable(String when);

  /// No description provided for @giveDoneExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String giveDoneExpires(String date);

  /// No description provided for @giveUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get giveUndo;

  /// No description provided for @giveUndoConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Undo this give?'**
  String get giveUndoConfirmTitle;

  /// No description provided for @giveUndoConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The {amount} goes back to your balance. The customer won\'t get it.'**
  String giveUndoConfirmBody(String amount);

  /// No description provided for @giveUndone.
  ///
  /// In en, this message translates to:
  /// **'Undone. {amount} is back in your balance.'**
  String giveUndone(String amount);

  /// No description provided for @giveAppCode.
  ///
  /// In en, this message translates to:
  /// **'App code for the customer'**
  String get giveAppCode;

  /// No description provided for @giveAppCodeHint.
  ///
  /// In en, this message translates to:
  /// **'They use it once to set up the PharmaCash app.'**
  String get giveAppCodeHint;

  /// No description provided for @giveAppCodeValid.
  ///
  /// In en, this message translates to:
  /// **'Valid until {when}'**
  String giveAppCodeValid(String when);

  /// No description provided for @giveAppCodeMessage.
  ///
  /// In en, this message translates to:
  /// **'Your PharmaCash code: {code}\nOpen the PharmaCash app, choose \"I have a code from the pharmacy\" and enter your mobile number with this code.'**
  String giveAppCodeMessage(String code);

  /// No description provided for @giveAnother.
  ///
  /// In en, this message translates to:
  /// **'Give another'**
  String get giveAnother;

  /// No description provided for @stampGiven.
  ///
  /// In en, this message translates to:
  /// **'GIVEN'**
  String get stampGiven;

  /// No description provided for @stampPaid.
  ///
  /// In en, this message translates to:
  /// **'PAID'**
  String get stampPaid;

  /// No description provided for @collectTitle.
  ///
  /// In en, this message translates to:
  /// **'Take payment'**
  String get collectTitle;

  /// No description provided for @collectScan.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get collectScan;

  /// No description provided for @collectPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get collectPhone;

  /// No description provided for @collectScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the customer\'s PharmaCash QR.'**
  String get collectScanHint;

  /// No description provided for @collectCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off. Allow it in Settings, or use the phone number.'**
  String get collectCameraDenied;

  /// No description provided for @collectCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No camera available here. Use the phone number instead.'**
  String get collectCameraUnavailable;

  /// No description provided for @collectUsePhone.
  ///
  /// In en, this message translates to:
  /// **'Use phone number'**
  String get collectUsePhone;

  /// No description provided for @collectAll.
  ///
  /// In en, this message translates to:
  /// **'All {amount}'**
  String collectAll(String amount);

  /// No description provided for @collectSubmit.
  ///
  /// In en, this message translates to:
  /// **'Take {amount}'**
  String collectSubmit(String amount);

  /// No description provided for @collectSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code to customer'**
  String get collectSendCode;

  /// No description provided for @collectAskPin.
  ///
  /// In en, this message translates to:
  /// **'Ask for the customer\'s PIN'**
  String get collectAskPin;

  /// No description provided for @collectCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the customer\'s code'**
  String get collectCodeTitle;

  /// No description provided for @collectCodeHint.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to the customer on WhatsApp.'**
  String get collectCodeHint;

  /// No description provided for @collectCodeExpires.
  ///
  /// In en, this message translates to:
  /// **'Code expires in {time}'**
  String collectCodeExpires(String time);

  /// No description provided for @collectPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer enters their PIN'**
  String get collectPinTitle;

  /// No description provided for @collectPinHint.
  ///
  /// In en, this message translates to:
  /// **'Hand the phone to the customer.'**
  String get collectPinHint;

  /// No description provided for @collectConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm payment'**
  String get collectConfirm;

  /// No description provided for @collectDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid'**
  String collectDoneTitle(String amount);

  /// No description provided for @collectDoneRemaining.
  ///
  /// In en, this message translates to:
  /// **'{amount} left in their wallet'**
  String collectDoneRemaining(String amount);

  /// No description provided for @collectAnother.
  ///
  /// In en, this message translates to:
  /// **'Take another payment'**
  String get collectAnother;

  /// No description provided for @walletTitle.
  ///
  /// In en, this message translates to:
  /// **'Your PharmaCash'**
  String get walletTitle;

  /// No description provided for @walletBalanceHint.
  ///
  /// In en, this message translates to:
  /// **'Rupees you can give to customers'**
  String get walletBalanceHint;

  /// No description provided for @walletRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get walletRecent;

  /// No description provided for @walletEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet'**
  String get walletEmpty;

  /// No description provided for @walletEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Ask your owner to send you PharmaCash to give.'**
  String get walletEmptyHint;

  /// No description provided for @ledgerIssue.
  ///
  /// In en, this message translates to:
  /// **'Received from owner'**
  String get ledgerIssue;

  /// No description provided for @ledgerRecall.
  ///
  /// In en, this message translates to:
  /// **'Taken back by owner'**
  String get ledgerRecall;

  /// No description provided for @ledgerGive.
  ///
  /// In en, this message translates to:
  /// **'Given to customer'**
  String get ledgerGive;

  /// No description provided for @ledgerGiveCancel.
  ///
  /// In en, this message translates to:
  /// **'Give undone'**
  String get ledgerGiveCancel;

  /// No description provided for @ledgerRedeem.
  ///
  /// In en, this message translates to:
  /// **'Customer paid'**
  String get ledgerRedeem;

  /// No description provided for @ledgerRedeemReverse.
  ///
  /// In en, this message translates to:
  /// **'Payment reversed'**
  String get ledgerRedeemReverse;

  /// No description provided for @ledgerBy.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String ledgerBy(String name);

  /// No description provided for @ledgerBalanceAfter.
  ///
  /// In en, this message translates to:
  /// **'Balance {amount}'**
  String ledgerBalanceAfter(String amount);

  /// No description provided for @moneyTitle.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get moneyTitle;

  /// No description provided for @moneySubtitle.
  ///
  /// In en, this message translates to:
  /// **'PharmaCash across your pharmacies'**
  String get moneySubtitle;

  /// No description provided for @moneyDays7.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get moneyDays7;

  /// No description provided for @moneyDays30.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get moneyDays30;

  /// No description provided for @moneyDays90.
  ///
  /// In en, this message translates to:
  /// **'90 days'**
  String get moneyDays90;

  /// No description provided for @moneyGiven.
  ///
  /// In en, this message translates to:
  /// **'Given'**
  String get moneyGiven;

  /// No description provided for @moneyRedeemed.
  ///
  /// In en, this message translates to:
  /// **'Spent by customers'**
  String get moneyRedeemed;

  /// No description provided for @moneyExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get moneyExpired;

  /// No description provided for @moneyIssued.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get moneyIssued;

  /// No description provided for @moneyStaffFloat.
  ///
  /// In en, this message translates to:
  /// **'With staff'**
  String get moneyStaffFloat;

  /// No description provided for @moneyCustomerAvailable.
  ///
  /// In en, this message translates to:
  /// **'Ready with customers'**
  String get moneyCustomerAvailable;

  /// No description provided for @moneyCustomerPending.
  ///
  /// In en, this message translates to:
  /// **'Arriving'**
  String get moneyCustomerPending;

  /// No description provided for @moneyCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get moneyCustomers;

  /// No description provided for @moneyNewCustomers.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String moneyNewCustomers(String count);

  /// No description provided for @moneyByBranch.
  ///
  /// In en, this message translates to:
  /// **'By branch'**
  String get moneyByBranch;

  /// No description provided for @moneyStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff balances'**
  String get moneyStaff;

  /// No description provided for @moneySend.
  ///
  /// In en, this message translates to:
  /// **'Send rupees'**
  String get moneySend;

  /// No description provided for @moneyTakeBack.
  ///
  /// In en, this message translates to:
  /// **'Take back'**
  String get moneyTakeBack;

  /// No description provided for @moneySendTitle.
  ///
  /// In en, this message translates to:
  /// **'Send rupees to {name}'**
  String moneySendTitle(String name);

  /// No description provided for @moneyTakeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Take back from {name}'**
  String moneyTakeBackTitle(String name);

  /// No description provided for @moneyNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get moneyNote;

  /// No description provided for @moneySent.
  ///
  /// In en, this message translates to:
  /// **'{amount} sent to {name}'**
  String moneySent(String amount, String name);

  /// No description provided for @moneyTakenBack.
  ///
  /// In en, this message translates to:
  /// **'{amount} taken back from {name}'**
  String moneyTakenBack(String amount, String name);

  /// No description provided for @moneyLedger.
  ///
  /// In en, this message translates to:
  /// **'All movements'**
  String get moneyLedger;

  /// No description provided for @moneyFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get moneyFilterAll;

  /// No description provided for @moneyLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get moneyLoadMore;

  /// No description provided for @moneyReverse.
  ///
  /// In en, this message translates to:
  /// **'Reverse'**
  String get moneyReverse;

  /// No description provided for @moneyReverseTitle.
  ///
  /// In en, this message translates to:
  /// **'Reverse this payment?'**
  String get moneyReverseTitle;

  /// No description provided for @moneyReverseHint.
  ///
  /// In en, this message translates to:
  /// **'The customer gets the rupees back.'**
  String get moneyReverseHint;

  /// No description provided for @moneyReverseReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get moneyReverseReason;

  /// No description provided for @moneyReversed.
  ///
  /// In en, this message translates to:
  /// **'Payment reversed'**
  String get moneyReversed;

  /// No description provided for @moneyMaxGive.
  ///
  /// In en, this message translates to:
  /// **'Most per give'**
  String get moneyMaxGive;

  /// No description provided for @moneyMaxGiveHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for no limit.'**
  String get moneyMaxGiveHint;

  /// No description provided for @moneyNoLimit.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get moneyNoLimit;

  /// No description provided for @moneySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get moneySaved;

  /// No description provided for @moneyLast30.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get moneyLast30;

  /// No description provided for @customerLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Your PharmaCash'**
  String get customerLoginTitle;

  /// No description provided for @customerLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your mobile number to see your rupees and pay at the counter.'**
  String get customerLoginSubtitle;

  /// No description provided for @customerSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code on WhatsApp'**
  String get customerSendCode;

  /// No description provided for @customerCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get customerCodeLabel;

  /// No description provided for @customerCodeSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to {phone} on WhatsApp.'**
  String customerCodeSent(String phone);

  /// No description provided for @customerResendIn.
  ///
  /// In en, this message translates to:
  /// **'Send again in {seconds}s'**
  String customerResendIn(String seconds);

  /// No description provided for @customerResend.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get customerResend;

  /// No description provided for @customerVerify.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get customerVerify;

  /// No description provided for @customerChangeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get customerChangeNumber;

  /// No description provided for @customerHaveCode.
  ///
  /// In en, this message translates to:
  /// **'I have a code from the pharmacy'**
  String get customerHaveCode;

  /// No description provided for @customerActivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up with your code'**
  String get customerActivateTitle;

  /// No description provided for @customerActivationCode.
  ///
  /// In en, this message translates to:
  /// **'Code from the pharmacy'**
  String get customerActivationCode;

  /// No description provided for @customerChoosePin.
  ///
  /// In en, this message translates to:
  /// **'Choose a 4-digit PIN'**
  String get customerChoosePin;

  /// No description provided for @customerConfirmPin.
  ///
  /// In en, this message translates to:
  /// **'Type the PIN again'**
  String get customerConfirmPin;

  /// No description provided for @customerPinMismatch.
  ///
  /// In en, this message translates to:
  /// **'The PINs don\'t match.'**
  String get customerPinMismatch;

  /// No description provided for @customerActivate.
  ///
  /// In en, this message translates to:
  /// **'Set up wallet'**
  String get customerActivate;

  /// No description provided for @customerPinLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign in with PIN'**
  String get customerPinLogin;

  /// No description provided for @customerPin.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get customerPin;

  /// No description provided for @customerReadyToUse.
  ///
  /// In en, this message translates to:
  /// **'ready to use'**
  String get customerReadyToUse;

  /// No description provided for @customerWalletEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No PharmaCash yet'**
  String get customerWalletEmptyTitle;

  /// No description provided for @customerWalletEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Shop at our pharmacies to earn rupees for your next visit.'**
  String get customerWalletEmptyHint;

  /// No description provided for @customerArrives.
  ///
  /// In en, this message translates to:
  /// **'{amount} arrives {when}'**
  String customerArrives(String amount, String when);

  /// No description provided for @customerArrivesIn.
  ///
  /// In en, this message translates to:
  /// **'in {time}'**
  String customerArrivesIn(String time);

  /// No description provided for @customerExpiringNote.
  ///
  /// In en, this message translates to:
  /// **'{amount} expires on {date}. Use it soon.'**
  String customerExpiringNote(String amount, String date);

  /// No description provided for @customerPayCta.
  ///
  /// In en, this message translates to:
  /// **'Pay at the counter'**
  String get customerPayCta;

  /// No description provided for @customerRupees.
  ///
  /// In en, this message translates to:
  /// **'Your rupees'**
  String get customerRupees;

  /// No description provided for @customerLotFrom.
  ///
  /// In en, this message translates to:
  /// **'From {branch}'**
  String customerLotFrom(String branch);

  /// No description provided for @customerLotExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String customerLotExpires(String date);

  /// No description provided for @customerLotArrives.
  ///
  /// In en, this message translates to:
  /// **'Usable from {when}'**
  String customerLotArrives(String when);

  /// No description provided for @customerActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get customerActivity;

  /// No description provided for @activityReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get activityReceived;

  /// No description provided for @activitySpent.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get activitySpent;

  /// No description provided for @activityCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get activityCancelled;

  /// No description provided for @activityRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get activityRefunded;

  /// No description provided for @customerPayTitle.
  ///
  /// In en, this message translates to:
  /// **'Show this at the counter'**
  String get customerPayTitle;

  /// No description provided for @customerPayHint.
  ///
  /// In en, this message translates to:
  /// **'The pharmacist scans it to take your payment.'**
  String get customerPayHint;

  /// No description provided for @customerPayRefreshing.
  ///
  /// In en, this message translates to:
  /// **'New code in {seconds}s'**
  String customerPayRefreshing(String seconds);

  /// No description provided for @customerPayAvailable.
  ///
  /// In en, this message translates to:
  /// **'{amount} ready to use'**
  String customerPayAvailable(String amount);

  /// No description provided for @customerMeCard.
  ///
  /// In en, this message translates to:
  /// **'Wallet card'**
  String get customerMeCard;

  /// No description provided for @customerNameField.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get customerNameField;

  /// No description provided for @customerAddName.
  ///
  /// In en, this message translates to:
  /// **'Add your name'**
  String get customerAddName;

  /// No description provided for @customerChangePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get customerChangePin;

  /// No description provided for @customerCurrentPin.
  ///
  /// In en, this message translates to:
  /// **'Current PIN'**
  String get customerCurrentPin;

  /// No description provided for @customerNewPin.
  ///
  /// In en, this message translates to:
  /// **'New PIN'**
  String get customerNewPin;

  /// No description provided for @customerPinChanged.
  ///
  /// In en, this message translates to:
  /// **'PIN changed'**
  String get customerPinChanged;

  /// No description provided for @customerSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get customerSignOut;

  /// No description provided for @timeTodayAt.
  ///
  /// In en, this message translates to:
  /// **'today at {time}'**
  String timeTodayAt(String time);

  /// No description provided for @timeTomorrowAt.
  ///
  /// In en, this message translates to:
  /// **'tomorrow at {time}'**
  String timeTomorrowAt(String time);

  /// No description provided for @errorsInsufficientFloat.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have enough PharmaCash to give. Ask your owner to top you up.'**
  String get errorsInsufficientFloat;

  /// No description provided for @errorsAmountTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That\'s more than the most you can give in one go.'**
  String get errorsAmountTooLarge;

  /// No description provided for @errorsCannotGiveToSelf.
  ///
  /// In en, this message translates to:
  /// **'You can\'t give PharmaCash to your own number.'**
  String get errorsCannotGiveToSelf;

  /// No description provided for @errorsInsufficientBalance.
  ///
  /// In en, this message translates to:
  /// **'The customer doesn\'t have that much PharmaCash ready to use.'**
  String get errorsInsufficientBalance;

  /// No description provided for @errorsQrInvalid.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t a PharmaCash payment code.'**
  String get errorsQrInvalid;

  /// No description provided for @errorsQrExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Ask the customer to show a fresh one.'**
  String get errorsQrExpired;

  /// No description provided for @errorsQrUsed.
  ///
  /// In en, this message translates to:
  /// **'This code was already used. Ask for a fresh one.'**
  String get errorsQrUsed;

  /// No description provided for @errorsOtpInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code isn\'t right.'**
  String get errorsOtpInvalid;

  /// No description provided for @errorsOtpExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Start again.'**
  String get errorsOtpExpired;

  /// No description provided for @errorsOtpTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong tries. Start again.'**
  String get errorsOtpTooManyAttempts;

  /// No description provided for @errorsOtpRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many codes. Please wait a little and try again.'**
  String get errorsOtpRateLimited;

  /// No description provided for @errorsOtpSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the WhatsApp code. Try again.'**
  String get errorsOtpSendFailed;

  /// No description provided for @errorsPinInvalid.
  ///
  /// In en, this message translates to:
  /// **'That PIN isn\'t right.'**
  String get errorsPinInvalid;

  /// No description provided for @errorsPinLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong PINs. Try again later.'**
  String get errorsPinLocked;

  /// No description provided for @errorsPinNotSet.
  ///
  /// In en, this message translates to:
  /// **'This customer hasn\'t set a wallet PIN yet.'**
  String get errorsPinNotSet;

  /// No description provided for @errorsCustomerNotFound.
  ///
  /// In en, this message translates to:
  /// **'No PharmaCash wallet for this number yet.'**
  String get errorsCustomerNotFound;

  /// No description provided for @errorsChannelDisabled.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method is turned off.'**
  String get errorsChannelDisabled;

  /// No description provided for @errorsCreditNotCancellable.
  ///
  /// In en, this message translates to:
  /// **'The customer can already use these rupees, so it can\'t be undone.'**
  String get errorsCreditNotCancellable;

  /// No description provided for @errorsCreditAlreadyCancelled.
  ///
  /// In en, this message translates to:
  /// **'This was already undone.'**
  String get errorsCreditAlreadyCancelled;

  /// No description provided for @errorsRedemptionAlreadyReversed.
  ///
  /// In en, this message translates to:
  /// **'This payment was already reversed.'**
  String get errorsRedemptionAlreadyReversed;

  /// No description provided for @errorsDuplicateRequest.
  ///
  /// In en, this message translates to:
  /// **'This was already sent. Check before trying again.'**
  String get errorsDuplicateRequest;

  /// No description provided for @errorsActivationInvalid.
  ///
  /// In en, this message translates to:
  /// **'That activation code isn\'t right.'**
  String get errorsActivationInvalid;

  /// No description provided for @errorsActivationExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Ask at the pharmacy for a new one.'**
  String get errorsActivationExpired;

  /// No description provided for @errorsWeakPin.
  ///
  /// In en, this message translates to:
  /// **'Choose a PIN that\'s harder to guess.'**
  String get errorsWeakPin;

  /// No description provided for @customerPinLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'That number and PIN don\'t match.'**
  String get customerPinLoginFailed;

  /// No description provided for @validationPin.
  ///
  /// In en, this message translates to:
  /// **'Enter 4 digits.'**
  String get validationPin;

  /// No description provided for @validationAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount.'**
  String get validationAmount;

  /// No description provided for @validationOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code.'**
  String get validationOtp;

  /// No description provided for @validationActivationCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 8-character code.'**
  String get validationActivationCode;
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
      <String>['en', 'kn', 'te'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'kn':
      return AppLocalizationsKn();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
