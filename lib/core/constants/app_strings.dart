/// All user-facing strings in one place.
///
/// Why? If you ever need to translate the app, you only change this file.
/// Also prevents typos from duplicating strings across widgets.
class AppStrings {
  AppStrings._();

  // ─── App ───
  static const String appName = 'BookLoop';
  static const String tagline = 'Read. Review. Discuss.';

  // ─── Auth ───
  static const String login = 'Login';
  static const String signup = 'Sign Up';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String name = 'Full Name';
  static const String forgotPassword = 'Forgot Password?';
  static const String noAccount = "Don't have an account? ";
  static const String haveAccount = 'Already have an account? ';
  static const String loginSubtitle = 'Welcome back, reader!';
  static const String signupSubtitle = 'Join the reading community';

  // ─── Home ───
  static const String hello = 'Hello';
  static const String recommendedForYou = 'Recommended For You';
  static const String topReviews = 'Top Reviews';
  static const String seeAll = 'See All';

  // ─── Explore ───
  static const String explore = 'Explore';
  static const String searchBooks = 'Search books...';
  static const String discoverBooks = 'Discover Books';
  static const String malayalamBooks = 'Malayalam Books';
  static const String categories = 'Categories';

  // ─── Discussions ───
  static const String discussions = 'Discussions';
  static const String trending = 'Trending';
  static const String genres = 'Genres';
  static const String myTopics = 'My Topics';
  static const String startDiscussion = 'Start a Discussion';

  // ─── Profile ───
  static const String profile = 'Profile';
  static const String editProfile = 'Edit Profile';
  static const String settings = 'Settings';
  static const String aboutApp = 'About App';
  static const String logout = 'Logout';
  static const String savedBooks = 'Saved Books';
  static const String notifications = 'Notifications';
  static const String changePhoto = 'Change Photo';

  // ─── Errors ───
  static const String genericError = 'Something went wrong. Please try again.';
  static const String noInternet = 'No internet connection. Please check your network.';
  static const String timeout = 'Request timed out. Please try again.';
  static const String emptyField = 'This field cannot be empty.';
  static const String invalidEmail = 'Please enter a valid email address.';
  static const String weakPassword = 'Password must be at least 6 characters.';
  static const String noBooksFound = 'No books found.';
  static const String noReviewsYet = 'No reviews yet. Be the first!';
  static const String noDiscussionsYet = 'No discussions yet. Start one!';
}
