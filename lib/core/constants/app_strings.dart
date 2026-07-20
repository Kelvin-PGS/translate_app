class AppStrings {
  AppStrings._();

  // --- App ---
  static const String appName = 'LinguaAI';
  static const String appTagline = 'Translate. Learn. Master.';

  // --- Auth ---
  static const String signIn = 'Sign In';
  static const String signUp = 'Sign Up';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String fullName = 'Full Name';
  static const String forgotPassword = 'Forgot Password?';
  static const String noAccount = "Don't have an account? ";
  static const String hasAccount = 'Already have an account? ';
  static const String loginSuccess = 'Welcome back! 👋';
  static const String registerSuccess = 'Account created! Let\'s start learning 🚀';

  // --- Validation ---
  static const String fieldRequired = 'This field is required';
  static const String emailInvalid = 'Please enter a valid email address';
  static const String passwordTooShort = 'Password must be at least 8 characters';
  static const String passwordsNotMatch = 'Passwords do not match';

  // --- Home ---
  static const String translate = 'Translate';
  static const String sourceLanguage = 'Source';
  static const String targetLanguage = 'Target';
  static const String enterTextToTranslate = 'Enter text to translate...';
  static const String translationResult = 'Translation';
  static const String copy = 'Copy';
  static const String clear = 'Clear';
  static const String swapLanguages = 'Swap languages';
  static const String translating = 'Translating...';
  static const String copiedToClipboard = 'Copied to clipboard!';
  static const String translateError = 'Translation failed. Please try again.';

  // --- Streak & XP ---
  static const String streak = 'Day Streak';
  static const String xpLabel = 'XP';
  static const String keepGoing = 'Keep it up!';
  static const String streakLost = 'Streak lost! Start again 💪';
  static const String streakExtended = 'Streak extended! 🔥';
  static const String xpEarned = '+10 XP Earned!';

  // --- Challenge ---
  static const String challenges = 'Challenges';
  static const String chooseCorrectTranslation = 'Choose the correct translation';
  static const String checkAnswer = 'Check Answer';
  static const String nextChallenge = 'Next Challenge';
  static const String correctAnswer = 'Correct! 🎉';
  static const String wrongAnswer = 'Not quite! Try again 💡';
  static const String challengeComplete = 'Challenge Complete!';

  // --- Navigation ---
  static const String home = 'Home';
  static const String learn = 'Learn';
  static const String profile = 'Profile';

  // --- Languages ---
  static const List<Map<String, String>> languages = [
    {'code': 'auto', 'name': 'Auto Detect', 'flag': '🌐'},
    {'code': 'id', 'name': 'Indonesian', 'flag': '🇮🇩'},
    {'code': 'en', 'name': 'English', 'flag': '🇺🇸'},
    {'code': 'es', 'name': 'Spanish', 'flag': '🇪🇸'},
    {'code': 'fr', 'name': 'French', 'flag': '🇫🇷'},
    {'code': 'de', 'name': 'German', 'flag': '🇩🇪'},
    {'code': 'ja', 'name': 'Japanese', 'flag': '🇯🇵'},
    {'code': 'ko', 'name': 'Korean', 'flag': '🇰🇷'},
    {'code': 'zh', 'name': 'Chinese', 'flag': '🇨🇳'},
    {'code': 'ar', 'name': 'Arabic', 'flag': '🇸🇦'},
    {'code': 'pt', 'name': 'Portuguese', 'flag': '🇧🇷'},
    {'code': 'ru', 'name': 'Russian', 'flag': '🇷🇺'},
    {'code': 'hi', 'name': 'Hindi', 'flag': '🇮🇳'},
    {'code': 'th', 'name': 'Thai', 'flag': '🇹🇭'},
    {'code': 'vi', 'name': 'Vietnamese', 'flag': '🇻🇳'},
  ];
}
