/// Coordinates password-recovery deep links with [SplashScreen] routing.
class AuthRecovery {
  AuthRecovery._();

  /// Set when [AuthChangeEvent.passwordRecovery] fires (email link opened app).
  static bool pendingRecovery = false;

  /// Set after splash delay, before navigating to login or main.
  static bool splashResolved = false;

  static void reset() {
    pendingRecovery = false;
  }
}
