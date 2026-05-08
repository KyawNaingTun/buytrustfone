import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_my.dart';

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
    Locale('my'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Trustfone'**
  String get appTitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageMyanmar.
  ///
  /// In en, this message translates to:
  /// **'Myanmar'**
  String get languageMyanmar;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get changeLanguage;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get authSignIn;

  /// No description provided for @authSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get authSignUp;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authCreateAccount;

  /// No description provided for @authResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get authResetPassword;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get authName;

  /// No description provided for @authEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email required'**
  String get authEmailRequired;

  /// No description provided for @authPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password required'**
  String get authPasswordRequired;

  /// No description provided for @authNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name required'**
  String get authNameRequired;

  /// No description provided for @authPasswordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Minimum 8 characters'**
  String get authPasswordMinLength;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authContinueWithFacebook.
  ///
  /// In en, this message translates to:
  /// **'Continue with Facebook'**
  String get authContinueWithFacebook;

  /// No description provided for @authNoAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get authNoAccountPrompt;

  /// No description provided for @authHasAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHasAccountPrompt;

  /// No description provided for @authCheckEmailToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Check your email to confirm your account.'**
  String get authCheckEmailToConfirm;

  /// No description provided for @authResetInstructions.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we will send you a link to reset your password.'**
  String get authResetInstructions;

  /// No description provided for @authSendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get authSendResetLink;

  /// No description provided for @authBackToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to Sign In'**
  String get authBackToSignIn;

  /// No description provided for @authResetLinkSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset email sent. Check your inbox.'**
  String get authResetLinkSent;

  /// No description provided for @authPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get authPhoneNumber;

  /// No description provided for @authPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number required'**
  String get authPhoneRequired;

  /// No description provided for @authPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number with country code (e.g. +959123456789)'**
  String get authPhoneInvalid;

  /// No description provided for @authSendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send Code'**
  String get authSendOtp;

  /// No description provided for @authOtpCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get authOtpCode;

  /// No description provided for @authOtpRequired.
  ///
  /// In en, this message translates to:
  /// **'Verification code required'**
  String get authOtpRequired;

  /// No description provided for @authOtpInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get authOtpInvalid;

  /// No description provided for @authVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get authVerify;

  /// No description provided for @authVerifyAndSignIn.
  ///
  /// In en, this message translates to:
  /// **'Verify and Sign In'**
  String get authVerifyAndSignIn;

  /// No description provided for @authVerifyAndCreate.
  ///
  /// In en, this message translates to:
  /// **'Verify and Create Account'**
  String get authVerifyAndCreate;

  /// No description provided for @authResendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get authResendOtp;

  /// No description provided for @authResendOtpIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String authResendOtpIn(int seconds);

  /// No description provided for @authChangePhone.
  ///
  /// In en, this message translates to:
  /// **'Change phone number'**
  String get authChangePhone;

  /// No description provided for @authOtpSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {phone}'**
  String authOtpSentTo(String phone);

  /// No description provided for @authPhoneSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your phone'**
  String get authPhoneSignInTitle;

  /// No description provided for @authPhoneSignUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authPhoneSignUpTitle;

  /// No description provided for @authMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More sign-in options'**
  String get authMoreOptions;

  /// No description provided for @authUseEmailInstead.
  ///
  /// In en, this message translates to:
  /// **'Use email instead'**
  String get authUseEmailInstead;

  /// No description provided for @authUsePhoneInstead.
  ///
  /// In en, this message translates to:
  /// **'Use phone instead'**
  String get authUsePhoneInstead;

  /// No description provided for @authContinueWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with Email'**
  String get authContinueWithEmail;

  /// No description provided for @authEmailSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with email'**
  String get authEmailSignInTitle;

  /// No description provided for @authEmailSignUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account with email'**
  String get authEmailSignUpTitle;

  /// No description provided for @authPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get authPromptTitle;

  /// No description provided for @authPromptLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get authPromptLater;

  /// No description provided for @authPromptToContact.
  ///
  /// In en, this message translates to:
  /// **'Sign in to message the seller and start a conversation.'**
  String get authPromptToContact;

  /// No description provided for @authPromptToFavorite.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save devices to your favorites.'**
  String get authPromptToFavorite;

  /// No description provided for @authPromptToSell.
  ///
  /// In en, this message translates to:
  /// **'Sign in to list your device for sale.'**
  String get authPromptToSell;

  /// No description provided for @authPromptToMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view your messages.'**
  String get authPromptToMessage;

  /// No description provided for @authPromptToProfile.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view and manage your profile.'**
  String get authPromptToProfile;

  /// No description provided for @authPromptToSaved.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see the devices you\'ve saved.'**
  String get authPromptToSaved;

  /// No description provided for @authPromptToMyListings.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view your listings.'**
  String get authPromptToMyListings;

  /// No description provided for @feedTitle.
  ///
  /// In en, this message translates to:
  /// **'Marketplace'**
  String get feedTitle;

  /// No description provided for @feedSell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get feedSell;

  /// No description provided for @feedMyListingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'My listings'**
  String get feedMyListingsTooltip;

  /// No description provided for @feedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No devices listed yet.'**
  String get feedEmpty;

  /// No description provided for @deviceDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get deviceDetailTitle;

  /// No description provided for @deviceDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get deviceDescription;

  /// No description provided for @deviceNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No description provided.'**
  String get deviceNoDescription;

  /// No description provided for @deviceSpecifications.
  ///
  /// In en, this message translates to:
  /// **'Specifications'**
  String get deviceSpecifications;

  /// No description provided for @deviceNoSpecs.
  ///
  /// In en, this message translates to:
  /// **'No specifications provided.'**
  String get deviceNoSpecs;

  /// No description provided for @deviceFeatures.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get deviceFeatures;

  /// No description provided for @deviceWarrantyAndCertificate.
  ///
  /// In en, this message translates to:
  /// **'Warranty & Certified'**
  String get deviceWarrantyAndCertificate;

  /// No description provided for @deviceWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get deviceWarranty;

  /// No description provided for @deviceStoreWarranty.
  ///
  /// In en, this message translates to:
  /// **'Store warranty'**
  String get deviceStoreWarranty;

  /// No description provided for @deviceCertificate.
  ///
  /// In en, this message translates to:
  /// **'Certified'**
  String get deviceCertificate;

  /// No description provided for @deviceCertificateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get deviceCertificateAvailable;

  /// No description provided for @deviceCertificateNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get deviceCertificateNone;

  /// No description provided for @deviceContactSeller.
  ///
  /// In en, this message translates to:
  /// **'Contact Seller'**
  String get deviceContactSeller;

  /// No description provided for @deviceSoldOutBadge.
  ///
  /// In en, this message translates to:
  /// **'SOLD'**
  String get deviceSoldOutBadge;

  /// No description provided for @deviceSoldOutDisabled.
  ///
  /// In en, this message translates to:
  /// **'Sold out'**
  String get deviceSoldOutDisabled;

  /// No description provided for @deviceOwnListing.
  ///
  /// In en, this message translates to:
  /// **'This is your own listing.'**
  String get deviceOwnListing;

  /// No description provided for @deviceListedOn.
  ///
  /// In en, this message translates to:
  /// **'Listed {date}'**
  String deviceListedOn(String date);

  /// No description provided for @deviceStoreWarrantyMonths.
  ///
  /// In en, this message translates to:
  /// **'{months} months'**
  String deviceStoreWarrantyMonths(int months);

  /// No description provided for @warrantyNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get warrantyNone;

  /// No description provided for @warranty1Month.
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get warranty1Month;

  /// No description provided for @warranty3Months.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get warranty3Months;

  /// No description provided for @warranty6Months.
  ///
  /// In en, this message translates to:
  /// **'6 months'**
  String get warranty6Months;

  /// No description provided for @warranty12Months.
  ///
  /// In en, this message translates to:
  /// **'12 months'**
  String get warranty12Months;

  /// No description provided for @specRam.
  ///
  /// In en, this message translates to:
  /// **'RAM'**
  String get specRam;

  /// No description provided for @specStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get specStorage;

  /// No description provided for @specProcessor.
  ///
  /// In en, this message translates to:
  /// **'Processor'**
  String get specProcessor;

  /// No description provided for @specDisplay.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get specDisplay;

  /// No description provided for @specCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get specCamera;

  /// No description provided for @specBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get specBattery;

  /// No description provided for @specRamHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 8GB'**
  String get specRamHint;

  /// No description provided for @specStorageHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 256GB'**
  String get specStorageHint;

  /// No description provided for @specProcessorHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Snapdragon 8 Gen 2'**
  String get specProcessorHint;

  /// No description provided for @specDisplayHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 6.7\" AMOLED 120Hz'**
  String get specDisplayHint;

  /// No description provided for @specCameraHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 108MP + 12MP'**
  String get specCameraHint;

  /// No description provided for @specBatteryHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 5000mAh'**
  String get specBatteryHint;

  /// No description provided for @createTitle.
  ///
  /// In en, this message translates to:
  /// **'List a device'**
  String get createTitle;

  /// No description provided for @createStepBasics.
  ///
  /// In en, this message translates to:
  /// **'Basics'**
  String get createStepBasics;

  /// No description provided for @createStepSpecs.
  ///
  /// In en, this message translates to:
  /// **'Specifications'**
  String get createStepSpecs;

  /// No description provided for @createStepPricing.
  ///
  /// In en, this message translates to:
  /// **'Pricing & Warranty'**
  String get createStepPricing;

  /// No description provided for @createStepImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get createStepImages;

  /// No description provided for @createFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title *'**
  String get createFieldTitle;

  /// No description provided for @createFieldBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get createFieldBrand;

  /// No description provided for @createFieldModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get createFieldModel;

  /// No description provided for @createFieldYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get createFieldYear;

  /// No description provided for @createFieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get createFieldCategory;

  /// No description provided for @createFieldCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get createFieldCondition;

  /// No description provided for @createFieldCountry.
  ///
  /// In en, this message translates to:
  /// **'Country *'**
  String get createFieldCountry;

  /// No description provided for @createFieldState.
  ///
  /// In en, this message translates to:
  /// **'State / Region *'**
  String get createFieldState;

  /// No description provided for @createFieldCity.
  ///
  /// In en, this message translates to:
  /// **'City / Township *'**
  String get createFieldCity;

  /// No description provided for @createValidationLocationRequired.
  ///
  /// In en, this message translates to:
  /// **'Please pick a country, state, and city.'**
  String get createValidationLocationRequired;

  /// No description provided for @createFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get createFieldDescription;

  /// No description provided for @createFieldPrice.
  ///
  /// In en, this message translates to:
  /// **'Price *'**
  String get createFieldPrice;

  /// No description provided for @createFieldWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get createFieldWarranty;

  /// No description provided for @createFieldStoreWarrantyMonths.
  ///
  /// In en, this message translates to:
  /// **'Store warranty (months)'**
  String get createFieldStoreWarrantyMonths;

  /// No description provided for @createHasCertificate.
  ///
  /// In en, this message translates to:
  /// **'Has certificate / receipt'**
  String get createHasCertificate;

  /// No description provided for @createImagesHint.
  ///
  /// In en, this message translates to:
  /// **'Add up to 10 images. The first image is shown as the cover.'**
  String get createImagesHint;

  /// No description provided for @createImageCover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get createImageCover;

  /// No description provided for @createPickCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get createPickCamera;

  /// No description provided for @createPickGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get createPickGallery;

  /// No description provided for @createValidationTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get createValidationTitleRequired;

  /// No description provided for @createValidationYearInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid year'**
  String get createValidationYearInvalid;

  /// No description provided for @createValidationPriceRequired.
  ///
  /// In en, this message translates to:
  /// **'Price is required'**
  String get createValidationPriceRequired;

  /// No description provided for @createValidationPriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid price'**
  String get createValidationPriceInvalid;

  /// No description provided for @createValidationNumberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get createValidationNumberInvalid;

  /// No description provided for @createValidationImageRequired.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one image.'**
  String get createValidationImageRequired;

  /// No description provided for @createSignInRequired.
  ///
  /// In en, this message translates to:
  /// **'You need to sign in to create a listing.'**
  String get createSignInRequired;

  /// No description provided for @createSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Listing submitted for review.'**
  String get createSubmitted;

  /// No description provided for @myDevicesTitle.
  ///
  /// In en, this message translates to:
  /// **'My listings'**
  String get myDevicesTitle;

  /// No description provided for @myDevicesNewListing.
  ///
  /// In en, this message translates to:
  /// **'New listing'**
  String get myDevicesNewListing;

  /// No description provided for @myDevicesEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no listings yet.'**
  String get myDevicesEmpty;

  /// No description provided for @myDevicesListDevice.
  ///
  /// In en, this message translates to:
  /// **'List a device'**
  String get myDevicesListDevice;

  /// No description provided for @myDevicesSignInPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view your listings.'**
  String get myDevicesSignInPrompt;

  /// No description provided for @myDevicesMarkSold.
  ///
  /// In en, this message translates to:
  /// **'Mark as sold'**
  String get myDevicesMarkSold;

  /// No description provided for @myDevicesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit listing'**
  String get myDevicesEdit;

  /// No description provided for @myDevicesViewManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get myDevicesViewManage;

  /// No description provided for @myDevicesViewPreview.
  ///
  /// In en, this message translates to:
  /// **'Buyer view'**
  String get myDevicesViewPreview;

  /// No description provided for @editTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit listing'**
  String get editTitle;

  /// No description provided for @editSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get editSave;

  /// No description provided for @editSaved.
  ///
  /// In en, this message translates to:
  /// **'Listing updated.'**
  String get editSaved;

  /// No description provided for @myDevicesDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete listing?'**
  String get myDevicesDeleteTitle;

  /// No description provided for @myDevicesDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get myDevicesDeleteConfirm;

  /// No description provided for @myDevicesSectionActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get myDevicesSectionActive;

  /// No description provided for @myDevicesSectionPending.
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get myDevicesSectionPending;

  /// No description provided for @myDevicesSectionSold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get myDevicesSectionSold;

  /// No description provided for @myDevicesSectionRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get myDevicesSectionRejected;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusSold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get statusSold;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatTitle;

  /// No description provided for @chatSafeTradingActive.
  ///
  /// In en, this message translates to:
  /// **'Safe Trading Active'**
  String get chatSafeTradingActive;

  /// No description provided for @chatMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Type a message…'**
  String get chatMessageHint;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// No description provided for @chatEmpty.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Say hi!'**
  String get chatEmpty;

  /// No description provided for @chatYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get chatYou;

  /// No description provided for @chatRoleBuyer.
  ///
  /// In en, this message translates to:
  /// **'BUYER'**
  String get chatRoleBuyer;

  /// No description provided for @chatRoleSeller.
  ///
  /// In en, this message translates to:
  /// **'SELLER'**
  String get chatRoleSeller;

  /// No description provided for @chatRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'ADMIN'**
  String get chatRoleAdmin;

  /// No description provided for @chatContactInfoBlocked.
  ///
  /// In en, this message translates to:
  /// **'Sharing contact information is not allowed in chat.'**
  String get chatContactInfoBlocked;

  /// No description provided for @chatMessageEmpty.
  ///
  /// In en, this message translates to:
  /// **'Message cannot be empty.'**
  String get chatMessageEmpty;

  /// No description provided for @chatRequestSafeTrading.
  ///
  /// In en, this message translates to:
  /// **'Request Safe Trading'**
  String get chatRequestSafeTrading;

  /// No description provided for @chatRequestSafeTradingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Have an admin oversee payment and delivery.'**
  String get chatRequestSafeTradingSubtitle;

  /// No description provided for @chatRequestSafeTradingConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Safe Trading?'**
  String get chatRequestSafeTradingConfirmTitle;

  /// No description provided for @chatRequestSafeTradingConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'An admin will join this chat to help verify payment and delivery. Continue?'**
  String get chatRequestSafeTradingConfirmBody;

  /// No description provided for @chatRequestSafeTradingConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get chatRequestSafeTradingConfirmAction;

  /// No description provided for @chatRequestSafeTradingSuccess.
  ///
  /// In en, this message translates to:
  /// **'Safe trading request sent. An admin will review it shortly.'**
  String get chatRequestSafeTradingSuccess;

  /// No description provided for @chatRequestSafeTradingAlreadyRequested.
  ///
  /// In en, this message translates to:
  /// **'A safe trading request already exists for this conversation.'**
  String get chatRequestSafeTradingAlreadyRequested;

  /// No description provided for @chatLearnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn more'**
  String get chatLearnMore;

  /// No description provided for @chatSafeTradingLearnMoreTitle.
  ///
  /// In en, this message translates to:
  /// **'About Safe Trading'**
  String get chatSafeTradingLearnMoreTitle;

  /// No description provided for @chatSafeTradingLearnMoreBody.
  ///
  /// In en, this message translates to:
  /// **'Safe Trading adds a marketplace admin to your chat to oversee the transaction. The admin verifies the buyer\'s payment, confirms delivery of the device, and only releases funds to the seller once both sides have confirmed. This protects buyers from fraud and gives sellers peace of mind.'**
  String get chatSafeTradingLearnMoreBody;

  /// No description provided for @safeTradingStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get safeTradingStatusPending;

  /// No description provided for @safeTradingStatusPendingDesc.
  ///
  /// In en, this message translates to:
  /// **'Waiting for an admin to review your request.'**
  String get safeTradingStatusPendingDesc;

  /// No description provided for @safeTradingStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted by admin'**
  String get safeTradingStatusAccepted;

  /// No description provided for @safeTradingStatusAcceptedDesc.
  ///
  /// In en, this message translates to:
  /// **'An admin has joined the chat to assist with the trade.'**
  String get safeTradingStatusAcceptedDesc;

  /// No description provided for @safeTradingStatusPaymentVerified.
  ///
  /// In en, this message translates to:
  /// **'Payment verified'**
  String get safeTradingStatusPaymentVerified;

  /// No description provided for @safeTradingStatusPaymentVerifiedDesc.
  ///
  /// In en, this message translates to:
  /// **'The buyer\'s payment has been received and verified.'**
  String get safeTradingStatusPaymentVerifiedDesc;

  /// No description provided for @safeTradingStatusDeliveryVerified.
  ///
  /// In en, this message translates to:
  /// **'Delivery verified'**
  String get safeTradingStatusDeliveryVerified;

  /// No description provided for @safeTradingStatusDeliveryVerifiedDesc.
  ///
  /// In en, this message translates to:
  /// **'The device has been delivered and confirmed.'**
  String get safeTradingStatusDeliveryVerifiedDesc;

  /// No description provided for @safeTradingStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get safeTradingStatusCompleted;

  /// No description provided for @safeTradingStatusCompletedDesc.
  ///
  /// In en, this message translates to:
  /// **'Trade completed successfully. Funds released to the seller.'**
  String get safeTradingStatusCompletedDesc;

  /// No description provided for @safeTradingStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get safeTradingStatusRejected;

  /// No description provided for @safeTradingStatusRejectedDesc.
  ///
  /// In en, this message translates to:
  /// **'The safe trading request was rejected.'**
  String get safeTradingStatusRejectedDesc;

  /// No description provided for @safeTradingStatusDisputed.
  ///
  /// In en, this message translates to:
  /// **'Disputed'**
  String get safeTradingStatusDisputed;

  /// No description provided for @safeTradingStatusDisputedDesc.
  ///
  /// In en, this message translates to:
  /// **'A dispute has been raised on this trade.'**
  String get safeTradingStatusDisputedDesc;

  /// No description provided for @chatQuickReplyGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello!'**
  String get chatQuickReplyGreeting;

  /// No description provided for @chatQuickReplyStillAvailable.
  ///
  /// In en, this message translates to:
  /// **'Is this still available?'**
  String get chatQuickReplyStillAvailable;

  /// No description provided for @chatViewDevice.
  ///
  /// In en, this message translates to:
  /// **'View product'**
  String get chatViewDevice;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileMyAccount.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get profileMyAccount;

  /// No description provided for @profileViewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get profileViewProfile;

  /// No description provided for @profileEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEditProfile;

  /// No description provided for @profileSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettings;

  /// No description provided for @profileSelling.
  ///
  /// In en, this message translates to:
  /// **'Selling'**
  String get profileSelling;

  /// No description provided for @profileBuying.
  ///
  /// In en, this message translates to:
  /// **'Buying'**
  String get profileBuying;

  /// No description provided for @profileMyListings.
  ///
  /// In en, this message translates to:
  /// **'My listings'**
  String get profileMyListings;

  /// No description provided for @profileMyLikes.
  ///
  /// In en, this message translates to:
  /// **'My likes'**
  String get profileMyLikes;

  /// No description provided for @profileNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get profileNotVerified;

  /// No description provided for @profileVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get profileVerified;

  /// No description provided for @profileNoRatingsShort.
  ///
  /// In en, this message translates to:
  /// **'0.0 (0 reviews)'**
  String get profileNoRatingsShort;

  /// No description provided for @profileListingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 listings} one{1 listing} other{{count} listings}}'**
  String profileListingsCount(int count);

  /// No description provided for @profileLikesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 likes} one{1 like} other{{count} likes}}'**
  String profileLikesCount(int count);

  /// No description provided for @profileGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account'**
  String get profileGuestTitle;

  /// No description provided for @profileGuestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save listings, message sellers, and list your own devices.'**
  String get profileGuestSubtitle;

  /// No description provided for @profileSectionPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get profileSectionPreferences;

  /// No description provided for @profileSectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileSectionAccount;

  /// No description provided for @settingsChatSounds.
  ///
  /// In en, this message translates to:
  /// **'Chat sounds'**
  String get settingsChatSounds;

  /// No description provided for @settingsChatSoundsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Play a sound when sending or receiving messages'**
  String get settingsChatSoundsSubtitle;

  /// No description provided for @feedSignInBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Trustfone'**
  String get feedSignInBannerTitle;

  /// No description provided for @feedSignInBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save listings, message sellers, and post your own devices.'**
  String get feedSignInBannerSubtitle;

  /// No description provided for @feedSafeTradingBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Trade safely with Safe Trading'**
  String get feedSafeTradingBannerTitle;

  /// No description provided for @feedSafeTradingBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Our verified escrow service protects your money and device until both sides confirm the deal.'**
  String get feedSafeTradingBannerSubtitle;

  /// No description provided for @feedSafeTradingBannerCta.
  ///
  /// In en, this message translates to:
  /// **'Learn more'**
  String get feedSafeTradingBannerCta;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Trustfone'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Buy and sell second-hand phones with confidence.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeSlide2Title.
  ///
  /// In en, this message translates to:
  /// **'Trade safely'**
  String get welcomeSlide2Title;

  /// No description provided for @welcomeSlide2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Our escrow service protects every payment and delivery.'**
  String get welcomeSlide2Subtitle;

  /// No description provided for @welcomeSlide3Title.
  ///
  /// In en, this message translates to:
  /// **'Chat securely'**
  String get welcomeSlide3Title;

  /// No description provided for @welcomeSlide3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Message buyers and sellers in-app. Contact info is filtered to keep you safe.'**
  String get welcomeSlide3Subtitle;

  /// No description provided for @welcomeSlide4Title.
  ///
  /// In en, this message translates to:
  /// **'Find your perfect phone'**
  String get welcomeSlide4Title;

  /// No description provided for @welcomeSlide4Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse verified listings, compare specs, and message sellers directly.'**
  String get welcomeSlide4Subtitle;

  /// No description provided for @welcomeContinueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get welcomeContinueAsGuest;

  /// No description provided for @welcomeTermsAgreement.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to our'**
  String get welcomeTermsAgreement;

  /// No description provided for @welcomeTermsLink.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get welcomeTermsLink;

  /// No description provided for @welcomePrivacyLink.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get welcomePrivacyLink;

  /// No description provided for @welcomeAnd.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get welcomeAnd;

  /// No description provided for @phoneVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your phone'**
  String get phoneVerifyTitle;

  /// No description provided for @phoneVerifyReasonSell.
  ///
  /// In en, this message translates to:
  /// **'Verify your phone number before you list a device. This helps buyers reach you and keeps the marketplace safe.'**
  String get phoneVerifyReasonSell;

  /// No description provided for @phoneVerifyReasonContact.
  ///
  /// In en, this message translates to:
  /// **'Verify your phone number before messaging the seller. This helps sellers know they\'re talking to a real buyer.'**
  String get phoneVerifyReasonContact;

  /// No description provided for @phoneVerifyDone.
  ///
  /// In en, this message translates to:
  /// **'Phone verified.'**
  String get phoneVerifyDone;

  /// No description provided for @phoneVerifyChange.
  ///
  /// In en, this message translates to:
  /// **'Use a different number'**
  String get phoneVerifyChange;

  /// No description provided for @profileCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get profileCity;

  /// No description provided for @profileState.
  ///
  /// In en, this message translates to:
  /// **'State / Region'**
  String get profileState;

  /// No description provided for @profileCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get profileCountry;

  /// No description provided for @profilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get profilePhone;

  /// No description provided for @profileSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get profileSave;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile updated.'**
  String get profileSaved;

  /// No description provided for @profileAvatarUpdate.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get profileAvatarUpdate;

  /// No description provided for @profileUploadingAvatar.
  ///
  /// In en, this message translates to:
  /// **'Uploading photo…'**
  String get profileUploadingAvatar;

  /// No description provided for @profileNotSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Not signed in.'**
  String get profileNotSignedIn;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get profileLogout;

  /// No description provided for @profileLogoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get profileLogoutConfirmTitle;

  /// No description provided for @profileLogoutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'You will be returned to the sign-in screen.'**
  String get profileLogoutConfirmMessage;

  /// No description provided for @profileLogoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not log out. Please try again.'**
  String get profileLogoutFailed;

  /// No description provided for @profileTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get profileTheme;

  /// No description provided for @profileThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get profileThemeSystem;

  /// No description provided for @profileThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get profileThemeLight;

  /// No description provided for @profileThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get profileThemeDark;

  /// No description provided for @profilePrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get profilePrivacyPolicy;

  /// No description provided for @profileAppVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get profileAppVersion;

  /// No description provided for @profileGuestSellingPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign in to start selling your devices.'**
  String get profileGuestSellingPrompt;

  /// No description provided for @profileGuestBuyingPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save and message about devices you like.'**
  String get profileGuestBuyingPrompt;

  /// No description provided for @ratingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ratings'**
  String get ratingsTitle;

  /// No description provided for @ratingsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No ratings yet.'**
  String get ratingsEmpty;

  /// No description provided for @ratingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} review} other{{count} reviews}}'**
  String ratingsCount(int count);

  /// No description provided for @ratingsMoreCount.
  ///
  /// In en, this message translates to:
  /// **'+ {count} more'**
  String ratingsMoreCount(int count);

  /// No description provided for @ratingsCommentLabel.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get ratingsCommentLabel;

  /// No description provided for @ratingsCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Tell others how the trade went…'**
  String get ratingsCommentHint;

  /// No description provided for @ratingsSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit rating'**
  String get ratingsSubmit;

  /// No description provided for @ratingsSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Thanks for your rating!'**
  String get ratingsSubmitted;

  /// No description provided for @ratingsValidationScoreRequired.
  ///
  /// In en, this message translates to:
  /// **'Please tap a star to choose a rating.'**
  String get ratingsValidationScoreRequired;

  /// No description provided for @postTradeRatingTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate your trade'**
  String get postTradeRatingTitle;

  /// No description provided for @postTradeRatingPrompt.
  ///
  /// In en, this message translates to:
  /// **'How was your experience?'**
  String get postTradeRatingPrompt;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search phones, tablets…'**
  String get searchHint;

  /// No description provided for @searchFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get searchFilters;

  /// No description provided for @searchFilterPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get searchFilterPrice;

  /// No description provided for @searchFilterMinPrice.
  ///
  /// In en, this message translates to:
  /// **'Min price'**
  String get searchFilterMinPrice;

  /// No description provided for @searchFilterMaxPrice.
  ///
  /// In en, this message translates to:
  /// **'Max price'**
  String get searchFilterMaxPrice;

  /// No description provided for @searchFilterPriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Min price cannot exceed max price.'**
  String get searchFilterPriceInvalid;

  /// No description provided for @searchFilterLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get searchFilterLocation;

  /// No description provided for @searchSortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get searchSortLabel;

  /// No description provided for @searchSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get searchSortNewest;

  /// No description provided for @searchSortPriceAsc.
  ///
  /// In en, this message translates to:
  /// **'Price: low to high'**
  String get searchSortPriceAsc;

  /// No description provided for @searchSortPriceDesc.
  ///
  /// In en, this message translates to:
  /// **'Price: high to low'**
  String get searchSortPriceDesc;

  /// No description provided for @searchSortRelevance.
  ///
  /// In en, this message translates to:
  /// **'Relevance'**
  String get searchSortRelevance;

  /// No description provided for @searchApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get searchApply;

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get searchClear;

  /// No description provided for @searchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No results match your filters.'**
  String get searchEmpty;

  /// No description provided for @searchPrompt.
  ///
  /// In en, this message translates to:
  /// **'Start typing or apply filters to search.'**
  String get searchPrompt;

  /// No description provided for @searchActiveFilters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} filter} other{{count} filters}}'**
  String searchActiveFilters(int count);

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get navBrowse;

  /// No description provided for @navChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get navChat;

  /// No description provided for @navSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get navSaved;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @chatListTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get chatListTitle;

  /// No description provided for @chatListEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no conversations yet.'**
  String get chatListEmpty;

  /// No description provided for @chatListUnknownUser.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get chatListUnknownUser;

  /// No description provided for @chatListNoMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet.'**
  String get chatListNoMessagesYet;

  /// No description provided for @chatListGroupTag.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get chatListGroupTag;

  /// No description provided for @chatListGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Group chat'**
  String get chatListGroupTitle;

  /// No description provided for @savedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedTitle;

  /// No description provided for @savedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved items yet.'**
  String get savedEmpty;

  /// No description provided for @savedEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on a listing to save it for later.'**
  String get savedEmptyHint;

  /// No description provided for @savedToggleAdded.
  ///
  /// In en, this message translates to:
  /// **'Saved to your favourites.'**
  String get savedToggleAdded;

  /// No description provided for @savedToggleRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from your favourites.'**
  String get savedToggleRemoved;

  /// No description provided for @savedToggleFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update your saved list. Please try again.'**
  String get savedToggleFailed;

  /// No description provided for @sellerProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get sellerProfileTitle;

  /// No description provided for @sellerProfileListings.
  ///
  /// In en, this message translates to:
  /// **'Listings'**
  String get sellerProfileListings;

  /// No description provided for @sellerProfileNoListings.
  ///
  /// In en, this message translates to:
  /// **'This seller has no active listings yet.'**
  String get sellerProfileNoListings;

  /// No description provided for @sellerSeeProfile.
  ///
  /// In en, this message translates to:
  /// **'See profile'**
  String get sellerSeeProfile;

  /// No description provided for @feedFeaturedTitle.
  ///
  /// In en, this message translates to:
  /// **'Featured devices'**
  String get feedFeaturedTitle;

  /// No description provided for @feedFeaturedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hand-picked listings worth a look.'**
  String get feedFeaturedSubtitle;

  /// No description provided for @feedFeaturedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No featured devices yet.'**
  String get feedFeaturedEmpty;

  /// No description provided for @currencyUnit.
  ///
  /// In en, this message translates to:
  /// **'{price} Ks'**
  String currencyUnit(String price);

  /// No description provided for @feedSaveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get feedSaveTooltip;

  /// No description provided for @feedUnsaveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Unsave'**
  String get feedUnsaveTooltip;

  /// No description provided for @feedCertifiedBadge.
  ///
  /// In en, this message translates to:
  /// **'Certified'**
  String get feedCertifiedBadge;

  /// No description provided for @feedWarrantyBadge.
  ///
  /// In en, this message translates to:
  /// **'{duration} warranty'**
  String feedWarrantyBadge(String duration);

  /// No description provided for @feedTimeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get feedTimeJustNow;

  /// No description provided for @feedTimeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String feedTimeMinutesAgo(int count);

  /// No description provided for @feedTimeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String feedTimeHoursAgo(int count);

  /// No description provided for @feedTimeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String feedTimeDaysAgo(int count);

  /// No description provided for @feedTimeWeeksAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}w ago'**
  String feedTimeWeeksAgo(int count);

  /// No description provided for @feedTimeMonthsAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}mo ago'**
  String feedTimeMonthsAgo(int count);

  /// No description provided for @feedTimeYearsAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}y ago'**
  String feedTimeYearsAgo(int count);

  /// No description provided for @compareTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compareTitle;

  /// No description provided for @compareActionCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compareActionCompare;

  /// No description provided for @compareSelectMore.
  ///
  /// In en, this message translates to:
  /// **'Pick one more'**
  String get compareSelectMore;

  /// No description provided for @compareClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get compareClearAll;

  /// No description provided for @compareAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add to compare'**
  String get compareAddTooltip;

  /// No description provided for @compareRemoveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove from compare'**
  String get compareRemoveTooltip;

  /// No description provided for @compareEmpty.
  ///
  /// In en, this message translates to:
  /// **'No devices in compare yet.'**
  String get compareEmpty;

  /// No description provided for @compareNeedsTwo.
  ///
  /// In en, this message translates to:
  /// **'Add one more device to compare.'**
  String get compareNeedsTwo;

  /// No description provided for @compareEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Pick two devices to see them side by side.'**
  String get compareEmptyHint;

  /// No description provided for @compareEmptySlot.
  ///
  /// In en, this message translates to:
  /// **'Pick a device'**
  String get compareEmptySlot;

  /// No description provided for @compareSnackAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to compare.'**
  String get compareSnackAdded;

  /// No description provided for @compareSnackRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from compare.'**
  String get compareSnackRemoved;

  /// No description provided for @compareSnackFull.
  ///
  /// In en, this message translates to:
  /// **'You can compare up to 2 devices.'**
  String get compareSnackFull;

  /// No description provided for @comparePrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get comparePrice;

  /// No description provided for @compareBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get compareBrand;

  /// No description provided for @compareModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get compareModel;

  /// No description provided for @compareYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get compareYear;

  /// No description provided for @compareCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get compareCondition;

  /// No description provided for @compareCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get compareCategory;

  /// No description provided for @compareValueUnknown.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get compareValueUnknown;

  /// No description provided for @creditsWalletTitle.
  ///
  /// In en, this message translates to:
  /// **'My Wallet'**
  String get creditsWalletTitle;

  /// No description provided for @creditsBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Your Balance'**
  String get creditsBalanceLabel;

  /// No description provided for @creditsUnit.
  ///
  /// In en, this message translates to:
  /// **'credits'**
  String get creditsUnit;

  /// No description provided for @creditsBuyCredits.
  ///
  /// In en, this message translates to:
  /// **'Buy Credits'**
  String get creditsBuyCredits;

  /// No description provided for @creditsTransactionHistory.
  ///
  /// In en, this message translates to:
  /// **'Transaction History'**
  String get creditsTransactionHistory;

  /// No description provided for @creditsNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet.'**
  String get creditsNoTransactions;

  /// No description provided for @creditsLoadTransactionsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load transactions: {error}'**
  String creditsLoadTransactionsError(String error);

  /// No description provided for @creditsBalanceAfter.
  ///
  /// In en, this message translates to:
  /// **'bal {balance}'**
  String creditsBalanceAfter(int balance);

  /// No description provided for @creditsBuyTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy Credits'**
  String get creditsBuyTitle;

  /// No description provided for @creditsNoPackages.
  ///
  /// In en, this message translates to:
  /// **'No packages available right now.'**
  String get creditsNoPackages;

  /// No description provided for @creditsLoadPackagesError.
  ///
  /// In en, this message translates to:
  /// **'Could not load packages: {error}'**
  String creditsLoadPackagesError(String error);

  /// No description provided for @creditsPackageCredits.
  ///
  /// In en, this message translates to:
  /// **'{credits} credits'**
  String creditsPackageCredits(String credits);

  /// No description provided for @creditsPackageBonus.
  ///
  /// In en, this message translates to:
  /// **'+{bonus} bonus'**
  String creditsPackageBonus(int bonus);

  /// No description provided for @creditsPriceMmk.
  ///
  /// In en, this message translates to:
  /// **'{amount} MMK'**
  String creditsPriceMmk(String amount);

  /// No description provided for @creditsPriceCurrency.
  ///
  /// In en, this message translates to:
  /// **'MMK'**
  String get creditsPriceCurrency;

  /// No description provided for @creditsTopupTitle.
  ///
  /// In en, this message translates to:
  /// **'Top up'**
  String get creditsTopupTitle;

  /// No description provided for @creditsTopupPackageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Package not found.'**
  String get creditsTopupPackageNotFound;

  /// No description provided for @creditsTopupChooseMethod.
  ///
  /// In en, this message translates to:
  /// **'Choose payment method'**
  String get creditsTopupChooseMethod;

  /// No description provided for @creditsTopupRefLabel.
  ///
  /// In en, this message translates to:
  /// **'Transaction reference'**
  String get creditsTopupRefLabel;

  /// No description provided for @creditsTopupRefLabelOptional.
  ///
  /// In en, this message translates to:
  /// **'Transaction reference (optional)'**
  String get creditsTopupRefLabelOptional;

  /// No description provided for @creditsTopupRefHelper.
  ///
  /// In en, this message translates to:
  /// **'From your KBZPay / Wave Money receipt — admins use this to verify your payment.'**
  String get creditsTopupRefHelper;

  /// No description provided for @creditsTopupRefRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the transaction reference.'**
  String get creditsTopupRefRequired;

  /// No description provided for @creditsTopupScreenshotLabel.
  ///
  /// In en, this message translates to:
  /// **'Upload payment screenshot'**
  String get creditsTopupScreenshotLabel;

  /// No description provided for @creditsTopupScreenshotSelected.
  ///
  /// In en, this message translates to:
  /// **'Screenshot attached'**
  String get creditsTopupScreenshotSelected;

  /// No description provided for @creditsTopupScreenshotHelper.
  ///
  /// In en, this message translates to:
  /// **'Tap to attach a screenshot of your KBZPay / Wave Money payment.'**
  String get creditsTopupScreenshotHelper;

  /// No description provided for @creditsTopupScreenshotRequired.
  ///
  /// In en, this message translates to:
  /// **'Please attach a payment screenshot.'**
  String get creditsTopupScreenshotRequired;

  /// No description provided for @creditsTopupScreenshotRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove screenshot'**
  String get creditsTopupScreenshotRemove;

  /// No description provided for @creditsTopupScreenshotPickGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get creditsTopupScreenshotPickGallery;

  /// No description provided for @creditsTopupScreenshotPickCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get creditsTopupScreenshotPickCamera;

  /// No description provided for @creditsTopupNotSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to submit a top-up request.'**
  String get creditsTopupNotSignedIn;

  /// No description provided for @creditsTopupShowQr.
  ///
  /// In en, this message translates to:
  /// **'Show QR code'**
  String get creditsTopupShowQr;

  /// No description provided for @creditsTopupQrDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'{method} QR'**
  String creditsTopupQrDialogTitle(String method);

  /// No description provided for @creditsTopupQrHint.
  ///
  /// In en, this message translates to:
  /// **'Scan this code in your payment app to pay.'**
  String get creditsTopupQrHint;

  /// No description provided for @creditsTopupQrMissing.
  ///
  /// In en, this message translates to:
  /// **'QR image is not available yet. Please use the phone number above.'**
  String get creditsTopupQrMissing;

  /// No description provided for @creditsTopupSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit top-up request'**
  String get creditsTopupSubmit;

  /// No description provided for @creditsTopupDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Credits are added to your wallet only after admins verify your payment in the app you used (e.g. KBZPay).'**
  String get creditsTopupDisclaimer;

  /// No description provided for @creditsTopupSummaryCreditsWithBonus.
  ///
  /// In en, this message translates to:
  /// **'{credits} credits (incl. +{bonus} bonus)'**
  String creditsTopupSummaryCreditsWithBonus(String credits, int bonus);

  /// No description provided for @creditsTopupSummaryCredits.
  ///
  /// In en, this message translates to:
  /// **'{credits} credits'**
  String creditsTopupSummaryCredits(String credits);

  /// No description provided for @creditsTopupPayInstruction.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} MMK to'**
  String creditsTopupPayInstruction(String amount);

  /// No description provided for @creditsTopupCopyTooltip.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get creditsTopupCopyTooltip;

  /// No description provided for @creditsTopupCopiedSnack.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get creditsTopupCopiedSnack;

  /// No description provided for @creditsTopupMethodHint.
  ///
  /// In en, this message translates to:
  /// **'Use {method} on your phone, send the exact amount, and paste the transaction reference below.'**
  String creditsTopupMethodHint(String method);

  /// No description provided for @creditsTopupSubmittedTitle.
  ///
  /// In en, this message translates to:
  /// **'Top-up Submitted'**
  String get creditsTopupSubmittedTitle;

  /// No description provided for @creditsTopupSubmittedBody.
  ///
  /// In en, this message translates to:
  /// **'Your request is under review. Top-ups are usually approved within 30 minutes.'**
  String get creditsTopupSubmittedBody;

  /// No description provided for @creditsTopupOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get creditsTopupOk;

  /// No description provided for @creditsPaymentMethodKbzpay.
  ///
  /// In en, this message translates to:
  /// **'KBZPay'**
  String get creditsPaymentMethodKbzpay;

  /// No description provided for @creditsPaymentMethodWavemoney.
  ///
  /// In en, this message translates to:
  /// **'Wave Money'**
  String get creditsPaymentMethodWavemoney;

  /// No description provided for @creditsPaymentMethodMpt.
  ///
  /// In en, this message translates to:
  /// **'MPT Money'**
  String get creditsPaymentMethodMpt;

  /// No description provided for @creditsPaymentMethodMytel.
  ///
  /// In en, this message translates to:
  /// **'Mytel Pay'**
  String get creditsPaymentMethodMytel;

  /// No description provided for @creditsPaymentMethodOoredoo.
  ///
  /// In en, this message translates to:
  /// **'Ooredoo Money'**
  String get creditsPaymentMethodOoredoo;

  /// No description provided for @creditsPaymentMethodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash agent'**
  String get creditsPaymentMethodCash;

  /// No description provided for @creditsPaymentMethodAgentDestination.
  ///
  /// In en, this message translates to:
  /// **'See in-app for nearest agent address'**
  String get creditsPaymentMethodAgentDestination;

  /// No description provided for @creditsRatesSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'What can I spend credits on?'**
  String get creditsRatesSectionTitle;

  /// No description provided for @creditsRatesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Pricing isn\'t available right now.'**
  String get creditsRatesEmpty;

  /// No description provided for @creditsRateAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} credits'**
  String creditsRateAmount(int amount);

  /// No description provided for @creditsRateLabelSafeTradingBuyer.
  ///
  /// In en, this message translates to:
  /// **'Safe Trading — buyer fee'**
  String get creditsRateLabelSafeTradingBuyer;

  /// No description provided for @creditsRateLabelSafeTradingSeller.
  ///
  /// In en, this message translates to:
  /// **'Safe Trading — seller fee'**
  String get creditsRateLabelSafeTradingSeller;

  /// No description provided for @creditsRateLabelFeaturedListing.
  ///
  /// In en, this message translates to:
  /// **'Featured listing (7 days)'**
  String get creditsRateLabelFeaturedListing;

  /// No description provided for @creditsRateLabelListingRenewal.
  ///
  /// In en, this message translates to:
  /// **'Listing renewal (30 days)'**
  String get creditsRateLabelListingRenewal;

  /// No description provided for @creditsRateLabelVerifiedSellerBadge.
  ///
  /// In en, this message translates to:
  /// **'Verified Seller badge (monthly)'**
  String get creditsRateLabelVerifiedSellerBadge;

  /// No description provided for @creditsRateLabelUrgentBadge.
  ///
  /// In en, this message translates to:
  /// **'Urgent badge'**
  String get creditsRateLabelUrgentBadge;

  /// No description provided for @creditsEarningSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Earn free credits'**
  String get creditsEarningSectionTitle;

  /// No description provided for @creditsEarningEarnedBadge.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get creditsEarningEarnedBadge;

  /// No description provided for @creditsEarningRewardAmount.
  ///
  /// In en, this message translates to:
  /// **'+{amount}'**
  String creditsEarningRewardAmount(int amount);

  /// No description provided for @creditsEarningRuleSignupBonus.
  ///
  /// In en, this message translates to:
  /// **'Welcome bonus'**
  String get creditsEarningRuleSignupBonus;

  /// No description provided for @creditsEarningRuleSignupBonusDesc.
  ///
  /// In en, this message translates to:
  /// **'Get free credits when you create your account.'**
  String get creditsEarningRuleSignupBonusDesc;

  /// No description provided for @creditsEarningRulePhoneVerified.
  ///
  /// In en, this message translates to:
  /// **'Verify your phone'**
  String get creditsEarningRulePhoneVerified;

  /// No description provided for @creditsEarningRulePhoneVerifiedDesc.
  ///
  /// In en, this message translates to:
  /// **'Confirm your phone number with the OTP we send you.'**
  String get creditsEarningRulePhoneVerifiedDesc;

  /// No description provided for @creditsEarningRuleProfileCompleted.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get creditsEarningRuleProfileCompleted;

  /// No description provided for @creditsEarningRuleProfileCompletedDesc.
  ///
  /// In en, this message translates to:
  /// **'Add your name, photo, city, and state.'**
  String get creditsEarningRuleProfileCompletedDesc;

  /// No description provided for @creditsEarningRuleFirstListing.
  ///
  /// In en, this message translates to:
  /// **'Post your first listing'**
  String get creditsEarningRuleFirstListing;

  /// No description provided for @creditsEarningRuleFirstListingDesc.
  ///
  /// In en, this message translates to:
  /// **'List your first device for sale.'**
  String get creditsEarningRuleFirstListingDesc;

  /// No description provided for @creditsEarningRuleReferral.
  ///
  /// In en, this message translates to:
  /// **'Refer a friend'**
  String get creditsEarningRuleReferral;

  /// No description provided for @creditsEarningRuleReferralDesc.
  ///
  /// In en, this message translates to:
  /// **'Earn credits when a friend you referred completes their first trade.'**
  String get creditsEarningRuleReferralDesc;

  /// No description provided for @creditsEarningRuleDailyLogin.
  ///
  /// In en, this message translates to:
  /// **'Daily login'**
  String get creditsEarningRuleDailyLogin;

  /// No description provided for @creditsEarningRuleDailyLoginDesc.
  ///
  /// In en, this message translates to:
  /// **'Open the app each day to claim a small reward.'**
  String get creditsEarningRuleDailyLoginDesc;

  /// No description provided for @creditsDailyLoginButton.
  ///
  /// In en, this message translates to:
  /// **'Claim today\'s bonus'**
  String get creditsDailyLoginButton;

  /// No description provided for @creditsDailyLoginAlreadyClaimed.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already claimed today\'s bonus.'**
  String get creditsDailyLoginAlreadyClaimed;

  /// No description provided for @creditsDailyLoginAwarded.
  ///
  /// In en, this message translates to:
  /// **'Daily bonus claimed: +{amount} credits.'**
  String creditsDailyLoginAwarded(int amount);

  /// No description provided for @creditsDailyLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not claim daily bonus right now.'**
  String get creditsDailyLoginFailed;

  /// No description provided for @creditsReferralSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Refer friends, earn credits'**
  String get creditsReferralSectionTitle;

  /// No description provided for @creditsReferralYourCode.
  ///
  /// In en, this message translates to:
  /// **'Your referral code'**
  String get creditsReferralYourCode;

  /// No description provided for @creditsReferralCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get creditsReferralCopyCode;

  /// No description provided for @creditsReferralShare.
  ///
  /// In en, this message translates to:
  /// **'Share invite'**
  String get creditsReferralShare;

  /// No description provided for @creditsReferralCopied.
  ///
  /// In en, this message translates to:
  /// **'Referral code copied.'**
  String get creditsReferralCopied;

  /// No description provided for @creditsReferralShareMessage.
  ///
  /// In en, this message translates to:
  /// **'Join Trustfone with my referral code {code} and we both earn free credits!'**
  String creditsReferralShareMessage(String code);

  /// No description provided for @creditsReferralReferredCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No referrals yet} =1{1 friend referred} other{{count} friends referred}}'**
  String creditsReferralReferredCount(int count);

  /// No description provided for @creditsReferralEnterCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Have a referral code?'**
  String get creditsReferralEnterCodeTitle;

  /// No description provided for @creditsReferralEnterCodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add the code your friend gave you. They\'ll earn credits when you verify your phone.'**
  String get creditsReferralEnterCodeSubtitle;

  /// No description provided for @creditsReferralCodeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Referral code'**
  String get creditsReferralCodeFieldLabel;

  /// No description provided for @creditsReferralApply.
  ///
  /// In en, this message translates to:
  /// **'Apply code'**
  String get creditsReferralApply;

  /// No description provided for @creditsReferralApplied.
  ///
  /// In en, this message translates to:
  /// **'Referral code applied.'**
  String get creditsReferralApplied;

  /// No description provided for @creditsReferralAlreadyApplied.
  ///
  /// In en, this message translates to:
  /// **'A referral has already been applied.'**
  String get creditsReferralAlreadyApplied;

  /// No description provided for @creditsReferralInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'That referral code isn\'t valid.'**
  String get creditsReferralInvalidCode;

  /// No description provided for @creditsReferralFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not apply referral code.'**
  String get creditsReferralFailed;

  /// No description provided for @chatRequestSafeTradingCostHint.
  ///
  /// In en, this message translates to:
  /// **'This will charge {amount} credits from your wallet.'**
  String chatRequestSafeTradingCostHint(int amount);

  /// No description provided for @profileWallet.
  ///
  /// In en, this message translates to:
  /// **'My Wallet'**
  String get profileWallet;

  /// No description provided for @profileWalletBalance.
  ///
  /// In en, this message translates to:
  /// **'{balance} credits'**
  String profileWalletBalance(String balance);

  /// No description provided for @profileWalletCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Trustfone Credits'**
  String get profileWalletCardTitle;

  /// No description provided for @profileWalletTagline.
  ///
  /// In en, this message translates to:
  /// **'Spend on Safe Trading & featured listings.'**
  String get profileWalletTagline;

  /// No description provided for @profileWalletLowBalance.
  ///
  /// In en, this message translates to:
  /// **'Low balance — top up to keep using features.'**
  String get profileWalletLowBalance;

  /// No description provided for @profileWalletLastTopUp.
  ///
  /// In en, this message translates to:
  /// **'Last top-up: +{amount} on {date}'**
  String profileWalletLastTopUp(String amount, String date);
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
      <String>['en', 'my'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'my':
      return AppLocalizationsMy();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
