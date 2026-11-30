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
