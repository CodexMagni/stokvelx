// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'StokvelX';

  @override
  String get tagline => 'YOUR MONEY. YOUR COMMUNITY. YOUR RULES.';

  @override
  String get roleAdministrator => 'Administrator';

  @override
  String get roleTreasurer => 'Treasurer';

  @override
  String get roleChairperson => 'Chairperson';

  @override
  String get roleSecretary => 'Secretary';

  @override
  String get roleMember => 'Member';

  @override
  String get categoryGrocery => 'Grocery Stokvel';

  @override
  String get categoryBurial => 'Burial Society';

  @override
  String get categorySavings => 'Savings Stokvel';

  @override
  String get categoryInvestment => 'Investment Stokvel';

  @override
  String get categoryRotational => 'Rotational Payout Stokvel';

  @override
  String get categorySchoolFees => 'School Fees Stokvel';

  @override
  String get categoryProperty => 'Property Stokvel';

  @override
  String get categoryHoliday => 'Holiday Stokvel';

  @override
  String get categoryEmergency => 'Emergency Support Stokvel';

  @override
  String get categoryCustom => 'Custom Stokvel';

  @override
  String get frequencyWeekly => 'Weekly';

  @override
  String get frequencyFortnightly => 'Fortnightly';

  @override
  String get frequencyMonthly => 'Monthly';

  @override
  String get frequencyCustom => 'Custom';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusPendingCheck => 'Pending check';

  @override
  String get statusPaidOut => 'Paid out';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get statusWaitingToSend => 'Waiting to send';

  @override
  String get memberActive => 'Active';

  @override
  String get memberPending => 'Pending approval';

  @override
  String get memberSuspended => 'Suspended';

  @override
  String get memberResigned => 'Resigned';

  @override
  String get memberRemoved => 'Removed';

  @override
  String get proposalTypePayout => 'Payout proposal';

  @override
  String get proposalTypeContribution => 'Contribution change';

  @override
  String get proposalTypeRules => 'Rule change';

  @override
  String get proposalTypeInvestment => 'Investment';

  @override
  String get proposalTypeLoanPolicy => 'Loan policy';

  @override
  String get proposalTypeExpenditure => 'Exceptional expense';

  @override
  String get signoffWaitingForVote => 'Waiting for vote';

  @override
  String get signoffPending => 'Awaiting sign-off';

  @override
  String get signoffApproved => 'Approved';

  @override
  String get signoffRejected => 'Rejected';

  @override
  String get voteApprove => 'Approve';

  @override
  String get voteReject => 'Reject';

  @override
  String get voteAbstain => 'Abstain';

  @override
  String get errorNetwork =>
      'You\'re offline or the connection dropped. Check your data or Wi-Fi and try again.';

  @override
  String get errorSessionExpired =>
      'Your session has ended. Please log in again.';

  @override
  String get errorForbidden => 'Only the administrator can do this.';

  @override
  String get errorNotFound =>
      'We couldn\'t find that. It may have been removed.';

  @override
  String get errorValidation =>
      'Some details aren\'t right. Check them and try again.';

  @override
  String get errorConflict =>
      'This was already done. Refresh to see the latest.';

  @override
  String get errorServer =>
      'StokvelX is having trouble right now. Please try again in a few minutes.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String memberAtRisk(int count) {
    return 'At risk · $count missed';
  }

  @override
  String durationDaysHours(int days, int hours) {
    return '$days d $hours h';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get loading => 'Loading';

  @override
  String get retry => 'Try again';

  @override
  String get navHome => 'Home';

  @override
  String get navVault => 'Vault';

  @override
  String get navCommunity => 'Community';

  @override
  String get navLoans => 'Loans';

  @override
  String get navMore => 'More';

  @override
  String get contributeFabLabel => 'Contribute to your stokvel';

  @override
  String get back => 'Back';

  @override
  String get splashFailed =>
      'We couldn\'t start StokvelX. Check your connection and try again.';

  @override
  String get builtInSouthAfrica => 'Built in South Africa';

  @override
  String get languageEnglish => 'English';

  @override
  String get changeLanguage => 'Change language';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get welcomeHeadline1 => 'Your Money.';

  @override
  String get welcomeHeadline2 => 'Your Community.';

  @override
  String get welcomeHeadline3 => 'Your Rules.';

  @override
  String get welcomeBody =>
      'Run your stokvel with clear records, fair votes and contributions every member can see.';

  @override
  String get createAccount => 'Create an account';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get joinWithCode => 'Join a group with a 5-digit code';

  @override
  String get sampleGroupName => 'Ubuntu Savings Circle';

  @override
  String get groupVault => 'Group vault';

  @override
  String languageComingSoon(String language) {
    return '$language is coming soon. StokvelX is in English for now.';
  }

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle =>
      'Log in to see your groups, contributions and votes.';

  @override
  String get loginWith => 'Log in with';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get email => 'Email';

  @override
  String get saMobileNumber => 'South African mobile number';

  @override
  String get otpHint => 'We\'ll send a one-time PIN to verify it\'s you.';

  @override
  String get password => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get rememberDevice => 'Remember this device';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordComingNext =>
      'Password reset by one-time PIN opens in the next release. Your administrator can help in the meantime.';

  @override
  String get logIn => 'Log in';

  @override
  String get useFingerprint => 'Use fingerprint';

  @override
  String get fingerprintSubtitle => 'An extra check on this device';

  @override
  String get newToStokvelX => 'New to StokvelX?';

  @override
  String get loginWrongCredentials =>
      'That mobile number or password isn\'t right. Try again.';

  @override
  String get biometricReason => 'Confirm it\'s you to open StokvelX';

  @override
  String get biometricNeedsPassword =>
      'Log in with your password once to use your fingerprint on this device.';

  @override
  String get validationMobileRequired => 'Enter your mobile number.';

  @override
  String get validationMobileInvalid =>
      'Enter a valid South African mobile number, e.g. 082 456 7890.';

  @override
  String get validationEmailRequired => 'Enter your email address.';

  @override
  String get validationEmailInvalid => 'Enter a valid email address.';

  @override
  String get validationPasswordRequired => 'Enter your password.';

  @override
  String get joinGroupTitle => 'Join a group';

  @override
  String get joinEnterCode => 'Enter the group code';

  @override
  String get joinCodeExplainer =>
      'Ask your group administrator for the 5-digit code. It changes every 5 hours.';

  @override
  String get joinCodeFieldLabel => '5-digit group code';

  @override
  String get joinVerifying => 'Checking the code…';

  @override
  String get joinCodeInvalid =>
      'That code isn\'t valid or has expired. Ask your administrator for the current code.';

  @override
  String get joinNextYouWill => 'Next, you will';

  @override
  String get joinNextProfile => 'Complete your profile';

  @override
  String get joinNextId => 'Upload your ID (PNG, JPG, WEBP or PDF, up to 2 MB)';

  @override
  String get joinNextAgreement => 'Read and sign the membership agreement';

  @override
  String get joinNextApproval => 'Wait for the administrator to approve you';

  @override
  String get continueLabel => 'Continue';

  @override
  String get joinStepTwoTitle => 'Profile, ID and agreement';

  @override
  String get joinStepTwoBody =>
      'Step 2 (profile, ID upload and signing the membership agreement) is the next part of the app to be built. Your code is verified; nothing has been submitted yet.';

  @override
  String get close => 'Close';

  @override
  String get groupOpen => 'Open';

  @override
  String get groupFull => 'Full';

  @override
  String get contribution => 'Contribution';

  @override
  String get frequencyLabel => 'Frequency';

  @override
  String get members => 'Members';

  @override
  String joinStep(int step, int total) {
    return 'STEP $step OF $total';
  }

  @override
  String joinCodeVerified(String time) {
    return 'Code verified — valid for another $time';
  }

  @override
  String get greetingMorning => 'Good morning, Chief!';

  @override
  String get greetingAfternoon => 'Good afternoon, Chief!';

  @override
  String get greetingEvening => 'Good evening, Chief!';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsComingNext =>
      'The notification centre opens in the next release.';

  @override
  String get switchGroup => 'Switch group';

  @override
  String get yourGroups => 'Your groups';

  @override
  String get noGroupYet =>
      'You\'re not in a group yet. Ask an administrator for a 5-digit code.';

  @override
  String get recentOperations => 'Recent operations';

  @override
  String get fullRecords => 'Full records';

  @override
  String get noOperationsYet =>
      'No operations yet. Your first contribution will show here.';

  @override
  String get contribute => 'Contribute';

  @override
  String get communityPulse => 'Community pulse';

  @override
  String get seeAll => 'See all';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get showAmounts => 'Show amounts';

  @override
  String get hideAmounts => 'Hide amounts';

  @override
  String get totalGroupBalance => 'Total group balance';

  @override
  String get yourContributions => 'Your contributions';

  @override
  String get goalProgress => 'Progress towards savings goal';

  @override
  String get testnetLedger => 'Testnet ledger · Avalanche Fuji';

  @override
  String get noTestnetTransactions => 'No testnet transactions yet.';

  @override
  String get requestLoan => 'Request loan';

  @override
  String get sendMoney => 'Send money';

  @override
  String get requestPayout => 'Request payout';

  @override
  String get inviteMember => 'Invite member';

  @override
  String get viewReports => 'View reports';

  @override
  String get encouragementSent => 'Encouragement sent.';

  @override
  String get react => 'React';

  @override
  String get removeReaction => 'Remove reaction';

  @override
  String get sendEncouragement => 'Send encouragement';

  @override
  String get notificationsUnread => 'Notifications, unread';

  @override
  String queuedContributions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contributions are waiting to send',
      one: '1 contribution is waiting to send',
    );
    return '$_temp0';
  }

  @override
  String goalPercent(int percent, String goal) {
    return '$percent% of $goal goal';
  }

  @override
  String featureComingNext(String feature) {
    return '$feature opens in the next release.';
  }

  @override
  String get statement => 'Statement';

  @override
  String get statementRequested =>
      'Your statement is being prepared. We\'ll notify you when it\'s ready to download.';

  @override
  String get verifiedBalanceZar => 'Verified balance · ZAR';

  @override
  String get collectedThisMonth => 'collected this month';

  @override
  String get availableFunds => 'Available funds';

  @override
  String get reservedForPayouts => 'Reserved for payouts';

  @override
  String get outstandingLoans => 'Outstanding loans';

  @override
  String get totalRepayments => 'Total repayments';

  @override
  String get totalContributions => 'Total contributions';

  @override
  String get collectionRate => 'Collection rate';

  @override
  String get rotateCodeTitle => 'Rotate the join code now?';

  @override
  String get rotateCodeBody =>
      'The current code stops working immediately. Anyone you\'ve already sent it to will need the new code. This is logged.';

  @override
  String get cancel => 'Cancel';

  @override
  String get rotateNow => 'Rotate now';

  @override
  String get codeRotated => 'New join code issued.';

  @override
  String get groupJoinCode => 'Group join code';

  @override
  String get rotatesEvery5h => 'Rotates every 5 h';

  @override
  String get expiresIn => 'Expires in';

  @override
  String get timeLeftOnCode => 'Time left on this code';

  @override
  String get copyInvite => 'Copy invite';

  @override
  String get inviteCopied => 'Invite copied. Paste it into WhatsApp or SMS.';

  @override
  String get rotationNote =>
      'Only administrators can rotate the code. Every rotation is logged.';

  @override
  String get records => 'Records';

  @override
  String get ledger => 'Ledger';

  @override
  String get tabVerifiedZar => 'Verified ZAR';

  @override
  String get tabTestnet => 'Testnet';

  @override
  String get noVerifiedRecords => 'No verified records yet.';

  @override
  String get noPendingRecords => 'Nothing waiting for the treasurer.';

  @override
  String get matched => 'Matched';

  @override
  String get testnetTabNote =>
      'Fuji TEST records are kept apart from rand. Open the latest receipt from Home.';

  @override
  String get testnetOpenFromHome =>
      'Tap the testnet strip on Home to open the latest receipt.';

  @override
  String tabPending(int count) {
    return 'Pending · $count';
  }

  @override
  String joinCodeSemantics(String digits) {
    return 'Join code $digits';
  }

  @override
  String inviteMessage(String group, String code) {
    return 'Join $group on StokvelX. Open the app, tap “Join a group” and enter code $code. The code changes every 5 hours.';
  }

  @override
  String get otherAmount => 'Other amount';

  @override
  String get done => 'Done';

  @override
  String get proofTooLarge =>
      'That file is bigger than 2 MB. Choose a smaller image or PDF.';

  @override
  String get contributionQueuedTitle => 'Saved — waiting to send';

  @override
  String get contributionQueuedBody =>
      'You\'re offline. We kept your payment record on this phone and will send it as soon as you\'re connected. It hasn\'t reached the treasurer yet.';

  @override
  String get contributionRecordedTitle => 'Payment recorded as Pending';

  @override
  String get contributionRecordedBody =>
      'The treasurer will match it to the bank record. You\'ll get a notification once it\'s confirmed.';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get amount => 'Amount';

  @override
  String get other => 'Other';

  @override
  String get payWith => 'Pay with';

  @override
  String get payShap => 'PayShap';

  @override
  String get payShapSubtitle => 'Instant, using your bank\'s PayShap';

  @override
  String get eftTransfer => 'EFT bank transfer';

  @override
  String get eftSubtitle => 'Can take up to 2 working days';

  @override
  String get paymentInstructions => 'Payment instructions';

  @override
  String get accountName => 'Account name';

  @override
  String get bank => 'Bank';

  @override
  String get accountNumber => 'Account number';

  @override
  String get yourReference => 'Your reference — use it exactly';

  @override
  String get copyReference => 'Copy reference';

  @override
  String get referenceCopied => 'Reference copied.';

  @override
  String get uploadProof => 'Upload proof of payment';

  @override
  String get uploadProofHint => 'Optional · PNG, JPG or PDF up to 2 MB';

  @override
  String get proofAttached => 'Attached · checked by the treasurer';

  @override
  String get removeFile => 'Remove file';

  @override
  String get pendingNotice =>
      'Your contribution shows as Pending until the treasurer matches it to the bank record. A screenshot alone never marks it as paid.';

  @override
  String get pendingWord => 'Pending';

  @override
  String get iHavePaid => 'I\'ve made the payment';

  @override
  String dueOn(String date) {
    return 'Due $date';
  }

  @override
  String get flat => 'flat';

  @override
  String get reducingBalance => 'reducing balance';

  @override
  String get activeLoan => 'Active loan';

  @override
  String get remaining => 'Remaining';

  @override
  String get nextInstalment => 'Next instalment';

  @override
  String get loanRepaid => 'Loan repaid so far';

  @override
  String get repayNow => 'Repay now';

  @override
  String get settleEarly => 'Settle early';

  @override
  String get loanSubmitted =>
      'Application sent. It\'s now Under Review by your administrator.';

  @override
  String get loanCalculator => 'Loan calculator';

  @override
  String get repayOver => 'Repay over';

  @override
  String get repaymentPeriod => 'Repayment period';

  @override
  String get serviceCharge => 'Service charge';

  @override
  String get lowerCharge => 'Lower charge';

  @override
  String get raiseCharge => 'Raise charge';

  @override
  String get flatExplainer =>
      'Flat charge: worked out once on the amount you borrow, not on the remaining balance. Repaid monthly.';

  @override
  String get reducingExplainer =>
      'Reducing balance: each month\'s charge is worked out on what you still owe, so it gets smaller as you repay.';

  @override
  String get principal => 'Principal';

  @override
  String get totalRepayable => 'Total repayable';

  @override
  String get eachInstalment => 'Each instalment';

  @override
  String get repaymentSchedule => 'Repayment schedule';

  @override
  String get instalment => 'Instalment';

  @override
  String get balanceAfter => 'Balance after';

  @override
  String get addGuarantor => 'Add a guarantor';

  @override
  String get underReviewNote =>
      'Your application goes to Under Review. Only the group administrator can approve it, after affordability and group liquidity checks.';

  @override
  String groupRule(String rate, String method) {
    return 'Group rule: $rate% $method';
  }

  @override
  String repayingProgress(int paid, int total) {
    return 'Repaying · $paid of $total';
  }

  @override
  String groupLimit(String amount) {
    return 'Group limit $amount';
  }

  @override
  String monthsShort(int count) {
    return '$count mo';
  }

  @override
  String guarantorCapacity(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Optional · $count members have capacity',
      one: 'Optional · 1 member has capacity',
      zero: 'Optional · no members have capacity',
    );
    return '$_temp0';
  }

  @override
  String applyFor(String amount) {
    return 'Apply for $amount';
  }

  @override
  String get searchMembers => 'Search members';

  @override
  String get invite => 'Invite';

  @override
  String get filterMembers => 'Filter members';

  @override
  String get noMembersInFilter => 'No members here.';

  @override
  String get paymentConsistency => 'Payment consistency';

  @override
  String get atRiskExplainer =>
      'One more missed month makes them eligible for removal, after a 7-day grace period. The administrator reviews every case first.';

  @override
  String get offerPaymentPlan => 'Offer payment plan';

  @override
  String get sendReminder => 'Send reminder';

  @override
  String get paymentPlanOffered => 'Payment plan offered.';

  @override
  String get reminderSent => 'Reminder sent.';

  @override
  String get nextMeeting => 'Next meeting';

  @override
  String get illAttend => 'I\'ll attend';

  @override
  String get attendingConfirmed => 'You\'re attending';

  @override
  String get viewAgenda => 'View agenda';

  @override
  String get discoverPublicStokvels => 'Discover public stokvels';

  @override
  String get discoverSubtitle =>
      'Grocery, burial, property, education and more';

  @override
  String votesNeedYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votes need you',
      one: '1 vote needs you',
    );
    return '$_temp0';
  }

  @override
  String voteClosesIn(String title, String time) {
    return '$title · closes in $time';
  }

  @override
  String filterAll(int count) {
    return 'All $count';
  }

  @override
  String filterActive(int count) {
    return 'Active $count';
  }

  @override
  String filterAtRisk(int count) {
    return 'At risk $count';
  }

  @override
  String filterPending(int count) {
    return 'Pending $count';
  }

  @override
  String missedContributionsTitle(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contributions',
      one: '1 contribution',
    );
    return '$name has missed $_temp0';
  }

  @override
  String capitalStaysTheirs(String name) {
    return '$name\'s contributions stay $name\'s:';
  }

  @override
  String meetingWhere(String time, String venue) {
    return '$time · $venue';
  }

  @override
  String meetingWhereWithVideo(String time, String venue) {
    return '$time · $venue · also on video';
  }

  @override
  String get voteTitle => 'Vote';

  @override
  String get confirmVoteBody =>
      'Votes can\'t be changed once cast. Your vote is recorded in the group\'s audit history.';

  @override
  String get voteRecorded => 'Your vote has been recorded.';

  @override
  String get votingClosed => 'Voting closed';

  @override
  String get resultsSoFar => 'Results so far';

  @override
  String get abstained => 'Abstained';

  @override
  String get yourVote => 'Your vote';

  @override
  String get highValueSignoff => 'High-value payout sign-off';

  @override
  String get highValueSignoffNote =>
      'Payouts over R20,000 need two officials after the vote passes.';

  @override
  String get recentDecisions => 'Recent decisions';

  @override
  String get noDecisionsYet => 'No decisions yet.';

  @override
  String confirmVoteTitle(String choice) {
    return 'Vote “$choice”?';
  }

  @override
  String confirmVote(String choice) {
    return 'Yes, $choice';
  }

  @override
  String closesIn(String time) {
    return 'Closes in $time';
  }

  @override
  String proposedBy(String name, String role, String date) {
    return 'Proposed by $name, $role · $date';
  }

  @override
  String votedOfEligible(int cast, int eligible) {
    return '$cast of $eligible eligible voted';
  }

  @override
  String approveCount(int count) {
    return 'Approve · $count';
  }

  @override
  String rejectCount(int count) {
    return 'Reject · $count';
  }

  @override
  String youVoted(String choice) {
    return 'You voted: $choice';
  }

  @override
  String decisionPassed(int percent, String date) {
    return 'Passed $percent% · $date';
  }

  @override
  String decisionRejected(int percent, String date) {
    return 'Rejected $percent% · $date';
  }

  @override
  String get profile => 'Profile';

  @override
  String get paymentHistory => 'Payment history';

  @override
  String get documentsAndContracts => 'Documents and contracts';

  @override
  String get financialReports => 'Financial reports';

  @override
  String get settings => 'Settings';

  @override
  String get security => 'Security';

  @override
  String get helpAndSupport => 'Help and support';

  @override
  String get idVerified => 'ID verified';

  @override
  String get language => 'Language';

  @override
  String get logOut => 'Log out';

  @override
  String get logOutConfirmTitle => 'Log out of StokvelX?';

  @override
  String get logOutConfirmBody =>
      'You\'ll need your password to log in again on this device.';

  @override
  String get testnetReceipt => 'Testnet receipt';

  @override
  String get testNetworkPhrase => 'test network';

  @override
  String get testnetWarning =>
      'This is a test network record. TEST tokens are not rand, have no guaranteed value and are kept apart from your ZAR balances.';

  @override
  String get copied => 'Copied.';

  @override
  String get awaitingConfirmation => 'Awaiting confirmation';

  @override
  String get network => 'Network';

  @override
  String get transactionHash => 'Transaction hash';

  @override
  String get fromLabel => 'From';

  @override
  String get toGroupVault => 'To (group vault)';

  @override
  String get block => 'Block';

  @override
  String get time => 'Time';

  @override
  String get stokvelxReference => 'StokvelX reference';

  @override
  String get copyHash => 'Copy hash';

  @override
  String get explorer => 'Explorer';

  @override
  String get explorerLinkCopied =>
      'Couldn\'t open a browser, so the Fuji explorer link was copied instead.';

  @override
  String get downloadReceipt => 'Download receipt';

  @override
  String versionFooter(String version) {
    return 'StokvelX v$version · Your Money. Your Community. Your Rules.';
  }

  @override
  String confirmedBlocks(int count) {
    return 'Confirmed · $count blocks';
  }

  @override
  String networkValue(String name, int chainId) {
    return '$name · Chain ID $chainId';
  }

  @override
  String get registerTitle => 'Create your account';

  @override
  String get registerSubtitle =>
      'Use your real details. Your stokvel needs to know who you are.';

  @override
  String get fullLegalName => 'Full legal name';

  @override
  String get fullNameHint => 'As it appears on your ID.';

  @override
  String get validationNameRequired => 'Enter your full legal name.';

  @override
  String get validationNameLength => 'Use 2 to 120 characters.';

  @override
  String get mobileSignupHint => 'We\'ll send a 6-digit code to this number.';

  @override
  String get validationPasswordRule =>
      'Use 8 to 128 characters with at least one letter and one number.';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get validationConfirmRequired => 'Type your password again.';

  @override
  String get validationPasswordMismatch => 'The passwords do not match.';

  @override
  String get passwordStrengthWeak => 'Password strength: weak';

  @override
  String get passwordStrengthFair => 'Password strength: fair';

  @override
  String get passwordStrengthStrong => 'Password strength: strong';

  @override
  String get profilePhotoOptional => 'Profile photo (optional)';

  @override
  String get profilePhotoHint =>
      'JPG, PNG or WEBP, up to 2 MB. Helps your group recognise you.';

  @override
  String get addPhoto => 'Add a photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get photoTooLarge => 'Choose a photo smaller than 2 MB.';

  @override
  String get photoWrongType => 'Choose a JPG, PNG or WEBP photo.';

  @override
  String get acceptTerms => 'I accept the Terms of Use and the Privacy Policy.';

  @override
  String get readTerms => 'Read the Terms of Use';

  @override
  String get readPrivacy => 'Read the Privacy Policy';

  @override
  String get validationTermsRequired =>
      'Accept the Terms of Use and the Privacy Policy to continue.';

  @override
  String get createAccountAction => 'Create account';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get phoneTaken => 'An account with this mobile number already exists.';

  @override
  String get emailTaken => 'An account with this email address already exists.';

  @override
  String get errorTooMany => 'Too many attempts. Try again in a few minutes.';

  @override
  String get couldNotOpenLink => 'Could not open the link.';

  @override
  String get verifyTitle => 'Verify your number';

  @override
  String verifySentTo(String phone) {
    return 'We sent a 6-digit code to $phone.';
  }

  @override
  String get changeNumber => 'Change number';

  @override
  String get otpCodeLabel => '6-digit code';

  @override
  String resendIn(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get resendCode => 'Resend code';

  @override
  String get codeResent => 'We sent you a new code.';

  @override
  String codeWrongAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'That code is not right. $count tries left.',
      one: 'That code is not right. 1 try left.',
    );
    return '$_temp0';
  }

  @override
  String get codeWrong => 'That code is not right.';

  @override
  String get codeExpired => 'This code has expired. Ask for a new code.';

  @override
  String get codeLocked => 'Too many wrong codes. Ask for a new code.';

  @override
  String get checkingCode => 'Checking your code…';

  @override
  String get photoUploadFailed =>
      'Your account is ready, but your photo did not upload. You can add it later.';

  @override
  String get continueToHome => 'Continue';

  @override
  String get verifyNumberFirst => 'Verify your mobile number first.';

  @override
  String get verifyNow => 'Verify now';

  @override
  String get verifyUseMobile => 'Log in with your mobile number to verify it.';

  @override
  String get createStokvel => 'Create a stokvel';

  @override
  String get createStokvelComingNext =>
      'Creating a stokvel in the app is coming in the next step. For now, join one with a code from its administrator.';
}
