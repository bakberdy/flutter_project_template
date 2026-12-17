/// Layer 2. Figma collection `Behavior`, `state/*` and
/// `overlay/scrim`, as opacities from 0 to 1.
abstract final class DsState {
  static const double hover = 0.08;
  static const double focus = 0.10;
  static const double pressed = 0.10;
  static const double dragged = 0.16;
  static const double disabledContent = 0.38;
  static const double disabledContainer = 0.12;

  /// Full opacity: content that is not dimmed.
  static const double opaque = 1;
  static const double overlayScrim = 0.32;

  /// `Shared/Banner` `Background Tint`: `Brand` at this opacity.
  static const double tint = 0.08;

  /// `Icon Badge` `Tint` of the Alert overlays: the tone colour at this
  /// opacity.
  static const double badgeTint = 0.12;

  /// `Product/Shared/EventCard` `Status=Cancelled`: the whole card at this
  /// opacity.
  static const double cancelledCard = 0.65;

  /// Readability gradient over event media: `Scrim` opacity at the top.
  static const double mediaGradientTop = 0.05;

  /// Readability gradient: `Scrim` opacity at [mediaGradientMiddleStop].
  static const double mediaGradientMiddle = 0.30;

  /// Readability gradient: `Scrim` opacity at the bottom.
  static const double mediaGradientBottom = 0.90;

  /// Position (0 top … 1 bottom) of the middle stop of the readability
  /// gradient.
  static const double mediaGradientMiddleStop = 0.42;

  /// `Scrim` over the camera preview of `Product/Mobile/QRScanner` outside
  /// the viewfinder, so the hint stays readable over a live image (Figma
  /// draws the frame on an opaque `Scrim`; follow-up to add it there).
  static const double scannerScrim = 0.6;
}
