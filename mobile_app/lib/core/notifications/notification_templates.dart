/// Renders a notification's title or body from a `params` map.
typedef TemplateBuilder = String Function(Map<String, String> p);

class NotificationTemplate {
  const NotificationTemplate({required this.title, required this.body});

  final TemplateBuilder title;
  final TemplateBuilder body;
}

/// All event-notification templates, by language.
///
/// News notifications are stored single-language in the database, so they
/// bypass this map entirely — see `NotificationModel.localizedTitle`.
class NotificationTemplates {
  const NotificationTemplates._();

  static Map<String, NotificationTemplate> of(String langCode) {
    return langCode == 'my' ? _my : _en;
  }

  static final Map<String, NotificationTemplate> _en = {
    'account.welcome': NotificationTemplate(
      title: (_) => 'Welcome to Trustfone!',
      body: (_) => 'Start buying or selling devices today.',
    ),
    'account.password_changed': NotificationTemplate(
      title: (_) => 'Password Changed',
      body: (_) =>
          "Your password was changed. Contact support if this wasn't you.",
    ),
    'device.submitted': NotificationTemplate(
      title: (_) => 'Listing Under Review',
      body: (p) => 'Your listing "${p['title'] ?? ''}" is under review.',
    ),
    'device.approved': NotificationTemplate(
      title: (_) => 'Listing Approved',
      body: (p) => 'Your listing "${p['title'] ?? ''}" is now live.',
    ),
    'device.rejected': NotificationTemplate(
      title: (_) => 'Listing Not Approved',
      body: (p) =>
          'Your listing "${p['title'] ?? ''}" was not approved. Tap to see reason.',
    ),
    'device.sold': NotificationTemplate(
      title: (_) => 'Device Sold',
      body: (p) =>
          'Your device "${p['title'] ?? ''}" has been marked as sold.',
    ),
    'device.expiring': NotificationTemplate(
      title: (_) => 'Listing Expiring Soon',
      body: (p) => 'Your listing "${p['title'] ?? ''}" will expire in 3 days.',
    ),
    'chat.new_message': NotificationTemplate(
      title: (p) => p['sender_name'] ?? 'New Message',
      body: (p) => p['preview'] ?? '',
    ),
    'chat.first_buyer_message': NotificationTemplate(
      title: (_) => 'New Interest in Your Listing',
      body: (p) =>
          '${p['buyer_name'] ?? 'A buyer'} is interested in "${p['title'] ?? ''}".',
    ),
    'chat.no_reply_reminder': NotificationTemplate(
      title: (_) => 'Still Waiting for a Reply',
      body: (p) =>
          "${p['seller_name'] ?? 'The seller'} hasn't replied yet.",
    ),
    'safe_trading.requested': NotificationTemplate(
      title: (_) => 'Safe Trading Requested',
      body: (p) =>
          '${p['buyer_name'] ?? 'A buyer'} requested Safe Trading for "${p['title'] ?? ''}".',
    ),
    'safe_trading.accepted': NotificationTemplate(
      title: (_) => 'Safe Trading Accepted',
      body: (_) => 'An admin has joined your conversation to assist.',
    ),
    'safe_trading.rejected': NotificationTemplate(
      title: (_) => 'Safe Trading Declined',
      body: (_) => 'Your Safe Trading request was declined.',
    ),
    'safe_trading.admin_joined': NotificationTemplate(
      title: (_) => 'Admin Joined Conversation',
      body: (p) =>
          'Admin ${p['admin_name'] ?? ''} has joined to assist your trade.',
    ),
    'safe_trading.payment_verified': NotificationTemplate(
      title: (_) => 'Payment Verified',
      body: (_) => 'Payment verified by admin. Proceed with delivery.',
    ),
    'safe_trading.delivery_verified': NotificationTemplate(
      title: (_) => 'Delivery Confirmed',
      body: (_) => 'Delivery confirmed. Trade is now complete!',
    ),
    'safe_trading.completed': NotificationTemplate(
      title: (_) => 'Trade Completed',
      body: (p) => 'Your trade for "${p['title'] ?? ''}" is complete.',
    ),
    'safe_trading.dispute_raised': NotificationTemplate(
      title: (_) => 'Dispute Raised',
      body: (p) => 'A dispute was raised on "${p['title'] ?? ''}".',
    ),
    'safe_trading.dispute_resolved': NotificationTemplate(
      title: (_) => 'Dispute Resolved',
      body: (_) => 'Your dispute has been resolved by admin.',
    ),
    'rating.new_rating': NotificationTemplate(
      title: (_) => 'New Rating Received',
      body: (p) =>
          '${p['rater_name'] ?? 'A user'} gave you ${p['score'] ?? '0'}★.',
    ),
    'rating.rate_reminder': NotificationTemplate(
      title: (_) => 'Rate Your Trade',
      body: (p) =>
          'How was your experience with ${p['user_name'] ?? 'the other party'}?',
    ),
    'credits.topup_requested': NotificationTemplate(
      title: (_) => 'New Top-up Request',
      body: (p) =>
          'New top-up: ${p['credits'] ?? ''} credits (${p['package'] ?? ''}).',
    ),
    'credits.topup_approved': NotificationTemplate(
      title: (_) => 'Credits Added',
      body: (p) =>
          '${p['amount'] ?? ''} credits have been added to your wallet.',
    ),
    'credits.topup_rejected': NotificationTemplate(
      title: (_) => 'Top-up Request Declined',
      body: (p) =>
          'Your top-up was declined. Reason: ${p['reason'] ?? ''}',
    ),
    'credits.low_balance': NotificationTemplate(
      title: (_) => 'Low Credit Balance',
      body: (p) =>
          'You have ${p['balance'] ?? '0'} credits remaining. Top up to continue.',
    ),
  };

  static final Map<String, NotificationTemplate> _my = {
    'account.welcome': NotificationTemplate(
      title: (_) => 'Trustfone မှ ကြိုဆိုပါသည်!',
      body: (_) =>
          'ယနေ့ပင် ဖုန်းများ ဝယ်ယူခြင်း သို့မဟုတ် ရောင်းချခြင်း စတင်ပါ။',
    ),
    'account.password_changed': NotificationTemplate(
      title: (_) => 'စကားဝှက် ပြောင်းလဲပြီး',
      body: (_) =>
          'သင်၏ စကားဝှက် ပြောင်းလဲပြီးဖြစ်သည်။ သင်မဟုတ်ပါက ဆက်သွယ်ပါ။',
    ),
    'device.submitted': NotificationTemplate(
      title: (_) => 'စာရင်း စစ်ဆေးနေသည်',
      body: (p) => '"${p['title'] ?? ''}" စာရင်းကို စစ်ဆေးနေသည်။',
    ),
    'device.approved': NotificationTemplate(
      title: (_) => 'စာရင်း အတည်ပြုပြီး',
      body: (p) => '"${p['title'] ?? ''}" စာရင်းကို ယခု ကြော်ငြာပြီးဖြစ်သည်။',
    ),
    'device.rejected': NotificationTemplate(
      title: (_) => 'စာရင်း မအတည်မပြုနိုင်',
      body: (p) => '"${p['title'] ?? ''}" စာရင်းကို မအတည်မပြုနိုင်ပါ။',
    ),
    'device.sold': NotificationTemplate(
      title: (_) => 'ဖုန်း ရောင်းပြီး',
      body: (p) =>
          '"${p['title'] ?? ''}" ကို ရောင်းချပြီးဟု မှတ်သားပြီးဖြစ်သည်။',
    ),
    'device.expiring': NotificationTemplate(
      title: (_) => 'စာရင်း မကြာမီ သက်တမ်းကုန်မည်',
      body: (p) => '"${p['title'] ?? ''}" သည် ၃ ရက်အတွင်း သက်တမ်းကုန်မည်။',
    ),
    'chat.new_message': NotificationTemplate(
      title: (p) => p['sender_name'] ?? 'မက်ဆေ့ချ် အသစ်',
      body: (p) => p['preview'] ?? '',
    ),
    'chat.first_buyer_message': NotificationTemplate(
      title: (_) => 'သင်၏ စာရင်းကို စိတ်ဝင်စားသူ ရှိသည်',
      body: (p) =>
          '${p['buyer_name'] ?? ''} သည် "${p['title'] ?? ''}" ကို စိတ်ဝင်စားသည်။',
    ),
    'chat.no_reply_reminder': NotificationTemplate(
      title: (_) => 'ဖြေကြားချက် စောင့်နေဆဲ',
      body: (p) => '${p['seller_name'] ?? ''} မှ မဖြေကြားသေးပါ။',
    ),
    'safe_trading.requested': NotificationTemplate(
      title: (_) => 'လုံခြုံသောကုန်သွယ်မှု တောင်းဆိုပြီး',
      body: (p) =>
          '${p['buyer_name'] ?? ''} မှ "${p['title'] ?? ''}" အတွက် တောင်းဆိုသည်။',
    ),
    'safe_trading.accepted': NotificationTemplate(
      title: (_) => 'လုံခြုံသောကုန်သွယ်မှု လက်ခံပြီး',
      body: (_) =>
          'အက်ဒမင် တစ်ဦး သင်၏ ဆွေးနွေးပွဲသို့ ဝင်ရောက်ပြီးဖြစ်သည်။',
    ),
    'safe_trading.rejected': NotificationTemplate(
      title: (_) => 'လုံခြုံသောကုန်သွယ်မှု ငြင်းဆိုပြီး',
      body: (_) => 'သင်၏ တောင်းဆိုမှုကို ငြင်းဆိုသည်။',
    ),
    'safe_trading.admin_joined': NotificationTemplate(
      title: (_) => 'အက်ဒမင် ဝင်ရောက်ပြီး',
      body: (p) =>
          'အက်ဒမင် ${p['admin_name'] ?? ''} ကူညီရန် ဝင်ရောက်ပြီးဖြစ်သည်။',
    ),
    'safe_trading.payment_verified': NotificationTemplate(
      title: (_) => 'ငွေပေးချေမှု အတည်ပြုပြီး',
      body: (_) => 'ငွေပေးချေမှုကို အတည်ပြုပြီး။ ပစ္စည်းပို့ဆောင်ပါ။',
    ),
    'safe_trading.delivery_verified': NotificationTemplate(
      title: (_) => 'ပို့ဆောင်မှု အတည်ပြုပြီး',
      body: (_) => 'ပို့ဆောင်မှု အတည်ပြုပြီး။ ကုန်သွယ်မှု ပြီးစီးပြီ!',
    ),
    'safe_trading.completed': NotificationTemplate(
      title: (_) => 'ကုန်သွယ်မှု ပြီးစီးပြီ',
      body: (p) => '"${p['title'] ?? ''}" ကုန်သွယ်မှု ပြီးစီးပြီ။',
    ),
    'safe_trading.dispute_raised': NotificationTemplate(
      title: (_) => 'အငြင်းပွားမှု တင်ပြပြီး',
      body: (p) => '"${p['title'] ?? ''}" တွင် အငြင်းပွားမှု တင်ပြသည်။',
    ),
    'safe_trading.dispute_resolved': NotificationTemplate(
      title: (_) => 'အငြင်းပွားမှု ဖြေရှင်းပြီး',
      body: (_) =>
          'သင်၏ အငြင်းပွားမှုကို အက်ဒမင်မှ ဖြေရှင်းပြီးဖြစ်သည်။',
    ),
    'rating.new_rating': NotificationTemplate(
      title: (_) => 'အဆင့်သတ်မှတ်ချက် အသစ်',
      body: (p) =>
          '${p['rater_name'] ?? ''} မှ ${p['score'] ?? '0'}★ ပေးသည်။',
    ),
    'rating.rate_reminder': NotificationTemplate(
      title: (_) => 'ကုန်သွယ်မှုကို အဆင့်သတ်မှတ်ပေးပါ',
      body: (p) =>
          '${p['user_name'] ?? ''} နှင့် အတွေ့အကြုံ ဘယ်လိုရှိသလဲ?',
    ),
    'credits.topup_requested': NotificationTemplate(
      title: (_) => 'ငွေဖြည့်တောင်းဆိုမှု အသစ်',
      body: (p) =>
          'ငွေဖြည့်အသစ်: ${p['credits'] ?? ''} ကရက်ဒစ် (${p['package'] ?? ''})။',
    ),
    'credits.topup_approved': NotificationTemplate(
      title: (_) => 'ကရက်ဒစ် ထည့်ပြီး',
      body: (p) =>
          '${p['amount'] ?? ''} ကရက်ဒစ် သင်၏ ပိုက်ဆံအိတ်သို့ ထည့်ပြီးဖြစ်သည်။',
    ),
    'credits.topup_rejected': NotificationTemplate(
      title: (_) => 'ငွေဖြည့်မှု ငြင်းဆိုပြီး',
      body: (p) =>
          'သင်၏ ငွေဖြည့်မှုကို ငြင်းဆိုသည်။ အကြောင်း: ${p['reason'] ?? ''}',
    ),
    'credits.low_balance': NotificationTemplate(
      title: (_) => 'ကရက်ဒစ် နည်းနေသည်',
      body: (p) =>
          'ကရက်ဒစ် ${p['balance'] ?? '0'} ကျန်သည်။ ဆက်လက်အသုံးပြုရန် ငွေဖြည့်ပါ။',
    ),
  };
}
