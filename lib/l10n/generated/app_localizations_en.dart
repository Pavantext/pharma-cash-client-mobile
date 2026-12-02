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

  @override
  String get welcomeTitle => 'Who\'s using PharmaCash?';

  @override
  String get welcomeSubtitle => 'Choose once — you can switch later.';

  @override
  String get welcomeCustomerTitle => 'I\'m a customer';

  @override
  String get welcomeCustomerHint =>
      'See your PharmaCash and pay at the counter.';

  @override
  String get welcomeStaffTitle => 'I work at the pharmacy';

  @override
  String get welcomeStaffHint => 'Sign in to the counter.';

  @override
  String get switchToCustomer => 'Use as a customer';

  @override
  String get switchToStaff => 'Pharmacy staff sign-in';

  @override
  String get navMoney => 'Money';

  @override
  String get navWallet => 'Wallet';

  @override
  String get navPay => 'Pay';

  @override
  String get counterGive => 'Give rupees';

  @override
  String get counterGiveHint => 'Reward a customer\'s purchase';

  @override
  String get counterTake => 'Take payment';

  @override
  String get counterTakeHint => 'Customer pays with PharmaCash';

  @override
  String counterBalance(String amount) {
    return 'Your balance $amount';
  }

  @override
  String get counterNeedsBranch =>
      'Choose the branch you\'re working at first.';

  @override
  String get customerReady => 'Ready to use';

  @override
  String get customerArriving => 'Arriving';

  @override
  String customerExpiringSoon(String amount) {
    return '$amount expires soon';
  }

  @override
  String get customerNew => 'New customer';

  @override
  String get customerNewHint => 'Their wallet is created with this first give.';

  @override
  String get customerNameLabel => 'Customer\'s name';

  @override
  String get customerPhoneLabel => 'Customer\'s mobile number';

  @override
  String get counterFind => 'Find customer';

  @override
  String get amountLabel => 'Amount';

  @override
  String get amountOther => 'Other amount';

  @override
  String amountYourBalance(String amount) {
    return 'Your balance $amount';
  }

  @override
  String amountMaxPerGive(String amount) {
    return 'Most per give $amount';
  }

  @override
  String get giveTitle => 'Give PharmaCash';

  @override
  String giveSubmit(String amount) {
    return 'Give $amount';
  }

  @override
  String giveDoneTitle(String amount) {
    return '$amount given';
  }

  @override
  String giveDoneUsable(String when) {
    return 'Usable from $when';
  }

  @override
  String giveDoneExpires(String date) {
    return 'Expires $date';
  }

  @override
  String get giveUndo => 'Undo';

  @override
  String get giveUndoConfirmTitle => 'Undo this give?';

  @override
  String giveUndoConfirmBody(String amount) {
    return 'The $amount goes back to your balance. The customer won\'t get it.';
  }

  @override
  String giveUndone(String amount) {
    return 'Undone. $amount is back in your balance.';
  }

  @override
  String get giveAppCode => 'App code for the customer';

  @override
  String get giveAppCodeHint =>
      'They use it once to set up the PharmaCash app.';

  @override
  String giveAppCodeValid(String when) {
    return 'Valid until $when';
  }

  @override
  String giveAppCodeMessage(String code) {
    return 'Your PharmaCash code: $code\nOpen the PharmaCash app, choose \"I have a code from the pharmacy\" and enter your mobile number with this code.';
  }

  @override
  String get giveAnother => 'Give another';

  @override
  String get stampGiven => 'GIVEN';

  @override
  String get stampPaid => 'PAID';

  @override
  String get collectTitle => 'Take payment';

  @override
  String get collectScan => 'Scan QR';

  @override
  String get collectPhone => 'Phone number';

  @override
  String get collectScanHint =>
      'Point the camera at the customer\'s PharmaCash QR.';

  @override
  String get collectCameraDenied =>
      'Camera access is off. Allow it in Settings, or use the phone number.';

  @override
  String get collectCameraUnavailable =>
      'No camera available here. Use the phone number instead.';

  @override
  String get collectUsePhone => 'Use phone number';

  @override
  String collectAll(String amount) {
    return 'All $amount';
  }

  @override
  String collectSubmit(String amount) {
    return 'Take $amount';
  }

  @override
  String get collectSendCode => 'Send code to customer';

  @override
  String get collectAskPin => 'Ask for the customer\'s PIN';

  @override
  String get collectCodeTitle => 'Enter the customer\'s code';

  @override
  String get collectCodeHint =>
      'We sent a 6-digit code to the customer on WhatsApp.';

  @override
  String collectCodeExpires(String time) {
    return 'Code expires in $time';
  }

  @override
  String get collectPinTitle => 'Customer enters their PIN';

  @override
  String get collectPinHint => 'Hand the phone to the customer.';

  @override
  String get collectConfirm => 'Confirm payment';

  @override
  String collectDoneTitle(String amount) {
    return '$amount paid';
  }

  @override
  String collectDoneRemaining(String amount) {
    return '$amount left in their wallet';
  }

  @override
  String get collectAnother => 'Take another payment';

  @override
  String get walletTitle => 'Your PharmaCash';

  @override
  String get walletBalanceHint => 'Rupees you can give to customers';

  @override
  String get walletRecent => 'Recent';

  @override
  String get walletEmpty => 'Nothing yet';

  @override
  String get walletEmptyHint =>
      'Ask your owner to send you PharmaCash to give.';

  @override
  String get ledgerIssue => 'Received from owner';

  @override
  String get ledgerRecall => 'Taken back by owner';

  @override
  String get ledgerGive => 'Given to customer';

  @override
  String get ledgerGiveCancel => 'Give undone';

  @override
  String get ledgerRedeem => 'Customer paid';

  @override
  String get ledgerRedeemReverse => 'Payment reversed';

  @override
  String ledgerBy(String name) {
    return 'by $name';
  }

  @override
  String ledgerBalanceAfter(String amount) {
    return 'Balance $amount';
  }

  @override
  String get moneyTitle => 'Money';

  @override
  String get moneySubtitle => 'PharmaCash across your pharmacies';

  @override
  String get moneyDays7 => '7 days';

  @override
  String get moneyDays30 => '30 days';

  @override
  String get moneyDays90 => '90 days';

  @override
  String get moneyGiven => 'Given';

  @override
  String get moneyRedeemed => 'Spent by customers';

  @override
  String get moneyExpired => 'Expired';

  @override
  String get moneyIssued => 'Created';

  @override
  String get moneyStaffFloat => 'With staff';

  @override
  String get moneyCustomerAvailable => 'Ready with customers';

  @override
  String get moneyCustomerPending => 'Arriving';

  @override
  String get moneyCustomers => 'Customers';

  @override
  String moneyNewCustomers(String count) {
    return '$count new';
  }

  @override
  String get moneyByBranch => 'By branch';

  @override
  String get moneyStaff => 'Staff balances';

  @override
  String get moneySend => 'Send rupees';

  @override
  String get moneyTakeBack => 'Take back';

  @override
  String moneySendTitle(String name) {
    return 'Send rupees to $name';
  }

  @override
  String moneyTakeBackTitle(String name) {
    return 'Take back from $name';
  }

  @override
  String get moneyNote => 'Note';

  @override
  String moneySent(String amount, String name) {
    return '$amount sent to $name';
  }

  @override
  String moneyTakenBack(String amount, String name) {
    return '$amount taken back from $name';
  }

  @override
  String get moneyLedger => 'All movements';

  @override
  String get moneyFilterAll => 'All';

  @override
  String get moneyLoadMore => 'Load more';

  @override
  String get moneyReverse => 'Reverse';

  @override
  String get moneyReverseTitle => 'Reverse this payment?';

  @override
  String get moneyReverseHint => 'The customer gets the rupees back.';

  @override
  String get moneyReverseReason => 'Reason';

  @override
  String get moneyReversed => 'Payment reversed';

  @override
  String get moneyMaxGive => 'Most per give';

  @override
  String get moneyMaxGiveHint => 'Leave empty for no limit.';

  @override
  String get moneyNoLimit => 'No limit';

  @override
  String get moneySaved => 'Saved';

  @override
  String get moneyLast30 => 'Last 30 days';

  @override
  String get customerLoginTitle => 'Your PharmaCash';

  @override
  String get customerLoginSubtitle =>
      'Sign in with your mobile number to see your rupees and pay at the counter.';

  @override
  String get customerSendCode => 'Send code on WhatsApp';

  @override
  String get customerCodeLabel => '6-digit code';

  @override
  String customerCodeSent(String phone) {
    return 'We sent a code to $phone on WhatsApp.';
  }

  @override
  String customerResendIn(String seconds) {
    return 'Send again in ${seconds}s';
  }

  @override
  String get customerResend => 'Send again';

  @override
  String get customerVerify => 'Sign in';

  @override
  String get customerChangeNumber => 'Change number';

  @override
  String get customerHaveCode => 'I have a code from the pharmacy';

  @override
  String get customerActivateTitle => 'Set up with your code';

  @override
  String get customerActivationCode => 'Code from the pharmacy';

  @override
  String get customerChoosePin => 'Choose a 4-digit PIN';

  @override
  String get customerConfirmPin => 'Type the PIN again';

  @override
  String get customerPinMismatch => 'The PINs don\'t match.';

  @override
  String get customerActivate => 'Set up wallet';

  @override
  String get customerPinLogin => 'Sign in with PIN';

  @override
  String get customerPin => 'PIN';

  @override
  String get customerReadyToUse => 'ready to use';

  @override
  String get customerWalletEmptyTitle => 'No PharmaCash yet';

  @override
  String get customerWalletEmptyHint =>
      'Shop at our pharmacies to earn rupees for your next visit.';

  @override
  String customerArrives(String amount, String when) {
    return '$amount arrives $when';
  }

  @override
  String customerArrivesIn(String time) {
    return 'in $time';
  }

  @override
  String customerExpiringNote(String amount, String date) {
    return '$amount expires on $date. Use it soon.';
  }

  @override
  String get customerPayCta => 'Pay at the counter';

  @override
  String get customerRupees => 'Your rupees';

  @override
  String customerLotFrom(String branch) {
    return 'From $branch';
  }

  @override
  String customerLotExpires(String date) {
    return 'Expires $date';
  }

  @override
  String customerLotArrives(String when) {
    return 'Usable from $when';
  }

  @override
  String get customerActivity => 'Activity';

  @override
  String get activityReceived => 'Received';

  @override
  String get activitySpent => 'Paid';

  @override
  String get activityCancelled => 'Cancelled';

  @override
  String get activityRefunded => 'Refunded';

  @override
  String get customerPayTitle => 'Show this at the counter';

  @override
  String get customerPayHint => 'The pharmacist scans it to take your payment.';

  @override
  String customerPayRefreshing(String seconds) {
    return 'New code in ${seconds}s';
  }

  @override
  String customerPayAvailable(String amount) {
    return '$amount ready to use';
  }

  @override
  String get customerMeCard => 'Wallet card';

  @override
  String get customerNameField => 'Your name';

  @override
  String get customerAddName => 'Add your name';

  @override
  String get customerChangePin => 'Change PIN';

  @override
  String get customerCurrentPin => 'Current PIN';

  @override
  String get customerNewPin => 'New PIN';

  @override
  String get customerPinChanged => 'PIN changed';

  @override
  String get customerSignOut => 'Sign out';

  @override
  String timeTodayAt(String time) {
    return 'today at $time';
  }

  @override
  String timeTomorrowAt(String time) {
    return 'tomorrow at $time';
  }

  @override
  String get errorsInsufficientFloat =>
      'You don\'t have enough PharmaCash to give. Ask your owner to top you up.';

  @override
  String get errorsAmountTooLarge =>
      'That\'s more than the most you can give in one go.';

  @override
  String get errorsCannotGiveToSelf =>
      'You can\'t give PharmaCash to your own number.';

  @override
  String get errorsInsufficientBalance =>
      'The customer doesn\'t have that much PharmaCash ready to use.';

  @override
  String get errorsQrInvalid => 'This isn\'t a PharmaCash payment code.';

  @override
  String get errorsQrExpired =>
      'This code has expired. Ask the customer to show a fresh one.';

  @override
  String get errorsQrUsed => 'This code was already used. Ask for a fresh one.';

  @override
  String get errorsOtpInvalid => 'That code isn\'t right.';

  @override
  String get errorsOtpExpired => 'This code has expired. Start again.';

  @override
  String get errorsOtpTooManyAttempts => 'Too many wrong tries. Start again.';

  @override
  String get errorsOtpRateLimited =>
      'Too many codes. Please wait a little and try again.';

  @override
  String get errorsOtpSendFailed =>
      'Couldn\'t send the WhatsApp code. Try again.';

  @override
  String get errorsPinInvalid => 'That PIN isn\'t right.';

  @override
  String get errorsPinLocked => 'Too many wrong PINs. Try again later.';

  @override
  String get errorsPinNotSet => 'This customer hasn\'t set a wallet PIN yet.';

  @override
  String get errorsCustomerNotFound =>
      'No PharmaCash wallet for this number yet.';

  @override
  String get errorsChannelDisabled => 'This sign-in method is turned off.';

  @override
  String get errorsCreditNotCancellable =>
      'The customer can already use these rupees, so it can\'t be undone.';

  @override
  String get errorsCreditAlreadyCancelled => 'This was already undone.';

  @override
  String get errorsRedemptionAlreadyReversed =>
      'This payment was already reversed.';

  @override
  String get errorsDuplicateRequest =>
      'This was already sent. Check before trying again.';

  @override
  String get errorsActivationInvalid => 'That activation code isn\'t right.';

  @override
  String get errorsActivationExpired =>
      'This code has expired. Ask at the pharmacy for a new one.';

  @override
  String get errorsWeakPin => 'Choose a PIN that\'s harder to guess.';

  @override
  String get customerPinLoginFailed => 'That number and PIN don\'t match.';

  @override
  String get validationPin => 'Enter 4 digits.';

  @override
  String get validationAmount => 'Enter an amount.';

  @override
  String get validationOtp => 'Enter the 6-digit code.';

  @override
  String get validationActivationCode => 'Enter the 8-character code.';
}
