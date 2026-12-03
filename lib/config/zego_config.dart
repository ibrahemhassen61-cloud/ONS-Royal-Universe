/// Public ZEGOCLOUD project identifier. This is not a credential.
/// Never commit AppSign, ServerSecret, or long-lived access tokens.
abstract final class ZegoConfig {
  static const int appId = 585552335;

  /// Voice rooms must request short-lived tokens from a trusted backend.
  /// Configure the backend before enabling production voice connections.
  static const bool tokenBackendConfigured = false;
}
