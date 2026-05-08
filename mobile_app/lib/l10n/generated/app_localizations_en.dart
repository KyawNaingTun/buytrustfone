// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Trustfone';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageMyanmar => 'Myanmar';

  @override
  String get changeLanguage => 'Language';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get submit => 'Submit';

  @override
  String get refresh => 'Refresh';

  @override
  String get or => 'or';

  @override
  String get authSignIn => 'Sign In';

  @override
  String get authSignUp => 'Sign Up';

  @override
  String get authCreateAccount => 'Create Account';

  @override
  String get authResetPassword => 'Reset Password';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authName => 'Name';

  @override
  String get authEmailRequired => 'Email required';

  @override
  String get authPasswordRequired => 'Password required';

  @override
  String get authNameRequired => 'Name required';

  @override
  String get authPasswordMinLength => 'Minimum 8 characters';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authContinueWithFacebook => 'Continue with Facebook';

  @override
  String get authNoAccountPrompt => 'Don\'t have an account?';

  @override
  String get authHasAccountPrompt => 'Already have an account?';

  @override
  String get authCheckEmailToConfirm =>
      'Check your email to confirm your account.';

  @override
  String get authResetInstructions =>
      'Enter your email and we will send you a link to reset your password.';

  @override
  String get authSendResetLink => 'Send Reset Link';

  @override
  String get authBackToSignIn => 'Back to Sign In';

  @override
  String get authResetLinkSent =>
      'Password reset email sent. Check your inbox.';

  @override
  String get authPhoneNumber => 'Phone number';

  @override
  String get authPhoneRequired => 'Phone number required';

  @override
  String get authPhoneInvalid =>
      'Enter a valid phone number with country code (e.g. +959123456789)';

  @override
  String get authSendOtp => 'Send Code';

  @override
  String get authOtpCode => 'Verification code';

  @override
  String get authOtpRequired => 'Verification code required';

  @override
  String get authOtpInvalid => 'Enter the 6-digit code';

  @override
  String get authVerify => 'Verify';

  @override
  String get authVerifyAndSignIn => 'Verify and Sign In';

  @override
  String get authVerifyAndCreate => 'Verify and Create Account';

  @override
  String get authResendOtp => 'Resend code';

  @override
  String authResendOtpIn(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get authChangePhone => 'Change phone number';

  @override
  String authOtpSentTo(String phone) {
    return 'We sent a 6-digit code to $phone';
  }

  @override
  String get authPhoneSignInTitle => 'Sign in with your phone';

  @override
  String get authPhoneSignUpTitle => 'Create your account';

  @override
  String get authMoreOptions => 'More sign-in options';

  @override
  String get authUseEmailInstead => 'Use email instead';

  @override
  String get authUsePhoneInstead => 'Use phone instead';

  @override
  String get authContinueWithEmail => 'Continue with Email';

  @override
  String get authEmailSignInTitle => 'Sign in with email';

  @override
  String get authEmailSignUpTitle => 'Create account with email';

  @override
  String get authPromptTitle => 'Sign in to continue';

  @override
  String get authPromptLater => 'Maybe later';

  @override
  String get authPromptToContact =>
      'Sign in to message the seller and start a conversation.';

  @override
  String get authPromptToFavorite =>
      'Sign in to save devices to your favorites.';

  @override
  String get authPromptToSell => 'Sign in to list your device for sale.';

  @override
  String get authPromptToMessage => 'Sign in to view your messages.';

  @override
  String get authPromptToProfile => 'Sign in to view and manage your profile.';

  @override
  String get authPromptToSaved => 'Sign in to see the devices you\'ve saved.';

  @override
  String get authPromptToMyListings => 'Sign in to view your listings.';

  @override
  String get feedTitle => 'Marketplace';

  @override
  String get feedSell => 'Sell';

  @override
  String get feedMyListingsTooltip => 'My listings';

  @override
  String get feedEmpty => 'No devices listed yet.';

  @override
  String get deviceDetailTitle => 'Device';

  @override
  String get deviceDescription => 'Description';

  @override
  String get deviceNoDescription => 'No description provided.';

  @override
  String get deviceSpecifications => 'Specifications';

  @override
  String get deviceNoSpecs => 'No specifications provided.';

  @override
  String get deviceFeatures => 'Features';

  @override
  String get deviceWarrantyAndCertificate => 'Warranty & Certified';

  @override
  String get deviceWarranty => 'Warranty';

  @override
  String get deviceStoreWarranty => 'Store warranty';

  @override
  String get deviceCertificate => 'Certified';

  @override
  String get deviceCertificateAvailable => 'Available';

  @override
  String get deviceCertificateNone => 'None';

  @override
  String get deviceContactSeller => 'Contact Seller';

  @override
  String get deviceSoldOutBadge => 'SOLD';

  @override
  String get deviceSoldOutDisabled => 'Sold out';

  @override
  String get deviceOwnListing => 'This is your own listing.';

  @override
  String deviceListedOn(String date) {
    return 'Listed $date';
  }

  @override
  String deviceStoreWarrantyMonths(int months) {
    return '$months months';
  }

  @override
  String get warrantyNone => 'None';

  @override
  String get warranty1Month => '1 month';

  @override
  String get warranty3Months => '3 months';

  @override
  String get warranty6Months => '6 months';

  @override
  String get warranty12Months => '12 months';

  @override
  String get specRam => 'RAM';

  @override
  String get specStorage => 'Storage';

  @override
  String get specProcessor => 'Processor';

  @override
  String get specDisplay => 'Display';

  @override
  String get specCamera => 'Camera';

  @override
  String get specBattery => 'Battery';

  @override
  String get specRamHint => 'e.g. 8GB';

  @override
  String get specStorageHint => 'e.g. 256GB';

  @override
  String get specProcessorHint => 'e.g. Snapdragon 8 Gen 2';

  @override
  String get specDisplayHint => 'e.g. 6.7\" AMOLED 120Hz';

  @override
  String get specCameraHint => 'e.g. 108MP + 12MP';

  @override
  String get specBatteryHint => 'e.g. 5000mAh';

  @override
  String get createTitle => 'List a device';

  @override
  String get createStepBasics => 'Basics';

  @override
  String get createStepSpecs => 'Specifications';

  @override
  String get createStepPricing => 'Pricing & Warranty';

  @override
  String get createStepImages => 'Images';

  @override
  String get createFieldTitle => 'Title *';

  @override
  String get createFieldBrand => 'Brand';

  @override
  String get createFieldModel => 'Model';

  @override
  String get createFieldYear => 'Year';

  @override
  String get createFieldCategory => 'Category';

  @override
  String get createFieldCondition => 'Condition';

  @override
  String get createFieldCountry => 'Country *';

  @override
  String get createFieldState => 'State / Region *';

  @override
  String get createFieldCity => 'City / Township *';

  @override
  String get createValidationLocationRequired =>
      'Please pick a country, state, and city.';

  @override
  String get createFieldDescription => 'Description';

  @override
  String get createFieldPrice => 'Price *';

  @override
  String get createFieldWarranty => 'Warranty';

  @override
  String get createFieldStoreWarrantyMonths => 'Store warranty (months)';

  @override
  String get createHasCertificate => 'Has certificate / receipt';

  @override
  String get createImagesHint =>
      'Add up to 10 images. The first image is shown as the cover.';

  @override
  String get createImageCover => 'Cover';

  @override
  String get createPickCamera => 'Camera';

  @override
  String get createPickGallery => 'Gallery';

  @override
  String get createValidationTitleRequired => 'Title is required';

  @override
  String get createValidationYearInvalid => 'Enter a valid year';

  @override
  String get createValidationPriceRequired => 'Price is required';

  @override
  String get createValidationPriceInvalid => 'Enter a valid price';

  @override
  String get createValidationNumberInvalid => 'Enter a valid number';

  @override
  String get createValidationImageRequired => 'Please add at least one image.';

  @override
  String get createSignInRequired => 'You need to sign in to create a listing.';

  @override
  String get createSubmitted => 'Listing submitted for review.';

  @override
  String get myDevicesTitle => 'My listings';

  @override
  String get myDevicesNewListing => 'New listing';

  @override
  String get myDevicesEmpty => 'You have no listings yet.';

  @override
  String get myDevicesListDevice => 'List a device';

  @override
  String get myDevicesSignInPrompt => 'Sign in to view your listings.';

  @override
  String get myDevicesMarkSold => 'Mark as sold';

  @override
  String get myDevicesEdit => 'Edit listing';

  @override
  String get myDevicesViewManage => 'Manage';

  @override
  String get myDevicesViewPreview => 'Buyer view';

  @override
  String get editTitle => 'Edit listing';

  @override
  String get editSave => 'Save changes';

  @override
  String get editSaved => 'Listing updated.';

  @override
  String get myDevicesDeleteTitle => 'Delete listing?';

  @override
  String get myDevicesDeleteConfirm => 'This cannot be undone.';

  @override
  String get myDevicesSectionActive => 'Active';

  @override
  String get myDevicesSectionPending => 'Pending review';

  @override
  String get myDevicesSectionSold => 'Sold';

  @override
  String get myDevicesSectionRejected => 'Rejected';

  @override
  String get statusActive => 'Active';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusSold => 'Sold';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get chatTitle => 'Chat';

  @override
  String get chatSafeTradingActive => 'Safe Trading Active';

  @override
  String get chatMessageHint => 'Type a message…';

  @override
  String get chatSend => 'Send';

  @override
  String get chatEmpty => 'No messages yet. Say hi!';

  @override
  String get chatYou => 'You';

  @override
  String get chatRoleBuyer => 'BUYER';

  @override
  String get chatRoleSeller => 'SELLER';

  @override
  String get chatRoleAdmin => 'ADMIN';

  @override
  String get chatContactInfoBlocked =>
      'Sharing contact information is not allowed in chat.';

  @override
  String get chatMessageEmpty => 'Message cannot be empty.';

  @override
  String get chatRequestSafeTrading => 'Request Safe Trading';

  @override
  String get chatRequestSafeTradingSubtitle =>
      'Have an admin oversee payment and delivery.';

  @override
  String get chatRequestSafeTradingConfirmTitle => 'Request Safe Trading?';

  @override
  String get chatRequestSafeTradingConfirmBody =>
      'An admin will join this chat to help verify payment and delivery. Continue?';

  @override
  String get chatRequestSafeTradingConfirmAction => 'Request';

  @override
  String get chatRequestSafeTradingSuccess =>
      'Safe trading request sent. An admin will review it shortly.';

  @override
  String get chatRequestSafeTradingAlreadyRequested =>
      'A safe trading request already exists for this conversation.';

  @override
  String get chatLearnMore => 'Learn more';

  @override
  String get chatSafeTradingLearnMoreTitle => 'About Safe Trading';

  @override
  String get chatSafeTradingLearnMoreBody =>
      'Safe Trading adds a marketplace admin to your chat to oversee the transaction. The admin verifies the buyer\'s payment, confirms delivery of the device, and only releases funds to the seller once both sides have confirmed. This protects buyers from fraud and gives sellers peace of mind.';

  @override
  String get safeTradingStatusPending => 'Pending review';

  @override
  String get safeTradingStatusPendingDesc =>
      'Waiting for an admin to review your request.';

  @override
  String get safeTradingStatusAccepted => 'Accepted by admin';

  @override
  String get safeTradingStatusAcceptedDesc =>
      'An admin has joined the chat to assist with the trade.';

  @override
  String get safeTradingStatusPaymentVerified => 'Payment verified';

  @override
  String get safeTradingStatusPaymentVerifiedDesc =>
      'The buyer\'s payment has been received and verified.';

  @override
  String get safeTradingStatusDeliveryVerified => 'Delivery verified';

  @override
  String get safeTradingStatusDeliveryVerifiedDesc =>
      'The device has been delivered and confirmed.';

  @override
  String get safeTradingStatusCompleted => 'Completed';

  @override
  String get safeTradingStatusCompletedDesc =>
      'Trade completed successfully. Funds released to the seller.';

  @override
  String get safeTradingStatusRejected => 'Rejected';

  @override
  String get safeTradingStatusRejectedDesc =>
      'The safe trading request was rejected.';

  @override
  String get safeTradingStatusDisputed => 'Disputed';

  @override
  String get safeTradingStatusDisputedDesc =>
      'A dispute has been raised on this trade.';

  @override
  String get chatQuickReplyGreeting => 'Hello!';

  @override
  String get chatQuickReplyStillAvailable => 'Is this still available?';

  @override
  String get chatViewDevice => 'View product';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileMyAccount => 'My account';

  @override
  String get profileViewProfile => 'View profile';

  @override
  String get profileEditProfile => 'Edit profile';

  @override
  String get profileSettings => 'Settings';

  @override
  String get profileSelling => 'Selling';

  @override
  String get profileBuying => 'Buying';

  @override
  String get profileMyListings => 'My listings';

  @override
  String get profileMyLikes => 'My likes';

  @override
  String get profileNotVerified => 'Not verified';

  @override
  String get profileVerified => 'Verified';

  @override
  String get profileNoRatingsShort => '0.0 (0 reviews)';

  @override
  String profileListingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count listings',
      one: '1 listing',
      zero: '0 listings',
    );
    return '$_temp0';
  }

  @override
  String profileLikesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count likes',
      one: '1 like',
      zero: '0 likes',
    );
    return '$_temp0';
  }

  @override
  String get profileGuestTitle => 'Sign in to your account';

  @override
  String get profileGuestSubtitle =>
      'Save listings, message sellers, and list your own devices.';

  @override
  String get profileSectionPreferences => 'Preferences';

  @override
  String get profileSectionAccount => 'Account';

  @override
  String get settingsChatSounds => 'Chat sounds';

  @override
  String get settingsChatSoundsSubtitle =>
      'Play a sound when sending or receiving messages';

  @override
  String get feedSignInBannerTitle => 'Sign in to Trustfone';

  @override
  String get feedSignInBannerSubtitle =>
      'Save listings, message sellers, and post your own devices.';

  @override
  String get feedSafeTradingBannerTitle => 'Trade safely with Safe Trading';

  @override
  String get feedSafeTradingBannerSubtitle =>
      'Our verified escrow service protects your money and device until both sides confirm the deal.';

  @override
  String get feedSafeTradingBannerCta => 'Learn more';

  @override
  String get welcomeTitle => 'Welcome to Trustfone';

  @override
  String get welcomeSubtitle =>
      'Buy and sell second-hand phones with confidence.';

  @override
  String get welcomeSlide2Title => 'Trade safely';

  @override
  String get welcomeSlide2Subtitle =>
      'Our escrow service protects every payment and delivery.';

  @override
  String get welcomeSlide3Title => 'Chat securely';

  @override
  String get welcomeSlide3Subtitle =>
      'Message buyers and sellers in-app. Contact info is filtered to keep you safe.';

  @override
  String get welcomeSlide4Title => 'Find your perfect phone';

  @override
  String get welcomeSlide4Subtitle =>
      'Browse verified listings, compare specs, and message sellers directly.';

  @override
  String get welcomeContinueAsGuest => 'Continue as guest';

  @override
  String get welcomeTermsAgreement => 'By continuing, you agree to our';

  @override
  String get welcomeTermsLink => 'Terms of Service';

  @override
  String get welcomePrivacyLink => 'Privacy Policy';

  @override
  String get welcomeAnd => 'and';

  @override
  String get phoneVerifyTitle => 'Verify your phone';

  @override
  String get phoneVerifyReasonSell =>
      'Verify your phone number before you list a device. This helps buyers reach you and keeps the marketplace safe.';

  @override
  String get phoneVerifyReasonContact =>
      'Verify your phone number before messaging the seller. This helps sellers know they\'re talking to a real buyer.';

  @override
  String get phoneVerifyDone => 'Phone verified.';

  @override
  String get phoneVerifyChange => 'Use a different number';

  @override
  String get profileCity => 'City';

  @override
  String get profileState => 'State / Region';

  @override
  String get profileCountry => 'Country';

  @override
  String get profilePhone => 'Phone';

  @override
  String get profileSave => 'Save';

  @override
  String get profileSaved => 'Profile updated.';

  @override
  String get profileAvatarUpdate => 'Change photo';

  @override
  String get profileUploadingAvatar => 'Uploading photo…';

  @override
  String get profileNotSignedIn => 'Not signed in.';

  @override
  String get profileLogout => 'Log out';

  @override
  String get profileLogoutConfirmTitle => 'Log out?';

  @override
  String get profileLogoutConfirmMessage =>
      'You will be returned to the sign-in screen.';

  @override
  String get profileLogoutFailed => 'Could not log out. Please try again.';

  @override
  String get profileTheme => 'Theme';

  @override
  String get profileThemeSystem => 'System';

  @override
  String get profileThemeLight => 'Light';

  @override
  String get profileThemeDark => 'Dark';

  @override
  String get profilePrivacyPolicy => 'Privacy policy';

  @override
  String get profileAppVersion => 'App version';

  @override
  String get profileGuestSellingPrompt =>
      'Sign in to start selling your devices.';

  @override
  String get profileGuestBuyingPrompt =>
      'Sign in to save and message about devices you like.';

  @override
  String get ratingsTitle => 'Ratings';

  @override
  String get ratingsEmpty => 'No ratings yet.';

  @override
  String ratingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '$count review',
    );
    return '$_temp0';
  }

  @override
  String ratingsMoreCount(int count) {
    return '+ $count more';
  }

  @override
  String get ratingsCommentLabel => 'Comment';

  @override
  String get ratingsCommentHint => 'Tell others how the trade went…';

  @override
  String get ratingsSubmit => 'Submit rating';

  @override
  String get ratingsSubmitted => 'Thanks for your rating!';

  @override
  String get ratingsValidationScoreRequired =>
      'Please tap a star to choose a rating.';

  @override
  String get postTradeRatingTitle => 'Rate your trade';

  @override
  String get postTradeRatingPrompt => 'How was your experience?';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Search phones, tablets…';

  @override
  String get searchFilters => 'Filters';

  @override
  String get searchFilterPrice => 'Price';

  @override
  String get searchFilterMinPrice => 'Min price';

  @override
  String get searchFilterMaxPrice => 'Max price';

  @override
  String get searchFilterPriceInvalid => 'Min price cannot exceed max price.';

  @override
  String get searchFilterLocation => 'Location';

  @override
  String get searchSortLabel => 'Sort by';

  @override
  String get searchSortNewest => 'Newest';

  @override
  String get searchSortPriceAsc => 'Price: low to high';

  @override
  String get searchSortPriceDesc => 'Price: high to low';

  @override
  String get searchSortRelevance => 'Relevance';

  @override
  String get searchApply => 'Apply';

  @override
  String get searchClear => 'Clear';

  @override
  String get searchEmpty => 'No results match your filters.';

  @override
  String get searchPrompt => 'Start typing or apply filters to search.';

  @override
  String searchActiveFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filters',
      one: '$count filter',
    );
    return '$_temp0';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navBrowse => 'Browse';

  @override
  String get navChat => 'Chat';

  @override
  String get navSaved => 'Saved';

  @override
  String get navProfile => 'Profile';

  @override
  String get chatListTitle => 'Messages';

  @override
  String get chatListEmpty => 'You have no conversations yet.';

  @override
  String get chatListUnknownUser => 'Unknown';

  @override
  String get chatListNoMessagesYet => 'No messages yet.';

  @override
  String get chatListGroupTag => 'Group';

  @override
  String get chatListGroupTitle => 'Group chat';

  @override
  String get savedTitle => 'Saved';

  @override
  String get savedEmpty => 'No saved items yet.';

  @override
  String get savedEmptyHint =>
      'Tap the heart on a listing to save it for later.';

  @override
  String get savedToggleAdded => 'Saved to your favourites.';

  @override
  String get savedToggleRemoved => 'Removed from your favourites.';

  @override
  String get savedToggleFailed =>
      'Could not update your saved list. Please try again.';

  @override
  String get sellerProfileTitle => 'Seller';

  @override
  String get sellerProfileListings => 'Listings';

  @override
  String get sellerProfileNoListings =>
      'This seller has no active listings yet.';

  @override
  String get sellerSeeProfile => 'See profile';

  @override
  String get feedFeaturedTitle => 'Featured devices';

  @override
  String get feedFeaturedSubtitle => 'Hand-picked listings worth a look.';

  @override
  String get feedFeaturedEmpty => 'No featured devices yet.';

  @override
  String currencyUnit(String price) {
    return '$price Ks';
  }

  @override
  String get feedSaveTooltip => 'Save';

  @override
  String get feedUnsaveTooltip => 'Unsave';

  @override
  String get feedCertifiedBadge => 'Certified';

  @override
  String feedWarrantyBadge(String duration) {
    return '$duration warranty';
  }

  @override
  String get feedTimeJustNow => 'Just now';

  @override
  String feedTimeMinutesAgo(int count) {
    return '${count}m ago';
  }

  @override
  String feedTimeHoursAgo(int count) {
    return '${count}h ago';
  }

  @override
  String feedTimeDaysAgo(int count) {
    return '${count}d ago';
  }

  @override
  String feedTimeWeeksAgo(int count) {
    return '${count}w ago';
  }

  @override
  String feedTimeMonthsAgo(int count) {
    return '${count}mo ago';
  }

  @override
  String feedTimeYearsAgo(int count) {
    return '${count}y ago';
  }

  @override
  String get compareTitle => 'Compare';

  @override
  String get compareActionCompare => 'Compare';

  @override
  String get compareSelectMore => 'Pick one more';

  @override
  String get compareClearAll => 'Clear';

  @override
  String get compareAddTooltip => 'Add to compare';

  @override
  String get compareRemoveTooltip => 'Remove from compare';

  @override
  String get compareEmpty => 'No devices in compare yet.';

  @override
  String get compareNeedsTwo => 'Add one more device to compare.';

  @override
  String get compareEmptyHint => 'Pick two devices to see them side by side.';

  @override
  String get compareEmptySlot => 'Pick a device';

  @override
  String get compareSnackAdded => 'Added to compare.';

  @override
  String get compareSnackRemoved => 'Removed from compare.';

  @override
  String get compareSnackFull => 'You can compare up to 2 devices.';

  @override
  String get comparePrice => 'Price';

  @override
  String get compareBrand => 'Brand';

  @override
  String get compareModel => 'Model';

  @override
  String get compareYear => 'Year';

  @override
  String get compareCondition => 'Condition';

  @override
  String get compareCategory => 'Category';

  @override
  String get compareValueUnknown => '—';

  @override
  String get creditsWalletTitle => 'My Wallet';

  @override
  String get creditsBalanceLabel => 'Your Balance';

  @override
  String get creditsUnit => 'credits';

  @override
  String get creditsBuyCredits => 'Buy Credits';

  @override
  String get creditsTransactionHistory => 'Transaction History';

  @override
  String get creditsNoTransactions => 'No transactions yet.';

  @override
  String creditsLoadTransactionsError(String error) {
    return 'Could not load transactions: $error';
  }

  @override
  String creditsBalanceAfter(int balance) {
    return 'bal $balance';
  }

  @override
  String get creditsBuyTitle => 'Buy Credits';

  @override
  String get creditsNoPackages => 'No packages available right now.';

  @override
  String creditsLoadPackagesError(String error) {
    return 'Could not load packages: $error';
  }

  @override
  String creditsPackageCredits(String credits) {
    return '$credits credits';
  }

  @override
  String creditsPackageBonus(int bonus) {
    return '+$bonus bonus';
  }

  @override
  String creditsPriceMmk(String amount) {
    return '$amount MMK';
  }

  @override
  String get creditsPriceCurrency => 'MMK';

  @override
  String get creditsTopupTitle => 'Top up';

  @override
  String get creditsTopupPackageNotFound => 'Package not found.';

  @override
  String get creditsTopupChooseMethod => 'Choose payment method';

  @override
  String get creditsTopupRefLabel => 'Transaction reference';

  @override
  String get creditsTopupRefLabelOptional => 'Transaction reference (optional)';

  @override
  String get creditsTopupRefHelper =>
      'From your KBZPay / Wave Money receipt — admins use this to verify your payment.';

  @override
  String get creditsTopupRefRequired =>
      'Please enter the transaction reference.';

  @override
  String get creditsTopupScreenshotLabel => 'Upload payment screenshot';

  @override
  String get creditsTopupScreenshotSelected => 'Screenshot attached';

  @override
  String get creditsTopupScreenshotHelper =>
      'Tap to attach a screenshot of your KBZPay / Wave Money payment.';

  @override
  String get creditsTopupScreenshotRequired =>
      'Please attach a payment screenshot.';

  @override
  String get creditsTopupScreenshotRemove => 'Remove screenshot';

  @override
  String get creditsTopupScreenshotPickGallery => 'Choose from gallery';

  @override
  String get creditsTopupScreenshotPickCamera => 'Take a photo';

  @override
  String get creditsTopupNotSignedIn => 'Sign in to submit a top-up request.';

  @override
  String get creditsTopupShowQr => 'Show QR code';

  @override
  String creditsTopupQrDialogTitle(String method) {
    return '$method QR';
  }

  @override
  String get creditsTopupQrHint => 'Scan this code in your payment app to pay.';

  @override
  String get creditsTopupQrMissing =>
      'QR image is not available yet. Please use the phone number above.';

  @override
  String get creditsTopupSubmit => 'Submit top-up request';

  @override
  String get creditsTopupDisclaimer =>
      'Credits are added to your wallet only after admins verify your payment in the app you used (e.g. KBZPay).';

  @override
  String creditsTopupSummaryCreditsWithBonus(String credits, int bonus) {
    return '$credits credits (incl. +$bonus bonus)';
  }

  @override
  String creditsTopupSummaryCredits(String credits) {
    return '$credits credits';
  }

  @override
  String creditsTopupPayInstruction(String amount) {
    return 'Pay $amount MMK to';
  }

  @override
  String get creditsTopupCopyTooltip => 'Copy';

  @override
  String get creditsTopupCopiedSnack => 'Copied';

  @override
  String creditsTopupMethodHint(String method) {
    return 'Use $method on your phone, send the exact amount, and paste the transaction reference below.';
  }

  @override
  String get creditsTopupSubmittedTitle => 'Top-up Submitted';

  @override
  String get creditsTopupSubmittedBody =>
      'Your request is under review. Top-ups are usually approved within 30 minutes.';

  @override
  String get creditsTopupOk => 'OK';

  @override
  String get creditsPaymentMethodKbzpay => 'KBZPay';

  @override
  String get creditsPaymentMethodWavemoney => 'Wave Money';

  @override
  String get creditsPaymentMethodMpt => 'MPT Money';

  @override
  String get creditsPaymentMethodMytel => 'Mytel Pay';

  @override
  String get creditsPaymentMethodOoredoo => 'Ooredoo Money';

  @override
  String get creditsPaymentMethodCash => 'Cash agent';

  @override
  String get creditsPaymentMethodAgentDestination =>
      'See in-app for nearest agent address';

  @override
  String get creditsRatesSectionTitle => 'What can I spend credits on?';

  @override
  String get creditsRatesEmpty => 'Pricing isn\'t available right now.';

  @override
  String creditsRateAmount(int amount) {
    return '$amount credits';
  }

  @override
  String get creditsRateLabelSafeTradingBuyer => 'Safe Trading — buyer fee';

  @override
  String get creditsRateLabelSafeTradingSeller => 'Safe Trading — seller fee';

  @override
  String get creditsRateLabelFeaturedListing => 'Featured listing (7 days)';

  @override
  String get creditsRateLabelListingRenewal => 'Listing renewal (30 days)';

  @override
  String get creditsRateLabelVerifiedSellerBadge =>
      'Verified Seller badge (monthly)';

  @override
  String get creditsRateLabelUrgentBadge => 'Urgent badge';

  @override
  String get creditsEarningSectionTitle => 'Earn free credits';

  @override
  String get creditsEarningEarnedBadge => 'Earned';

  @override
  String creditsEarningRewardAmount(int amount) {
    return '+$amount';
  }

  @override
  String get creditsEarningRuleSignupBonus => 'Welcome bonus';

  @override
  String get creditsEarningRuleSignupBonusDesc =>
      'Get free credits when you create your account.';

  @override
  String get creditsEarningRulePhoneVerified => 'Verify your phone';

  @override
  String get creditsEarningRulePhoneVerifiedDesc =>
      'Confirm your phone number with the OTP we send you.';

  @override
  String get creditsEarningRuleProfileCompleted => 'Complete your profile';

  @override
  String get creditsEarningRuleProfileCompletedDesc =>
      'Add your name, photo, city, and state.';

  @override
  String get creditsEarningRuleFirstListing => 'Post your first listing';

  @override
  String get creditsEarningRuleFirstListingDesc =>
      'List your first device for sale.';

  @override
  String get creditsEarningRuleReferral => 'Refer a friend';

  @override
  String get creditsEarningRuleReferralDesc =>
      'Earn credits when a friend you referred completes their first trade.';

  @override
  String get creditsEarningRuleDailyLogin => 'Daily login';

  @override
  String get creditsEarningRuleDailyLoginDesc =>
      'Open the app each day to claim a small reward.';

  @override
  String get creditsDailyLoginButton => 'Claim today\'s bonus';

  @override
  String get creditsDailyLoginAlreadyClaimed =>
      'You\'ve already claimed today\'s bonus.';

  @override
  String creditsDailyLoginAwarded(int amount) {
    return 'Daily bonus claimed: +$amount credits.';
  }

  @override
  String get creditsDailyLoginFailed =>
      'Could not claim daily bonus right now.';

  @override
  String get creditsReferralSectionTitle => 'Refer friends, earn credits';

  @override
  String get creditsReferralYourCode => 'Your referral code';

  @override
  String get creditsReferralCopyCode => 'Copy code';

  @override
  String get creditsReferralShare => 'Share invite';

  @override
  String get creditsReferralCopied => 'Referral code copied.';

  @override
  String creditsReferralShareMessage(String code) {
    return 'Join Trustfone with my referral code $code and we both earn free credits!';
  }

  @override
  String creditsReferralReferredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count friends referred',
      one: '1 friend referred',
      zero: 'No referrals yet',
    );
    return '$_temp0';
  }

  @override
  String get creditsReferralEnterCodeTitle => 'Have a referral code?';

  @override
  String get creditsReferralEnterCodeSubtitle =>
      'Add the code your friend gave you. They\'ll earn credits when you verify your phone.';

  @override
  String get creditsReferralCodeFieldLabel => 'Referral code';

  @override
  String get creditsReferralApply => 'Apply code';

  @override
  String get creditsReferralApplied => 'Referral code applied.';

  @override
  String get creditsReferralAlreadyApplied =>
      'A referral has already been applied.';

  @override
  String get creditsReferralInvalidCode => 'That referral code isn\'t valid.';

  @override
  String get creditsReferralFailed => 'Could not apply referral code.';

  @override
  String chatRequestSafeTradingCostHint(int amount) {
    return 'This will charge $amount credits from your wallet.';
  }

  @override
  String get profileWallet => 'My Wallet';

  @override
  String profileWalletBalance(String balance) {
    return '$balance credits';
  }

  @override
  String get profileWalletCardTitle => 'Trustfone Credits';

  @override
  String get profileWalletTagline =>
      'Spend on Safe Trading & featured listings.';

  @override
  String get profileWalletLowBalance =>
      'Low balance — top up to keep using features.';

  @override
  String profileWalletLastTopUp(String amount, String date) {
    return 'Last top-up: +$amount on $date';
  }
}
