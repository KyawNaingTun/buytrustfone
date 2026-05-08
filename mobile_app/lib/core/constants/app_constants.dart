class AppConstants {
  const AppConstants._();

  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const backendUrl = String.fromEnvironment('BACKEND_URL');

  static const googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
  );
  static const googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );

  static const authRedirectUrl = String.fromEnvironment(
    'AUTH_REDIRECT_URL',
    defaultValue: 'trustfone://auth-callback',
  );

  /// URL rendered inside the chat "Learn more" bottom sheet that explains how
  /// Safe Trading works. Update with the canonical marketing/help page.
  static const safeTradingLearnMoreUrl =
      'https://support.buytrustfone.com/my/knowledge/safe-trading-walkthrough/';

  /// External URL for the Privacy Policy page opened from the profile screen.
  /// Replace with the canonical policy URL when published.
  static const privacyPolicyUrl = 'https://example.com/privacy-policy';

  /// External URL for the Terms of Service page linked from the welcome screen.
  static const termsOfServiceUrl = 'https://support.buytrustfone.com/my/terms/';
}
