// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'PharmaCash';

  @override
  String get appTagline => 'Rupees that bring customers back';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonSave => 'Save';

  @override
  String get commonSaving => 'Saving…';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonBack => 'Back';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonDone => 'Done';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonCopied => 'Copied';

  @override
  String get commonOptional => 'Optional';

  @override
  String get commonYou => 'You';

  @override
  String get commonNever => 'Never';

  @override
  String get commonShow => 'Show';

  @override
  String get commonHide => 'Hide';

  @override
  String get commonShare => 'Share';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageEn => 'English';

  @override
  String get languageKn => 'ಕನ್ನಡ';

  @override
  String get languageTe => 'తెలుగు';

  @override
  String get loginEyebrow => 'Staff sign-in';

  @override
  String get loginTitle => 'Open the counter';

  @override
  String get loginSubtitle =>
      'Sign in with the mobile number your owner registered.';

  @override
  String get loginPhone => 'Mobile number';

  @override
  String get loginPhonePlaceholder => '98765 43210';

  @override
  String get loginPassword => 'Password';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String get loginSubmitting => 'Signing in…';

  @override
  String get loginOr => 'or';

  @override
  String get loginNoAccount =>
      'New here? Your owner creates staff accounts from the Team page.';

  @override
  String get loginForgot => 'Forgot your password? Ask your owner to reset it.';

  @override
  String loginWelcome(String name) {
    return 'Welcome, $name';
  }

  @override
  String get passwordEyebrow => 'First sign-in';

  @override
  String get passwordTitle => 'Make the password yours';

  @override
  String get passwordSubtitle =>
      'Your owner gave you a temporary password. Choose a new one that only you know.';

  @override
  String get passwordChangeTitle => 'Change password';

  @override
  String get passwordChangeSubtitle =>
      'You\'ll stay signed in here. Other devices will be signed out.';

  @override
  String get passwordCurrent => 'Current password';

  @override
  String get passwordCurrentTemp => 'Temporary password';

  @override
  String get passwordNext => 'New password';

  @override
  String get passwordConfirm => 'Type the new password again';

  @override
  String get passwordRulesLength => 'At least 8 characters';

  @override
  String get passwordRulesNotDigits => 'Not only numbers';

  @override
  String get passwordRulesNoPhone => 'Doesn\'t contain your mobile number';

  @override
  String get passwordRulesNoSpaces => 'No spaces at the start or end';

  @override
  String get passwordRulesDifferent => 'Different from the current one';

  @override
  String get passwordRulesMatches => 'Both entries match';

  @override
  String get passwordSubmit => 'Save password';

  @override
  String get passwordSaved => 'Password saved';

  @override
  String get branchEyebrow => 'Today\'s counter';

  @override
  String get branchTitle => 'Where are you working today?';

  @override
  String get branchSubtitle => 'Tap your branch to go on duty.';

  @override
  String get branchMain => 'Main branch';

  @override
  String get branchOnDuty => 'On duty';

  @override
  String get branchSkip => 'Skip — I\'m only managing today';

  @override
  String branchStamped(String branch) {
    return 'On duty at $branch';
  }

  @override
  String get homeGreetingMorning => 'Good morning';

  @override
  String get homeGreetingAfternoon => 'Good afternoon';

  @override
  String get homeGreetingEvening => 'Good evening';

  @override
  String get homeOnDutyAt => 'On duty at';

  @override
  String get homeSwitchBranch => 'Switch branch';

  @override
  String get homeNoBranch => 'No branch chosen';

  @override
  String get homeNoBranchHint =>
      'Choose where you\'re working so your counter work is recorded there.';

  @override
  String get homeChooseBranch => 'Choose branch';

  @override
  String get homeCounterTitle => 'Counter';

  @override
  String get homeCounterHint =>
      'Giving and redeeming PharmaCash rupees for customers comes in the next update.';

  @override
  String get homeComingNext => 'Coming next';

  @override
  String get homeSetupTitle => 'Set up PharmaCash';

  @override
  String homeSetupProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get homeSetupDone => 'All set. Your pharmacies are ready.';

  @override
  String get homeSetupBranches => 'Add your branches';

  @override
  String get homeSetupStaff => 'Add your first staff member';

  @override
  String get homeSetupPasswords => 'Staff have set their own passwords';

  @override
  String get homeSetupGoogle => 'Sign in with Google once to link it';

  @override
  String get homeTeamTitle => 'Team at a glance';

  @override
  String homeStaffCount(int count) {
    return '$count staff';
  }

  @override
  String get homeOpenTeam => 'Open team';

  @override
  String get navHome => 'Home';

  @override
  String get navTeam => 'Team';

  @override
  String get navBranches => 'Branches';

  @override
  String get navMe => 'Me';

  @override
  String get rolesAdmin => 'Owner / Admin';

  @override
  String get rolesStaff => 'Counter staff';

  @override
  String get meCard => 'Staff card';

  @override
  String get meGoogle => 'Google linked';

  @override
  String get meGoogleNot => 'Google not linked';

  @override
  String get meWorksAt => 'Works at';

  @override
  String get meAllBranches => 'All branches';

  @override
  String get mePreferences => 'Preferences';

  @override
  String get meSecurity => 'Security';

  @override
  String get meChangePassword => 'Change password';

  @override
  String get meSignOut => 'Sign out';

  @override
  String get meSignOutAll => 'Sign out of all devices';

  @override
  String get meSignOutAllConfirm =>
      'This signs you out on every phone and computer, including this one.';

  @override
  String get meInstall => 'Install on this phone';

  @override
  String get meInstallHint =>
      'Opens like an app, straight from your home screen.';

  @override
  String get meInstallIos => 'Tap the Share button, then “Add to Home Screen”.';

  @override
  String get teamTitle => 'Team';

  @override
  String teamSubtitle(int count) {
    return '$count people';
  }

  @override
  String get teamAll => 'All';

  @override
  String get teamEveryone => 'Everyone';

  @override
  String get teamAdmins => 'Admins';

  @override
  String get teamStaff => 'Staff';

  @override
  String get teamAdd => 'Add member';

  @override
  String get teamEmpty => 'No one here yet';

  @override
  String get teamEmptyHint => 'Add staff so they can sign in at the counter.';

  @override
  String get teamStatusTempPassword => 'Temporary password';

  @override
  String get teamStatusLocked => 'Locked';

  @override
  String get teamStatusInactive => 'Turned off';

  @override
  String get teamStatusGoogle => 'Google';

  @override
  String get teamFormTitle => 'New team member';

  @override
  String get teamFormName => 'Full name';

  @override
  String get teamFormPhone => 'Mobile number';

  @override
  String get teamFormEmail => 'Google email';

  @override
  String get teamFormEmailHint => 'Optional. Lets them sign in with Google.';

  @override
  String get teamFormRole => 'Role';

  @override
  String get teamFormBranches => 'Branches they work at';

  @override
  String get teamFormBranchesHint => 'Admins can work at every branch.';

  @override
  String get teamFormTempPassword => 'Temporary password';

  @override
  String get teamFormTempPasswordHint =>
      'They\'ll replace it with their own on first sign-in.';

  @override
  String get teamFormGenerate => 'New';

  @override
  String get teamFormCreate => 'Create account';

  @override
  String teamFormCreated(String name) {
    return '$name can now sign in';
  }

  @override
  String get teamShareTitle => 'Share the sign-in details';

  @override
  String teamShareHint(String name) {
    return 'Send these to $name on WhatsApp or tell them in person.';
  }

  @override
  String teamShareMessage(String phone, String password) {
    return 'PharmaCash sign-in\nMobile: $phone\nTemporary password: $password\nYou\'ll choose your own password after signing in.';
  }

  @override
  String get teamShareCopy => 'Copy details';

  @override
  String get teamDetailDetails => 'Details';

  @override
  String get teamDetailSaveChanges => 'Save changes';

  @override
  String get teamDetailSaved => 'Saved';

  @override
  String get teamDetailAccess => 'Access';

  @override
  String get teamDetailActive => 'Can sign in';

  @override
  String get teamDetailActiveHint =>
      'Turning this off signs them out everywhere.';

  @override
  String get teamDetailResetPassword => 'Reset password';

  @override
  String get teamDetailResetHint =>
      'Gives them a new temporary password and signs them out.';

  @override
  String get teamDetailResetDone => 'Password reset';

  @override
  String get teamDetailSignOutEverywhere => 'Sign out of all devices';

  @override
  String get teamDetailSignOutEverywhereHint =>
      'Use this if a phone is lost or shared.';

  @override
  String get teamDetailSignedOut => 'Signed out everywhere';

  @override
  String get teamDetailLocked =>
      'Locked after too many wrong passwords. Resetting the password unlocks it.';

  @override
  String get teamDetailLastSignIn => 'Last sign-in';

  @override
  String get teamDetailNotFound => 'This person isn\'t on your team.';

  @override
  String get branchesTitle => 'Branches';

  @override
  String branchesSubtitle(int count) {
    return '$count pharmacies';
  }

  @override
  String get branchesAdd => 'Add branch';

  @override
  String get branchesMain => 'Main branch';

  @override
  String get branchesClosed => 'Closed';

  @override
  String get branchesShowClosed => 'Show closed';

  @override
  String get branchesEmpty => 'No branches yet';

  @override
  String get branchesFormNewTitle => 'New branch';

  @override
  String get branchesFormEditTitle => 'Edit branch';

  @override
  String get branchesFormCode => 'Branch code';

  @override
  String get branchesFormCodeHint =>
      'A short ID like MAYURA-CB. It can\'t be changed later.';

  @override
  String get branchesFormName => 'Name';

  @override
  String get branchesFormArea => 'Area';

  @override
  String get branchesFormAddress => 'Address';

  @override
  String get branchesFormPhone => 'Branch phone';

  @override
  String get branchesFormIsMain => 'Main branch';

  @override
  String get branchesFormOpen => 'Open';

  @override
  String get branchesFormOpenHint => 'Closed branches are hidden from staff.';

  @override
  String get branchesFormCreate => 'Add branch';

  @override
  String branchesFormCreated(String name) {
    return '$name added';
  }

  @override
  String get branchesFormSaved => 'Saved';

  @override
  String get errorsInvalidCredentials =>
      'That mobile number and password don\'t match.';

  @override
  String get errorsAccountLocked =>
      'Too many wrong attempts. Try again in a few minutes, or ask your owner to reset your password.';

  @override
  String get errorsAccountDisabled =>
      'This account has been turned off. Please talk to your owner.';

  @override
  String get errorsRateLimited =>
      'Too many attempts. Please wait a minute and try again.';

  @override
  String get errorsNoBranchAccess =>
      'You\'re not assigned to an open branch yet. Please ask your owner.';

  @override
  String get errorsBranchAccessDenied => 'You can\'t work at that branch.';

  @override
  String get errorsBranchNotSelected =>
      'Choose the branch you\'re working at first.';

  @override
  String get errorsPasswordChangeRequired =>
      'Set your own password to continue.';

  @override
  String get errorsInvalidCurrentPassword => 'Your current password is wrong.';

  @override
  String get errorsWeakPassword => 'Please choose a stronger password.';

  @override
  String get errorsNoPasswordSet =>
      'You sign in with Google. Ask your owner to set a password.';

  @override
  String get errorsPhoneTaken => 'Someone already uses this mobile number.';

  @override
  String get errorsEmailTaken => 'Someone already uses this email.';

  @override
  String get errorsBranchCodeTaken => 'A branch with this code already exists.';

  @override
  String get errorsLastAdmin =>
      'There must always be at least one active admin.';

  @override
  String get errorsCannotModifySelf => 'You can\'t remove your own access.';

  @override
  String get errorsAdminRequired => 'Only the owner or an admin can do this.';

  @override
  String get errorsGoogleAccountNotRegistered =>
      'This Google account isn\'t registered. Ask your owner to add your email.';

  @override
  String get errorsGoogleEmailNotVerified =>
      'Your Google email address isn\'t verified.';

  @override
  String get errorsGoogleFailed =>
      'Google sign-in didn\'t work. Please try again.';

  @override
  String get errorsSessionEnded => 'Your session ended. Please sign in again.';

  @override
  String get errorsOriginNotAllowed =>
      'This app isn\'t allowed to reach the server yet.';

  @override
  String get errorsValidationError =>
      'Some details look wrong. Please check and try again.';

  @override
  String get errorsNotFound => 'We couldn\'t find that.';

  @override
  String get errorsNetwork =>
      'Can\'t reach PharmaCash. Check your internet connection.';

  @override
  String get errorsGeneric => 'Something went wrong. Please try again.';

  @override
  String get validationPhone => 'Enter a 10-digit Indian mobile number.';

  @override
  String get validationName => 'Enter a name (at least 2 letters).';

  @override
  String get validationEmail => 'Enter a valid email address.';

  @override
  String get validationRequired => 'This is needed.';

  @override
  String get validationBranchCode =>
      'Use 2–32 capital letters, numbers or dashes.';

  @override
  String get validationBranchesRequired => 'Pick at least one branch.';

  @override
  String get offlineTitle => 'You\'re offline';

  @override
  String get offlineBody =>
      'PharmaCash needs the internet to sign in and save changes. It\'ll work again as soon as you\'re back online.';
}
