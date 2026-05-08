// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Burmese (`my`).
class AppLocalizationsMy extends AppLocalizations {
  AppLocalizationsMy([String locale = 'my']) : super(locale);

  @override
  String get appTitle => 'Trustfone';

  @override
  String get languageEnglish => 'အင်္ဂလိပ်';

  @override
  String get languageMyanmar => 'မြန်မာ';

  @override
  String get changeLanguage => 'ဘာသာစကား';

  @override
  String get retry => 'ထပ်ကြိုးစားရန်';

  @override
  String get cancel => 'ပယ်ဖျက်';

  @override
  String get delete => 'ဖျက်ရန်';

  @override
  String get back => 'နောက်သို့';

  @override
  String get next => 'ရှေ့သို့';

  @override
  String get submit => 'တင်သွင်းရန်';

  @override
  String get refresh => 'ပြန်လည်ရယူရန်';

  @override
  String get or => 'သို့မဟုတ်';

  @override
  String get authSignIn => 'အကောင့်ဝင်ရန်';

  @override
  String get authSignUp => 'အကောင့်ဖွင့်ရန်';

  @override
  String get authCreateAccount => 'အကောင့်သစ်ဖွင့်ရန်';

  @override
  String get authResetPassword => 'စကားဝှက် ပြန်လည်သတ်မှတ်ရန်';

  @override
  String get authEmail => 'အီးမေးလ်';

  @override
  String get authPassword => 'စကားဝှက်';

  @override
  String get authName => 'အမည်';

  @override
  String get authEmailRequired => 'အီးမေးလ်လိုအပ်သည်';

  @override
  String get authPasswordRequired => 'စကားဝှက်လိုအပ်သည်';

  @override
  String get authNameRequired => 'အမည်လိုအပ်သည်';

  @override
  String get authPasswordMinLength => 'အနည်းဆုံး စာလုံး ၈ လုံး';

  @override
  String get authForgotPassword => 'စကားဝှက် မေ့နေပါသလား။';

  @override
  String get authContinueWithGoogle => 'Google ဖြင့် အကောင့်ဝင်ရန်';

  @override
  String get authContinueWithFacebook => 'Facebook ဖြင့် အကောင့်ဝင်ရန်';

  @override
  String get authNoAccountPrompt => 'အကောင့်မရှိသေးပါသလား။';

  @override
  String get authHasAccountPrompt => 'အကောင့်ရှိပြီးသားလား။';

  @override
  String get authCheckEmailToConfirm =>
      'အကောင့်အတည်ပြုရန် အီးမေးလ်ကိုစစ်ဆေးပါ။';

  @override
  String get authResetInstructions =>
      'သင့်အီးမေးလ်ကို ရိုက်ထည့်ပါ၊ စကားဝှက် ပြန်လည်သတ်မှတ်ရန် လင့်ခ်ပေးပို့ပါမည်။';

  @override
  String get authSendResetLink => 'ပြန်လည်သတ်မှတ်မည့် လင့်ခ်ပေးပို့ရန်';

  @override
  String get authBackToSignIn => 'ဝင်ရောက်ခြင်းသို့ ပြန်သွားရန်';

  @override
  String get authResetLinkSent =>
      'စကားဝှက် ပြန်လည်သတ်မှတ်မည့် အီးမေးလ် ပေးပို့ပြီးပါပြီ။';

  @override
  String get authPhoneNumber => 'ဖုန်းနံပါတ်';

  @override
  String get authPhoneRequired => 'ဖုန်းနံပါတ်လိုအပ်သည်';

  @override
  String get authPhoneInvalid =>
      'နိုင်ငံကုဒ်ပါသော မှန်ကန်သည့် ဖုန်းနံပါတ်ထည့်ပါ (ဥပမာ +959123456789)';

  @override
  String get authSendOtp => 'ကုဒ်ပေးပို့ရန်';

  @override
  String get authOtpCode => 'အတည်ပြုကုဒ်';

  @override
  String get authOtpRequired => 'အတည်ပြုကုဒ် လိုအပ်သည်';

  @override
  String get authOtpInvalid => 'ကုဒ် ၆ လုံးထည့်ပါ';

  @override
  String get authVerify => 'အတည်ပြုရန်';

  @override
  String get authVerifyAndSignIn => 'အတည်ပြုပြီး အကောင့်ဝင်ရန်';

  @override
  String get authVerifyAndCreate => 'အတည်ပြုပြီး အကောင့်ဖွင့်ရန်';

  @override
  String get authResendOtp => 'ကုဒ်ပြန်ပို့ရန်';

  @override
  String authResendOtpIn(int seconds) {
    return 'ကုဒ်ပြန်ပို့ရန် $seconds စက္ကန့်';
  }

  @override
  String get authChangePhone => 'ဖုန်းနံပါတ် ပြောင်းရန်';

  @override
  String authOtpSentTo(String phone) {
    return '$phone သို့ ၆ လုံးကုဒ် ပေးပို့ပြီးပါပြီ';
  }

  @override
  String get authPhoneSignInTitle => 'ဖုန်းနံပါတ်ဖြင့် အကောင့်ဝင်ရန်';

  @override
  String get authPhoneSignUpTitle => 'အကောင့်ဖွင့်ရန်';

  @override
  String get authMoreOptions => 'နောက်ထပ် ဝင်ရောက်နည်းများ';

  @override
  String get authUseEmailInstead => 'အီးမေးလ်ဖြင့်အစား';

  @override
  String get authUsePhoneInstead => 'ဖုန်းနံပါတ်ဖြင့်အစား';

  @override
  String get authContinueWithEmail => 'အီးမေးလ်ဖြင့် အကောင့်ဝင်ရန်';

  @override
  String get authEmailSignInTitle => 'အီးမေးလ်ဖြင့် အကောင့်ဝင်ရန်';

  @override
  String get authEmailSignUpTitle => 'အီးမေးလ်ဖြင့် အကောင့်ဖွင့်ရန်';

  @override
  String get authPromptTitle => 'ဆက်လုပ်ဆောင်ရန် အကောင့်ဝင်ပါ';

  @override
  String get authPromptLater => 'နောက်မှ';

  @override
  String get authPromptToContact => 'ရောင်းသူနှင့် စကားပြောရန် အကောင့်ဝင်ပါ။';

  @override
  String get authPromptToFavorite =>
      'နှစ်သက်ရာ ဖုန်းများကို သိမ်းရန် အကောင့်ဝင်ပါ။';

  @override
  String get authPromptToSell => 'ဖုန်းကို ရောင်းရန် အကောင့်ဝင်ပါ။';

  @override
  String get authPromptToMessage =>
      'သင့်စကားပြောခန်းများ ကြည့်ရန် အကောင့်ဝင်ပါ။';

  @override
  String get authPromptToProfile =>
      'ပရိုဖိုင်ကို ကြည့်ပြီး ပြင်ဆင်ရန် အကောင့်ဝင်ပါ။';

  @override
  String get authPromptToSaved =>
      'သိမ်းထားသော ဖုန်းများ ကြည့်ရန် အကောင့်ဝင်ပါ။';

  @override
  String get authPromptToMyListings =>
      'သင့်အရောင်းစာရင်းများ ကြည့်ရန် အကောင့်ဝင်ပါ။';

  @override
  String get feedTitle => 'ဈေးကွက်';

  @override
  String get feedSell => 'ရောင်းမည်';

  @override
  String get feedMyListingsTooltip => 'ကျွန်ုပ်၏ အရောင်းစာရင်း';

  @override
  String get feedEmpty => 'ဖုန်းစာရင်း မရှိသေးပါ။';

  @override
  String get deviceDetailTitle => 'ဖုန်းအသေးစိတ်';

  @override
  String get deviceDescription => 'ဖော်ပြချက်';

  @override
  String get deviceNoDescription => 'ဖော်ပြချက် မရှိပါ။';

  @override
  String get deviceSpecifications => 'အသေးစိတ်အချက်အလက်များ';

  @override
  String get deviceNoSpecs => 'အသေးစိတ်အချက်အလက် မပါရှိပါ။';

  @override
  String get deviceFeatures => 'အင်္ဂါရပ်များ';

  @override
  String get deviceWarrantyAndCertificate => 'အာမခံနှင့် အတည်ပြုလက်မှတ်';

  @override
  String get deviceWarranty => 'အာမခံ';

  @override
  String get deviceStoreWarranty => 'ဆိုင်အာမခံ';

  @override
  String get deviceCertificate => 'အတည်ပြုလက်မှတ်';

  @override
  String get deviceCertificateAvailable => 'ရှိသည်';

  @override
  String get deviceCertificateNone => 'မရှိပါ';

  @override
  String get deviceContactSeller => 'ရောင်းသူကို ဆက်သွယ်ရန်';

  @override
  String get deviceSoldOutBadge => 'ရောင်းပြီး';

  @override
  String get deviceSoldOutDisabled => 'ရောင်းပြီးပါပြီ';

  @override
  String get deviceOwnListing => 'ဤသည်မှာ သင်၏ကိုယ်ပိုင်စာရင်းဖြစ်သည်။';

  @override
  String deviceListedOn(String date) {
    return '$date တွင် စာရင်းသွင်းခဲ့သည်';
  }

  @override
  String deviceStoreWarrantyMonths(int months) {
    return '$months လ';
  }

  @override
  String get warrantyNone => 'မရှိပါ';

  @override
  String get warranty1Month => '၁ လ';

  @override
  String get warranty3Months => '၃ လ';

  @override
  String get warranty6Months => '၆ လ';

  @override
  String get warranty12Months => '၁၂ လ';

  @override
  String get specRam => 'RAM';

  @override
  String get specStorage => 'သိုလှောင်မှု';

  @override
  String get specProcessor => 'ပရိုဆက်ဆာ';

  @override
  String get specDisplay => 'မျက်နှာပြင်';

  @override
  String get specCamera => 'ကင်မရာ';

  @override
  String get specBattery => 'ဘက်ထရီ';

  @override
  String get specRamHint => 'ဥပမာ 8GB';

  @override
  String get specStorageHint => 'ဥပမာ 256GB';

  @override
  String get specProcessorHint => 'ဥပမာ Snapdragon 8 Gen 2';

  @override
  String get specDisplayHint => 'ဥပမာ 6.7\" AMOLED 120Hz';

  @override
  String get specCameraHint => 'ဥပမာ 108MP + 12MP';

  @override
  String get specBatteryHint => 'ဥပမာ 5000mAh';

  @override
  String get createTitle => 'ဖုန်းစာရင်းသွင်းရန်';

  @override
  String get createStepBasics => 'အခြေခံအချက်များ';

  @override
  String get createStepSpecs => 'အသေးစိတ်အချက်အလက်များ';

  @override
  String get createStepPricing => 'ဈေးနှုန်းနှင့် အာမခံ';

  @override
  String get createStepImages => 'ပုံများ';

  @override
  String get createFieldTitle => 'ခေါင်းစဉ် *';

  @override
  String get createFieldBrand => 'အမှတ်တံဆိပ်';

  @override
  String get createFieldModel => 'မော်ဒယ်';

  @override
  String get createFieldYear => 'နှစ်';

  @override
  String get createFieldCategory => 'အမျိုးအစား';

  @override
  String get createFieldCondition => 'အခြေအနေ';

  @override
  String get createFieldCountry => 'နိုင်ငံ *';

  @override
  String get createFieldState => 'ပြည်နယ် / တိုင်း *';

  @override
  String get createFieldCity => 'မြို့ / မြို့နယ် *';

  @override
  String get createValidationLocationRequired =>
      'နိုင်ငံ၊ ပြည်နယ်နှင့် မြို့ ရွေးချယ်ပါ။';

  @override
  String get createFieldDescription => 'ဖော်ပြချက်';

  @override
  String get createFieldPrice => 'ဈေးနှုန်း *';

  @override
  String get createFieldWarranty => 'အာမခံ';

  @override
  String get createFieldStoreWarrantyMonths => 'ဆိုင်အာမခံ (လ)';

  @override
  String get createHasCertificate => 'အတည်ပြုလက်မှတ် / ပြေစာ ရှိသည်';

  @override
  String get createImagesHint =>
      'ပုံ ၁၀ ပုံအထိ ထည့်နိုင်ပါသည်။ ပထမပုံသည် မျက်နှာဖုံးပုံအဖြစ် ပေါ်မည်။';

  @override
  String get createImageCover => 'မျက်နှာဖုံး';

  @override
  String get createPickCamera => 'ကင်မရာ';

  @override
  String get createPickGallery => 'ဓာတ်ပုံပြခန်း';

  @override
  String get createValidationTitleRequired => 'ခေါင်းစဉ် လိုအပ်သည်';

  @override
  String get createValidationYearInvalid => 'မှန်ကန်သော နှစ်ကို ရိုက်ထည့်ပါ';

  @override
  String get createValidationPriceRequired => 'ဈေးနှုန်း လိုအပ်သည်';

  @override
  String get createValidationPriceInvalid =>
      'မှန်ကန်သော ဈေးနှုန်းကို ရိုက်ထည့်ပါ';

  @override
  String get createValidationNumberInvalid =>
      'မှန်ကန်သော ကိန်းဂဏန်းကို ရိုက်ထည့်ပါ';

  @override
  String get createValidationImageRequired => 'အနည်းဆုံး ပုံ တစ်ပုံ ထည့်ပါ။';

  @override
  String get createSignInRequired => 'စာရင်းသွင်းရန် အကောင့်ဝင်ရန် လိုအပ်သည်။';

  @override
  String get createSubmitted => 'စာရင်းကို စစ်ဆေးရန် တင်သွင်းပြီးပါပြီ။';

  @override
  String get myDevicesTitle => 'ကျွန်ုပ်၏ အရောင်းစာရင်း';

  @override
  String get myDevicesNewListing => 'စာရင်းသစ်';

  @override
  String get myDevicesEmpty => 'အရောင်းစာရင်း မရှိသေးပါ။';

  @override
  String get myDevicesListDevice => 'ဖုန်းစာရင်းသွင်းရန်';

  @override
  String get myDevicesSignInPrompt => 'အရောင်းစာရင်းကြည့်ရန် အကောင့်ဝင်ပါ။';

  @override
  String get myDevicesMarkSold => 'ရောင်းပြီး';

  @override
  String get myDevicesEdit => 'ပြင်မည်';

  @override
  String get myDevicesViewManage => 'စီမံရန်';

  @override
  String get myDevicesViewPreview => 'ဝယ်သူမြင်ကွင်း';

  @override
  String get editTitle => 'စာရင်းပြင်ဆင်ရန်';

  @override
  String get editSave => 'ပြောင်းလဲချက်များ သိမ်းမည်';

  @override
  String get editSaved => 'စာရင်းကို ပြင်ဆင်ပြီးပါပြီ။';

  @override
  String get myDevicesDeleteTitle => 'စာရင်းကို ဖျက်မလား။';

  @override
  String get myDevicesDeleteConfirm => 'ပြန်လည်ပြင်ဆင်၍ မရပါ။';

  @override
  String get myDevicesSectionActive => 'လက်ရှိရောင်းနေသော';

  @override
  String get myDevicesSectionPending => 'စစ်ဆေးဆဲ';

  @override
  String get myDevicesSectionSold => 'ရောင်းပြီး';

  @override
  String get myDevicesSectionRejected => 'ငြင်းပယ်ခံရသော';

  @override
  String get statusActive => 'လက်ရှိရောင်း';

  @override
  String get statusPending => 'စောင့်ဆိုင်း';

  @override
  String get statusSold => 'ရောင်းပြီး';

  @override
  String get statusRejected => 'ငြင်းပယ်';

  @override
  String get chatTitle => 'စကားပြောခန်း';

  @override
  String get chatSafeTradingActive => 'ဘေးကင်းသောအရောင်းအဝယ် လုပ်ဆောင်နေသည်';

  @override
  String get chatMessageHint => 'စာရိုက်ရန်…';

  @override
  String get chatSend => 'ပို့မည်';

  @override
  String get chatEmpty => 'စာမရှိသေးပါ။ နှုတ်ဆက်လိုက်ပါ!';

  @override
  String get chatYou => 'သင်';

  @override
  String get chatRoleBuyer => 'ဝယ်သူ';

  @override
  String get chatRoleSeller => 'ရောင်းသူ';

  @override
  String get chatRoleAdmin => 'အက်ဒ်မင်';

  @override
  String get chatContactInfoBlocked =>
      'ဆက်သွယ်ရန် အချက်အလက်များ မျှဝေခြင်း ခွင့်မပြုပါ။';

  @override
  String get chatMessageEmpty => 'စာ အလွတ် မထားရပါ။';

  @override
  String get chatRequestSafeTrading => 'ဘေးကင်းသောအရောင်းအဝယ် တောင်းဆိုမည်';

  @override
  String get chatRequestSafeTradingSubtitle =>
      'ငွေပေးချေမှုနှင့် ပစ္စည်းပို့ဆောင်မှုကို အက်ဒ်မင်မှ ကြီးကြပ်ပေးပါမည်။';

  @override
  String get chatRequestSafeTradingConfirmTitle =>
      'ဘေးကင်းသောအရောင်းအဝယ် တောင်းဆိုမည်လား?';

  @override
  String get chatRequestSafeTradingConfirmBody =>
      'အက်ဒ်မင်တစ်ဦး ဤစကားပြောခန်းထဲ ဝင်လာပြီး ငွေပေးချေမှုနှင့် ပစ္စည်းပို့ဆောင်မှုကို စစ်ဆေးပေးပါမည်။ ဆက်လက်လုပ်ဆောင်မည်လား?';

  @override
  String get chatRequestSafeTradingConfirmAction => 'တောင်းဆိုမည်';

  @override
  String get chatRequestSafeTradingSuccess =>
      'ဘေးကင်းသောအရောင်းအဝယ် တောင်းဆိုမှု ပို့ပြီးပါပြီ။ အက်ဒ်မင်မှ မကြာမီ စစ်ဆေးပေးပါမည်။';

  @override
  String get chatRequestSafeTradingAlreadyRequested =>
      'ဤစကားပြောခန်းအတွက် ဘေးကင်းသောအရောင်းအဝယ် တောင်းဆိုမှု ရှိပြီးသားဖြစ်ပါသည်။';

  @override
  String get chatLearnMore => 'ပိုမိုလေ့လာရန်';

  @override
  String get chatSafeTradingLearnMoreTitle => 'ဘေးကင်းသောအရောင်းအဝယ်အကြောင်း';

  @override
  String get chatSafeTradingLearnMoreBody =>
      'ဘေးကင်းသောအရောင်းအဝယ်က အရောင်းအဝယ်ကို ကြီးကြပ်ရန် အက်ဒ်မင်တစ်ဦးကို ဤစကားပြောခန်းထဲသို့ ထည့်သွင်းပေးပါသည်။ အက်ဒ်မင်က ဝယ်သူ၏ ငွေပေးချေမှုကို စစ်ဆေးပြီး၊ ပစ္စည်းပို့ဆောင်မှုကို အတည်ပြုကာ၊ ဝယ်သူနှင့်ရောင်းသူ နှစ်ဦးစလုံး အတည်ပြုပြီးမှသာ ငွေကို ရောင်းသူသို့ ပေးအပ်ပါသည်။ ဤနည်းဖြင့် ဝယ်သူများကို လိမ်လည်မှုမှ ကာကွယ်ပြီး ရောင်းသူများကိုလည်း စိတ်ချရစေပါသည်။';

  @override
  String get safeTradingStatusPending => 'စစ်ဆေးနေဆဲ';

  @override
  String get safeTradingStatusPendingDesc =>
      'သင့်တောင်းဆိုမှုကို အက်ဒ်မင်မှ စစ်ဆေးပေးရန် စောင့်ဆိုင်းနေပါသည်။';

  @override
  String get safeTradingStatusAccepted => 'အက်ဒ်မင်မှ လက်ခံပြီး';

  @override
  String get safeTradingStatusAcceptedDesc =>
      'အရောင်းအဝယ်ကို ကူညီပေးရန် အက်ဒ်မင်တစ်ဦး ဤစကားပြောခန်းထဲသို့ ဝင်လာပါပြီ။';

  @override
  String get safeTradingStatusPaymentVerified => 'ငွေပေးချေမှု အတည်ပြုပြီး';

  @override
  String get safeTradingStatusPaymentVerifiedDesc =>
      'ဝယ်သူ၏ ငွေပေးချေမှုကို လက်ခံ၍ အတည်ပြုပြီးပါပြီ။';

  @override
  String get safeTradingStatusDeliveryVerified =>
      'ပစ္စည်းပို့ဆောင်မှု အတည်ပြုပြီး';

  @override
  String get safeTradingStatusDeliveryVerifiedDesc =>
      'ပစ္စည်းကို ပို့ဆောင်ပြီး အတည်ပြုပြီးဖြစ်ပါသည်။';

  @override
  String get safeTradingStatusCompleted => 'ပြီးစီးပါပြီ';

  @override
  String get safeTradingStatusCompletedDesc =>
      'အရောင်းအဝယ် အောင်မြင်စွာ ပြီးစီးပါပြီ။ ငွေကို ရောင်းသူသို့ ပေးအပ်ပြီးပါပြီ။';

  @override
  String get safeTradingStatusRejected => 'ငြင်းပယ်ခံရသည်';

  @override
  String get safeTradingStatusRejectedDesc =>
      'ဘေးကင်းသောအရောင်းအဝယ် တောင်းဆိုမှု ငြင်းပယ်ခံရပါသည်။';

  @override
  String get safeTradingStatusDisputed => 'အငြင်းပွားနေသည်';

  @override
  String get safeTradingStatusDisputedDesc =>
      'ဤအရောင်းအဝယ်အပေါ် အငြင်းပွားမှု တင်ပြထားပါသည်။';

  @override
  String get chatQuickReplyGreeting => 'မင်္ဂလာပါ';

  @override
  String get chatQuickReplyStillAvailable => 'ဒီပစ္စည်းလေးရှိသေးလား';

  @override
  String get chatViewDevice => 'ပစ္စည်းအသေးစိတ် ကြည့်ရန်';

  @override
  String get profileTitle => 'ပရိုဖိုင်';

  @override
  String get profileMyAccount => 'ကျွန်ုပ်၏ အကောင့်';

  @override
  String get profileViewProfile => 'ပရိုဖိုင်ကြည့်ရန်';

  @override
  String get profileEditProfile => 'ပရိုဖိုင် ပြင်ရန်';

  @override
  String get profileSettings => 'ဆက်တင်များ';

  @override
  String get profileSelling => 'ရောင်းနေသော';

  @override
  String get profileBuying => 'ဝယ်ယူမှု';

  @override
  String get profileMyListings => 'ကျွန်ုပ်၏ အရောင်းစာရင်း';

  @override
  String get profileMyLikes => 'သိမ်းထားသော';

  @override
  String get profileNotVerified => 'အတည်မပြုရသေး';

  @override
  String get profileVerified => 'အတည်ပြုပြီး';

  @override
  String get profileNoRatingsShort => '၀.၀ (သုံးသပ်ချက် ၀ ခု)';

  @override
  String profileListingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ဖုန်းစာရင်း $count ခု',
    );
    return '$_temp0';
  }

  @override
  String profileLikesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'သိမ်းထား $count ခု',
    );
    return '$_temp0';
  }

  @override
  String get profileGuestTitle => 'အကောင့်ဝင်ပါ';

  @override
  String get profileGuestSubtitle =>
      'သိမ်းရန်၊ ရောင်းသူနှင့် စကားပြောရန်၊ နှင့် ကိုယ်ပိုင်ဖုန်း ရောင်းရန်။';

  @override
  String get profileSectionPreferences => 'စိတ်ကြိုက်သတ်မှတ်ချက်များ';

  @override
  String get profileSectionAccount => 'အကောင့်';

  @override
  String get settingsChatSounds => 'Chat အသံ';

  @override
  String get settingsChatSoundsSubtitle =>
      'မက်ဆေ့ပို့/လက်ခံချိန်တွင် အသံပြုသည်';

  @override
  String get feedSignInBannerTitle => 'Trustfone အကောင့်ပြုလုပ်ပါ';

  @override
  String get feedSignInBannerSubtitle =>
      'ဖုန်းများကို သိမ်းဆည်း၊ ရောင်းသူများနှင့် စကားပြော၊ ကိုယ်တိုင်လည်း ရောင်းနိုင်သည်။';

  @override
  String get feedSafeTradingBannerTitle => 'လုံခြုံစိတ်ချစွာ အရောင်းအဝယ်လုပ်ပါ';

  @override
  String get feedSafeTradingBannerSubtitle =>
      'ကျွန်ုပ်တို့၏ စစ်ဆေးပြီး Escrow ဝန်ဆောင်မှုက နှစ်ဖက်စလုံး အတည်ပြုပြီးမှသာ ငွေနှင့် ဖုန်းကို လွှဲပြောင်းပေးပါသည်။';

  @override
  String get feedSafeTradingBannerCta => 'ပိုမိုသိရှိရန်';

  @override
  String get welcomeTitle => 'Trustfone မှ ကြိုဆိုပါသည်';

  @override
  String get welcomeSubtitle => 'လက်ကျန်ဖုန်းများကို စိတ်ချစွာ ရောင်း၀ယ်ပါ။';

  @override
  String get welcomeSlide2Title => 'လုံခြုံစိတ်ချစွာ အရောင်းအဝယ်လုပ်ပါ';

  @override
  String get welcomeSlide2Subtitle =>
      'ကျွန်ုပ်တို့၏ Escrow ဝန်ဆောင်မှုက ငွေပေးချေမှုနှင့် ပစ္စည်းပေးပို့မှု နှစ်ခုလုံးကို ကာကွယ်ပေးသည်။';

  @override
  String get welcomeSlide3Title => 'လုံခြုံစွာ စကားပြောပါ';

  @override
  String get welcomeSlide3Subtitle =>
      'အက်ပ်ထဲမှာပင် ဝယ်သူ/ရောင်းသူနှင့် စကားပြောပါ။ ဆက်သွယ်ရေးအချက်အလက်များကို စစ်ထုတ်၍ သင့်ကို ကာကွယ်ပေးသည်။';

  @override
  String get welcomeSlide4Title => 'သင့်နှစ်သက်ရာ ဖုန်းကို ရှာပါ';

  @override
  String get welcomeSlide4Subtitle =>
      'စစ်ဆေးပြီးသော စာရင်းများကို ကြည့်၊ စပက်ခ်များ နှိုင်းယှဉ်ပြီး ရောင်းသူနှင့် တိုက်ရိုက် ဆက်သွယ်နိုင်သည်။';

  @override
  String get welcomeContinueAsGuest => 'ဧည့်သည်အဖြစ် အသုံးပြုမည်';

  @override
  String get welcomeTermsAgreement => 'ဆက်လက်လုပ်ဆောင်ခြင်းဖြင့် သင်သည်';

  @override
  String get welcomeTermsLink => 'ဝန်ဆောင်မှု စည်းကမ်းချက်များ';

  @override
  String get welcomePrivacyLink => 'ကိုယ်ရေးကိုယ်တာ မူဝါဒ';

  @override
  String get welcomeAnd => 'နှင့်';

  @override
  String get phoneVerifyTitle => 'ဖုန်းနံပါတ် အတည်ပြုပါ';

  @override
  String get phoneVerifyReasonSell =>
      'ဖုန်းစာရင်း မတင်မီ သင့်ဖုန်းနံပါတ်ကို အတည်ပြုပါ။ ဝယ်သူများ ဆက်သွယ်နိုင်ပြီး ဈေးကွက်ကို ပိုလုံခြုံစေသည်။';

  @override
  String get phoneVerifyReasonContact =>
      'ရောင်းသူနှင့် မဆက်သွယ်မီ သင့်ဖုန်းနံပါတ်ကို အတည်ပြုပါ။ စစ်မှန်သောဝယ်သူဖြစ်ကြောင်း ပြသပေးပါသည်။';

  @override
  String get phoneVerifyDone => 'ဖုန်းနံပါတ် အတည်ပြုပြီးပါပြီ။';

  @override
  String get phoneVerifyChange => 'ဖုန်းနံပါတ် အခြားတစ်ခု သုံးမည်';

  @override
  String get profileCity => 'မြို့';

  @override
  String get profileState => 'ပြည်နယ် / တိုင်း';

  @override
  String get profileCountry => 'နိုင်ငံ';

  @override
  String get profilePhone => 'ဖုန်းနံပါတ်';

  @override
  String get profileSave => 'သိမ်းမည်';

  @override
  String get profileSaved => 'ပရိုဖိုင်ကို မွမ်းမံပြီးပါပြီ။';

  @override
  String get profileAvatarUpdate => 'ပုံ ပြောင်းရန်';

  @override
  String get profileUploadingAvatar => 'ပုံ တင်နေသည်…';

  @override
  String get profileNotSignedIn => 'အကောင့်ဝင်မထားပါ။';

  @override
  String get profileLogout => 'အကောင့်ထွက်မည်';

  @override
  String get profileLogoutConfirmTitle => 'အကောင့်ထွက်မလား?';

  @override
  String get profileLogoutConfirmMessage =>
      'အကောင့်ဝင်မည့် စာမျက်နှာ သို့ ပြန်သွားပါမည်။';

  @override
  String get profileLogoutFailed => 'အကောင့်ထွက်၍ မရပါ။ ထပ်မံကြိုးစားကြည့်ပါ။';

  @override
  String get profileTheme => 'အရောင်အသွေးပုံစံ';

  @override
  String get profileThemeSystem => 'စနစ်အလိုက်';

  @override
  String get profileThemeLight => 'အလင်း';

  @override
  String get profileThemeDark => 'အမှောင်';

  @override
  String get profilePrivacyPolicy => 'ကိုယ်ရေးအချက်အလက် မူဝါဒ';

  @override
  String get profileAppVersion => 'အက်ပ်ဗားရှင်း';

  @override
  String get profileGuestSellingPrompt => 'ပစ္စည်းရောင်းရန် အကောင့်ဝင်ပါ။';

  @override
  String get profileGuestBuyingPrompt =>
      'နှစ်သက်သော ပစ္စည်းများကို သိမ်းဆည်းပြီး ဆက်သွယ်ရန် အကောင့်ဝင်ပါ။';

  @override
  String get ratingsTitle => 'အကြံပြုချက်များ';

  @override
  String get ratingsEmpty => 'အကြံပြုချက် မရှိသေးပါ။';

  @override
  String ratingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'သုံးသပ်ချက် $count ခု',
    );
    return '$_temp0';
  }

  @override
  String ratingsMoreCount(int count) {
    return '+ အခြား $count ခု';
  }

  @override
  String get ratingsCommentLabel => 'မှတ်ချက်';

  @override
  String get ratingsCommentHint => 'အရောင်းအဝယ် အတွေ့အကြုံကို မျှဝေပါ…';

  @override
  String get ratingsSubmit => 'အဆင့်သတ်မှတ် တင်သွင်းရန်';

  @override
  String get ratingsSubmitted => 'အကြံပြုချက်အတွက် ကျေးဇူးတင်ပါသည်!';

  @override
  String get ratingsValidationScoreRequired =>
      'ကြယ်ပွင့်ကို နှိပ်၍ အဆင့်သတ်မှတ်ပါ။';

  @override
  String get postTradeRatingTitle => 'အရောင်းအဝယ် အဆင့်သတ်မှတ်ရန်';

  @override
  String get postTradeRatingPrompt => 'အတွေ့အကြုံ မည်သို့ရှိခဲ့သနည်း။';

  @override
  String get searchTitle => 'ရှာဖွေရန်';

  @override
  String get searchHint => 'ဖုန်း၊ တက်ဘလက် ရှာရန်…';

  @override
  String get searchFilters => 'စစ်ထုတ်ချက်များ';

  @override
  String get searchFilterPrice => 'ဈေးနှုန်း';

  @override
  String get searchFilterMinPrice => 'အနည်းဆုံး ဈေးနှုန်း';

  @override
  String get searchFilterMaxPrice => 'အများဆုံး ဈေးနှုန်း';

  @override
  String get searchFilterPriceInvalid =>
      'အနည်းဆုံး ဈေးသည် အများဆုံး ဈေးထက် မကျော်ရပါ။';

  @override
  String get searchFilterLocation => 'တည်နေရာ';

  @override
  String get searchSortLabel => 'အစဉ်လိုက်';

  @override
  String get searchSortNewest => 'အသစ်ဆုံး';

  @override
  String get searchSortPriceAsc => 'ဈေးနည်းမှ များသို့';

  @override
  String get searchSortPriceDesc => 'ဈေးများမှ နည်းသို့';

  @override
  String get searchSortRelevance => 'ဆက်စပ်မှု';

  @override
  String get searchApply => 'အသုံးပြုရန်';

  @override
  String get searchClear => 'ရှင်းလင်း';

  @override
  String get searchEmpty => 'သင့်စစ်ထုတ်ချက်များနှင့် ကိုက်ညီသော ရလဒ်မရှိပါ။';

  @override
  String get searchPrompt =>
      'စာရိုက်ပါ သို့မဟုတ် စစ်ထုတ်ချက်များ အသုံးပြု၍ ရှာဖွေပါ။';

  @override
  String searchActiveFilters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'စစ်ထုတ်ချက် $count ခု',
    );
    return '$_temp0';
  }

  @override
  String get navHome => 'ပင်မ';

  @override
  String get navBrowse => 'ရှာဖွေ';

  @override
  String get navChat => 'စကားပြော';

  @override
  String get navSaved => 'သိမ်းထား';

  @override
  String get navProfile => 'ပရိုဖိုင်';

  @override
  String get chatListTitle => 'စာပို့ခန်း';

  @override
  String get chatListEmpty => 'စကားပြောခန်း မရှိသေးပါ။';

  @override
  String get chatListUnknownUser => 'အမည်မသိ';

  @override
  String get chatListNoMessagesYet => 'စာမရှိသေးပါ။';

  @override
  String get chatListGroupTag => 'အုပ်စု';

  @override
  String get chatListGroupTitle => 'အုပ်စုစကားပြောခန်း';

  @override
  String get savedTitle => 'သိမ်းထားသော';

  @override
  String get savedEmpty => 'သိမ်းထားသော ပစ္စည်း မရှိသေးပါ။';

  @override
  String get savedEmptyHint =>
      'ဖုန်းစာရင်းရှိ နှလုံးပုံကို နှိပ်၍ သိမ်းဆည်းနိုင်ပါသည်။';

  @override
  String get savedToggleAdded => 'နှစ်သက်ရာထဲ ထည့်ပြီးပါပြီ။';

  @override
  String get savedToggleRemoved => 'နှစ်သက်ရာထဲမှ ဖယ်ရှားပြီးပါပြီ။';

  @override
  String get savedToggleFailed =>
      'သိမ်းဆည်းမှု ပြောင်းလဲမရပါ။ ထပ်မံကြိုးစားပါ။';

  @override
  String get sellerProfileTitle => 'ရောင်းသူ';

  @override
  String get sellerProfileListings => 'ရောင်းနေသော ပစ္စည်းများ';

  @override
  String get sellerProfileNoListings =>
      'ဤရောင်းသူတွင် လက်ရှိရောင်းနေသော ပစ္စည်း မရှိသေးပါ။';

  @override
  String get sellerSeeProfile => 'ပရိုဖိုင်ကြည့်ရန်';

  @override
  String get feedFeaturedTitle => 'ထူးခြားသော ဖုန်းများ';

  @override
  String get feedFeaturedSubtitle => 'ရွေးချယ်ထားသော ဖုန်းစာရင်းများ။';

  @override
  String get feedFeaturedEmpty => 'ထူးခြားသော ဖုန်း မရှိသေးပါ။';

  @override
  String currencyUnit(String price) {
    return '$price ကျပ်';
  }

  @override
  String get feedSaveTooltip => 'သိမ်းမည်';

  @override
  String get feedUnsaveTooltip => 'ဖျက်မည်';

  @override
  String get feedCertifiedBadge => 'စစ်ဆေးပြီး';

  @override
  String feedWarrantyBadge(String duration) {
    return 'အာမခံ $duration';
  }

  @override
  String get feedTimeJustNow => 'ယခုလေးတင်';

  @override
  String feedTimeMinutesAgo(int count) {
    return '$count မိနစ်က';
  }

  @override
  String feedTimeHoursAgo(int count) {
    return '$count နာရီက';
  }

  @override
  String feedTimeDaysAgo(int count) {
    return '$count ရက်က';
  }

  @override
  String feedTimeWeeksAgo(int count) {
    return '$count ပတ်က';
  }

  @override
  String feedTimeMonthsAgo(int count) {
    return '$count လက';
  }

  @override
  String feedTimeYearsAgo(int count) {
    return '$count နှစ်က';
  }

  @override
  String get compareTitle => 'နှိုင်းယှဉ်မည်';

  @override
  String get compareActionCompare => 'နှိုင်းယှဉ်မည်';

  @override
  String get compareSelectMore => 'နောက်တစ်ခုထပ်ရွေးပါ';

  @override
  String get compareClearAll => 'ရှင်းမည်';

  @override
  String get compareAddTooltip => 'နှိုင်းယှဉ်ရန် ထည့်မည်';

  @override
  String get compareRemoveTooltip => 'နှိုင်းယှဉ်ရန်မှ ဖယ်ရှားမည်';

  @override
  String get compareEmpty => 'နှိုင်းယှဉ်ရန် ဖုန်း မရှိသေးပါ။';

  @override
  String get compareNeedsTwo => 'နောက်ထပ် ဖုန်းတစ်လုံးထည့်ပါ။';

  @override
  String get compareEmptyHint => 'ဖုန်းနှစ်လုံးကို ဘေးချင်းနှိုင်းယှဉ်ကြည့်ပါ။';

  @override
  String get compareEmptySlot => 'ဖုန်းရွေးပါ';

  @override
  String get compareSnackAdded => 'နှိုင်းယှဉ်ရန် ထည့်ပြီးပါပြီ။';

  @override
  String get compareSnackRemoved => 'နှိုင်းယှဉ်ရန်မှ ဖယ်ရှားပြီးပါပြီ။';

  @override
  String get compareSnackFull =>
      'နှိုင်းယှဉ်ရန် ဖုန်း နှစ်လုံးအထိသာ ထည့်နိုင်ပါသည်။';

  @override
  String get comparePrice => 'စျေးနှုန်း';

  @override
  String get compareBrand => 'အမှတ်တံဆိပ်';

  @override
  String get compareModel => 'မော်ဒယ်';

  @override
  String get compareYear => 'ထုတ်လုပ်သည့်ခုနှစ်';

  @override
  String get compareCondition => 'အခြေအနေ';

  @override
  String get compareCategory => 'အမျိုးအစား';

  @override
  String get compareValueUnknown => '—';

  @override
  String get creditsWalletTitle => 'ကျွန်ုပ်၏ ပိုက်ဆံအိတ်';

  @override
  String get creditsBalanceLabel => 'သင်၏ လက်ကျန်';

  @override
  String get creditsUnit => 'ကရက်ဒစ်';

  @override
  String get creditsBuyCredits => 'ကရက်ဒစ် ဝယ်ယူမည်';

  @override
  String get creditsTransactionHistory => 'လုပ်ဆောင်ချက် မှတ်တမ်း';

  @override
  String get creditsNoTransactions => 'လုပ်ဆောင်ချက် မရှိသေးပါ။';

  @override
  String creditsLoadTransactionsError(String error) {
    return 'လုပ်ဆောင်ချက်များ ဖော်ပြ၍ မရပါ: $error';
  }

  @override
  String creditsBalanceAfter(int balance) {
    return 'လက်ကျန် $balance';
  }

  @override
  String get creditsBuyTitle => 'ကရက်ဒစ် ဝယ်ယူမည်';

  @override
  String get creditsNoPackages => 'လောလောဆယ် package များ မရှိသေးပါ။';

  @override
  String creditsLoadPackagesError(String error) {
    return 'Package များ ဖော်ပြ၍ မရပါ: $error';
  }

  @override
  String creditsPackageCredits(String credits) {
    return '$credits ကရက်ဒစ်';
  }

  @override
  String creditsPackageBonus(int bonus) {
    return '+$bonus ဘောနပ်စ်';
  }

  @override
  String creditsPriceMmk(String amount) {
    return '$amount ကျပ်';
  }

  @override
  String get creditsPriceCurrency => 'ကျပ်';

  @override
  String get creditsTopupTitle => 'ငွေဖြည့်မည်';

  @override
  String get creditsTopupPackageNotFound => 'Package မတွေ့ပါ။';

  @override
  String get creditsTopupChooseMethod => 'ငွေပေးချေမှုနည်းလမ်း ရွေးပါ';

  @override
  String get creditsTopupRefLabel => 'ငွေလွှဲ Reference နံပါတ်';

  @override
  String get creditsTopupRefLabelOptional =>
      'ငွေလွှဲ Reference နံပါတ် (ထည့်ရန်မလိုပါ)';

  @override
  String get creditsTopupRefHelper =>
      'သင်၏ KBZPay / Wave Money ပြေစာမှ — အက်ဒမင်က သင်၏ငွေပေးချေမှုကို စစ်ဆေးရန် အသုံးပြုသည်။';

  @override
  String get creditsTopupRefRequired => 'ငွေလွှဲ reference ထည့်ပါ။';

  @override
  String get creditsTopupScreenshotLabel => 'ငွေပေးချေမှု Screenshot တင်မည်';

  @override
  String get creditsTopupScreenshotSelected => 'Screenshot ပူးတွဲပြီး';

  @override
  String get creditsTopupScreenshotHelper =>
      'သင်၏ KBZPay / Wave Money ငွေပေးချေမှု screenshot ကို တင်ရန် နှိပ်ပါ။';

  @override
  String get creditsTopupScreenshotRequired =>
      'ငွေပေးချေမှု screenshot တင်ပေးပါ။';

  @override
  String get creditsTopupScreenshotRemove => 'Screenshot ဖယ်ရှားမည်';

  @override
  String get creditsTopupScreenshotPickGallery => 'Gallery မှ ရွေးမည်';

  @override
  String get creditsTopupScreenshotPickCamera => 'ဓာတ်ပုံရိုက်မည်';

  @override
  String get creditsTopupNotSignedIn => 'ငွေဖြည့်တောင်းဆိုရန် အကောင့်ဝင်ပါ။';

  @override
  String get creditsTopupShowQr => 'QR ကုဒ် ကြည့်မည်';

  @override
  String creditsTopupQrDialogTitle(String method) {
    return '$method QR';
  }

  @override
  String get creditsTopupQrHint =>
      'ငွေပေးချေမှုအတွက် သင်၏ payment app ဖြင့် QR ကုဒ်ကို scan လုပ်ပါ။';

  @override
  String get creditsTopupQrMissing =>
      'QR ပုံ မရရှိသေးပါ။ အထက်ပါ ဖုန်းနံပါတ်ကို အသုံးပြုပါ။';

  @override
  String get creditsTopupSubmit => 'ငွေဖြည့်တောင်းဆိုမှု တင်ပြမည်';

  @override
  String get creditsTopupDisclaimer =>
      'သင်အသုံးပြုခဲ့သော app (ဥပမာ KBZPay) တွင် ငွေပေးချေမှုကို အက်ဒမင်က အတည်ပြုပြီးမှသာ ကရက်ဒစ်များ ပိုက်ဆံအိတ်ထဲသို့ ထည့်ပေးမည်ဖြစ်သည်။';

  @override
  String creditsTopupSummaryCreditsWithBonus(String credits, int bonus) {
    return '$credits ကရက်ဒစ် (+$bonus ဘောနပ်စ် ပါဝင်)';
  }

  @override
  String creditsTopupSummaryCredits(String credits) {
    return '$credits ကရက်ဒစ်';
  }

  @override
  String creditsTopupPayInstruction(String amount) {
    return '$amount ကျပ်ကို လွှဲပါ';
  }

  @override
  String get creditsTopupCopyTooltip => 'ကူးယူမည်';

  @override
  String get creditsTopupCopiedSnack => 'ကူးယူပြီး';

  @override
  String creditsTopupMethodHint(String method) {
    return 'သင့်ဖုန်းမှ $method ဖြင့် ပမာဏအတိအကျ လွှဲပြီးနောက် ငွေလွှဲ reference ကို အောက်တွင် ထည့်ပါ။';
  }

  @override
  String get creditsTopupSubmittedTitle => 'ငွေဖြည့်တောင်းဆိုမှု တင်ပြပြီး';

  @override
  String get creditsTopupSubmittedBody =>
      'သင်၏ တောင်းဆိုမှုကို စစ်ဆေးနေပါသည်။ ပုံမှန်အားဖြင့် ၁၀ မိနစ် အတွင်း အတည်ပြုပေးပါသည်။';

  @override
  String get creditsTopupOk => 'ဟုတ်ကဲ့';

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
  String get creditsPaymentMethodCash => 'ငွေသား Agent';

  @override
  String get creditsPaymentMethodAgentDestination =>
      'အနီးဆုံး agent လိပ်စာအတွက် App ထဲတွင် ကြည့်ပါ';

  @override
  String get creditsRatesSectionTitle => 'ကရက်ဒစ်ကို ဘာတွေ၌ သုံးနိုင်လဲ?';

  @override
  String get creditsRatesEmpty => 'ဈေးနှုန်းစာရင်း ယခု မရရှိပါ။';

  @override
  String creditsRateAmount(int amount) {
    return '$amount ကရက်ဒစ်';
  }

  @override
  String get creditsRateLabelSafeTradingBuyer =>
      'Safe Trading — ဝယ်သူ အခကြေးငွေ';

  @override
  String get creditsRateLabelSafeTradingSeller =>
      'Safe Trading — ရောင်းသူ အခကြေးငွေ';

  @override
  String get creditsRateLabelFeaturedListing => 'ထူးခြားစာရင်း (၇ ရက်)';

  @override
  String get creditsRateLabelListingRenewal => 'စာရင်း သက်တမ်းတိုး (၃၀ ရက်)';

  @override
  String get creditsRateLabelVerifiedSellerBadge =>
      'Verified Seller badge (လစဉ်)';

  @override
  String get creditsRateLabelUrgentBadge => 'Urgent badge';

  @override
  String get creditsEarningSectionTitle => 'ကရက်ဒစ် အခမဲ့ ရယူရန်';

  @override
  String get creditsEarningEarnedBadge => 'ရရှိပြီး';

  @override
  String creditsEarningRewardAmount(int amount) {
    return '+$amount';
  }

  @override
  String get creditsEarningRuleSignupBonus => 'ကြိုဆိုသော လက်ဆောင်';

  @override
  String get creditsEarningRuleSignupBonusDesc =>
      'အကောင့်ဖွင့်တာနှင့် အခမဲ့ ကရက်ဒစ် ရရှိမည်။';

  @override
  String get creditsEarningRulePhoneVerified => 'ဖုန်းနံပါတ် အတည်ပြုပါ';

  @override
  String get creditsEarningRulePhoneVerifiedDesc =>
      'ပို့ပေးသော OTP ဖြင့် ဖုန်းနံပါတ်ကို အတည်ပြုပါ။';

  @override
  String get creditsEarningRuleProfileCompleted =>
      'ပရိုဖိုင်ကို ပြည့်စုံအောင် ဖြည့်ပါ';

  @override
  String get creditsEarningRuleProfileCompletedDesc =>
      'အမည်၊ ဓာတ်ပုံ၊ မြို့နှင့် ပြည်နယ် ထည့်ပါ။';

  @override
  String get creditsEarningRuleFirstListing => 'ပထမဆုံး စာရင်း တင်ပါ';

  @override
  String get creditsEarningRuleFirstListingDesc =>
      'ပထမဆုံး ဖုန်းကို ရောင်းရန် တင်ပါ။';

  @override
  String get creditsEarningRuleReferral => 'မိတ်ဆွေ ဖိတ်ခေါ်ပါ';

  @override
  String get creditsEarningRuleReferralDesc =>
      'သင်ဖိတ်ခေါ်ထားသော မိတ်ဆွေက ပထမအရောင်းအဝယ် ပြီးဆုံးပါက ရရှိမည်။';

  @override
  String get creditsEarningRuleDailyLogin => 'နေ့စဉ် ဝင်ရောက်';

  @override
  String get creditsEarningRuleDailyLoginDesc =>
      'နေ့စဉ် အက်ပ်ဖွင့်၍ လက်ဆောင် ရယူပါ။';

  @override
  String get creditsDailyLoginButton => 'ယနေ့ ဘောနပ်စ် ရယူရန်';

  @override
  String get creditsDailyLoginAlreadyClaimed =>
      'ယနေ့ ဘောနပ်စ်ကို ရယူပြီး ဖြစ်ပါသည်။';

  @override
  String creditsDailyLoginAwarded(int amount) {
    return 'နေ့စဉ် ဘောနပ်စ် ရရှိပြီး — +$amount ကရက်ဒစ်။';
  }

  @override
  String get creditsDailyLoginFailed => 'နေ့စဉ် ဘောနပ်စ် ရယူ၍ မရပါ။';

  @override
  String get creditsReferralSectionTitle => 'သူငယ်ချင်း ဖိတ်ပြီး ကရက်ဒစ် ရယူပါ';

  @override
  String get creditsReferralYourCode => 'သင်၏ ရည်ညွှန်းကုဒ်';

  @override
  String get creditsReferralCopyCode => 'ကုဒ် ကူးယူရန်';

  @override
  String get creditsReferralShare => 'ဖိတ်ကြားရန်';

  @override
  String get creditsReferralCopied => 'ရည်ညွှန်းကုဒ်ကို ကူးယူပြီး ဖြစ်သည်။';

  @override
  String creditsReferralShareMessage(String code) {
    return 'ကျွန်ုပ်၏ ရည်ညွှန်းကုဒ် $code ဖြင့် Trustfone သို့ ဝင်ရောက်လိုက်ပါ — နှစ်ဦးစလုံး အခမဲ့ ကရက်ဒစ်များ ရရှိမည်!';
  }

  @override
  String creditsReferralReferredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'သူငယ်ချင်း $count ယောက် ဖိတ်ပြီး',
      one: 'သူငယ်ချင်း ၁ ယောက် ဖိတ်ပြီး',
      zero: 'ဖိတ်ထားသူ မရှိသေးပါ',
    );
    return '$_temp0';
  }

  @override
  String get creditsReferralEnterCodeTitle => 'ရည်ညွှန်းကုဒ် ရှိပါသလား?';

  @override
  String get creditsReferralEnterCodeSubtitle =>
      'သူငယ်ချင်းပေးထားသော ကုဒ်ကို ထည့်ပါ။ သင် ဖုန်းစစ်ဆေးပြီးချိန်တွင် သူ ကရက်ဒစ် ရရှိပါမည်။';

  @override
  String get creditsReferralCodeFieldLabel => 'ရည်ညွှန်းကုဒ်';

  @override
  String get creditsReferralApply => 'ကုဒ် အသုံးပြုရန်';

  @override
  String get creditsReferralApplied => 'ရည်ညွှန်းကုဒ် အသုံးပြုပြီး ဖြစ်သည်။';

  @override
  String get creditsReferralAlreadyApplied =>
      'ရည်ညွှန်းကုဒ်ကို အသုံးပြုပြီး ဖြစ်နေပါသည်။';

  @override
  String get creditsReferralInvalidCode => 'ထို ရည်ညွှန်းကုဒ်သည် မမှန်ပါ။';

  @override
  String get creditsReferralFailed => 'ရည်ညွှန်းကုဒ် အသုံးပြု၍ မရပါ။';

  @override
  String chatRequestSafeTradingCostHint(int amount) {
    return 'ဤလုပ်ဆောင်မှုသည် သင်၏ ပိုက်ဆံအိတ်မှ $amount ကရက်ဒစ် နုတ်မည်။';
  }

  @override
  String get profileWallet => 'ကျွန်ုပ်၏ ပိုက်ဆံအိတ်';

  @override
  String profileWalletBalance(String balance) {
    return '$balance ကရက်ဒစ်';
  }

  @override
  String get profileWalletCardTitle => 'Trustfone ကရက်ဒစ်';

  @override
  String get profileWalletTagline =>
      'Safe Trading နှင့် ထူးခြားသော listing များတွင် သုံးပါ။';

  @override
  String get profileWalletLowBalance =>
      'ကရက်ဒစ် နည်းနေပြီ — ဆက်လက်အသုံးပြုရန် ငွေဖြည့်ပါ။';

  @override
  String profileWalletLastTopUp(String amount, String date) {
    return 'နောက်ဆုံးငွေဖြည့်: $date တွင် +$amount';
  }
}
