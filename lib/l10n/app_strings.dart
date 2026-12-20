/// Centralized user-facing strings for localization readiness (e.g., Urdu).
class AppStrings {
  AppStrings._();

  // Common
  static const String appName = 'RideShare';
  static const String appTagline = 'Share rides, save fuel, travel together';
  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';
  static const String save = 'Save';
  static const String delete = 'Delete';
  static const String remove = 'Remove';
  static const String retry = 'Retry';
  static const String undo = 'Undo';
  static const String ok = 'OK';
  static const String openSettings = 'Open Settings';
  static const String discard = 'Discard';
  static const String keepEditing = 'Keep Editing';
  static const String discardChangesTitle = 'Discard changes?';
  static const String discardChangesMessage =
      'You have unsaved changes. Are you sure you want to leave?';
  static const String errorGeneric = 'Something went wrong. Please try again.';
  static const String errorLoadFailed =
      'Could not load data. Check your connection and try again.';

  // Connectivity & Resilience
  static const String noInternetTitle = 'No internet connection';
  static const String noInternetSubtitle =
      'You are offline. Some actions may be unavailable.';
  static const String offlineActionBlocked =
      'You are offline. Reconnect to continue.';
  static const String permissionDeniedTitle = 'Permission required';
  static const String cameraPermissionMessage =
      'Camera permission is denied. Please enable it in app settings to take a photo.';
  static const String galleryPermissionMessage =
      'Photo library permission is denied. Please enable it in app settings to choose a photo.';
  static const String settingsOpenFailed =
      'Could not open settings automatically. Please enable permission in device settings.';

  // Navigation
  static const String navHome = 'Home';
  static const String navFindRide = 'Find a Ride';
  static const String navOfferRide = 'Offer a Ride';
  static const String navMessages = 'Messages';
  static const String navProfile = 'Profile';

  // Auth & Signup
  static const String welcomeBack = 'Welcome back';
  static const String loginSubtitle =
      'Log in to RideShare to post or join a ride.';
  static const String emailOrPhoneLabel = 'Email or Phone Number';
  static const String emailOrPhoneHint = 'name@email.com or 0300 1234567';
  static const String passwordLabel = 'Password';
  static const String passwordHint = 'Enter your password';
  static const String forgotPassword = 'Forgot password?';
  static const String forgotPasswordSoon = 'Forgot password flow coming soon.';
  static const String loginButton = 'Login';
  static const String noAccount = "Don't have an account?";
  static const String signUp = 'Sign Up';
  static const String createAccount = 'Create Account';
  static const String continueLabel = 'Continue';
  static const String verifyPhone = 'Verify Phone';
  static const String sendOtp = 'Send OTP';
  static const String resendOtp = 'Resend OTP';
  static const String verifyAndContinue = 'Verify & Continue';
  static const String finish = 'Finish';
  static const String goToHome = 'Go to Home';

  // Home
  static const String findRide = 'Find a Ride';
  static const String findRideSub = 'Search routes';
  static const String offerRide = 'Offer a Ride';
  static const String offerRideSub = 'Post your route';
  static const String myBookings = 'My Bookings';
  static const String myPostedRides = 'My Posted Rides';
  static const String upcomingRides = 'Upcoming rides';
  static const String noUpcomingRides = 'No upcoming rides yet';
  static const String noUpcomingRidesSub =
      'Find a ride to join or offer your own route to get started.';

  // Find Ride & Search
  static const String whereGoing = 'Where are you going?';
  static const String searchHint =
      'Leave fields empty to browse all available rides.';
  static const String fromLabel = 'From';
  static const String toLabel = 'To';
  static const String dateOptional = 'Date (Optional)';
  static const String anyDate = 'Any date';
  static const String clearDate = 'Clear date';
  static const String womenOnlyRides = 'Women-only rides';
  static const String searchRides = 'Search Rides';
  static const String popularRoutes = 'Popular routes';
  static const String searchResults = 'Search Results';
  static const String noMatchingRides = 'No matching rides';
  static const String noMatchingRidesSub =
      'Try clearing the date or searching for a broader city name.';
  static const String modifySearch = 'Modify Search';

  // Offer Ride
  static const String myRides = 'My Rides';
  static const String startLocation = 'Start Location';
  static const String destination = 'Destination';
  static const String dateLabel = 'Date';
  static const String timeLabel = 'Time';
  static const String selectDate = 'Select date';
  static const String selectTime = 'Select time';
  static const String seatsAvailable = 'Seats available';
  static const String pricePerSeat = 'Price per Seat (PKR)';
  static const String notesOptional = 'Notes (Optional)';
  static const String womenOnlyRide = 'Women-only ride';
  static const String womenOnlyRideSub =
      'Only female passengers can see and join this ride.';
  static const String postRide = 'Post Ride';
  static const String ridePostedSuccess = 'Ride posted successfully!';

  // Ride Details & Requests
  static const String rideDetails = 'Ride Details';
  static const String rideNotFound = 'Ride not found';
  static const String rideNotFoundSub = 'This ride may have been removed.';
  static const String requestToJoin = 'Request to Join';
  static const String rideFull = 'Ride Full';
  static const String requestSent =
      'Request sent! Check My Bookings for updates.';
  static const String startRide = 'Start Ride';
  static const String endRide = 'End Ride';
  static const String endRideTitle = 'End this ride?';
  static const String endRideMessage =
      'This will mark the ride as completed and make the ride chat read-only.';
  static const String rateDriver = 'Rate Driver';
  static const String rideRequests = 'Ride Requests';
  static const String passengerRequests = 'Passenger Requests';
  static const String rejectRequestTitle = 'Reject request?';
  static const String rejectRequestMessage =
      'Are you sure you want to reject this passenger\'s request?';
  static const String cancelRequestTitle = 'Cancel request?';
  static const String cancelRequestMessage =
      'Are you sure you want to cancel your pending ride request?';

  // Messages & Notifications
  static const String messagesTitle = 'Messages';
  static const String notificationsTitle = 'Notifications';
  static const String markAllRead = 'Mark all read';
  static const String allNotificationsRead = 'All notifications marked as read.';
  static const String reportMessageTitle = 'Report message?';
  static const String reportMessageBody =
      'This message will be flagged for safety review.';

  // Profile & Settings
  static const String profileTitle = 'Profile';
  static const String editProfileTitle = 'Edit Profile';
  static const String vehicleDetailsTitle = 'Vehicle Details';
  static const String removeVehicleTitle = 'Remove vehicle?';
  static const String removeVehicleMessage =
      'Your vehicle details will be removed from your driver profile.';
  static const String settingsTitle = 'Settings';
  static const String privacySecurityTitle = 'Privacy & Security';
  static const String logout = 'Logout';
  static const String logoutTitle = 'Log out?';
  static const String logoutMessage =
      'Are you sure you want to log out of RideShare?';
  static const String deleteAccountTitle = 'Delete account?';
  static const String deleteAccountMessage =
      'This action is permanent and will delete your RideShare data.';
  static const String unblockUserTitle = 'Unblock user?';
  static const String unblockUserMessage =
      'They will be able to see your rides and message you again.';
  static const String deleteContactTitle = 'Delete contact?';
  static const String deleteContactMessage =
      'Remove this person from your emergency contacts?';
  static const String networkTestingTitle = 'Network & Resilience Testing';
  static const String simulateOfflineLabel = 'Simulate offline mode';
  static const String simulateOfflineSub =
      'Show no-internet banner and block network actions';
  static const String simulateErrorLabel = 'Simulate load error';
  static const String simulateErrorSub =
      'Show error state with Retry button on lists';
}
