import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_fallback_width.dart';
import 'package:shared/src/features/events/presentation/widgets/common/internal/qr_painter.dart';

/// Figma `State` of `Product/Shared/QRCode`.
enum QrCodeState {
  /// The code can be scanned now.
  active,

  /// Not yet valid or expired: modules in `Outline Variant`.
  inactive,

  /// The token is still loading: `Shared/Skeleton` Card on the plate;
  /// `data` may be empty.
  loading,
}

/// `Product/Shared/QRCode`: the event code the organizer shows for QR
/// check-in (BRQ-06 S1, R2).
///
/// [data] is the opaque token from the backend, readable only by the app's
/// scanner (decision Q1); the component encodes it with error correction M
/// (once per [data]) and knows nothing about its meaning. A square plate
/// (Corner/Large) that fills the width; the code is centred on it, its
/// modules snapped to whole device pixels, with a quiet zone of at least
/// 4 modules and at least 32 where the plate fits it. The plate is always
/// the light-mode `Surface Container Lowest` with `On Surface` modules —
/// also in the dark theme, because inverted codes fail on some scanners
/// (decision Q3). Captions and counters belong to the screen. Announced as
/// an image («QR-код встречи для отметки присутствия» / «QR-код
/// неактивен»).
///
/// Empty [data] outside `loading` asserts in the constructor. Data too long
/// for a QR code asserts in debug; in release the plate shows no modules
/// and is announced as inactive. Without a width bound the plate takes the
/// Figma 408.
class EventQrCode extends StatefulWidget {
  const EventQrCode({
    required this.data,
    this.state = QrCodeState.active,
    super.key,
  }) : assert(
         state == QrCodeState.loading || data != '',
         'A QR code needs data',
       );

  /// The opaque check-in token.
  final String data;

  final QrCodeState state;

  @override
  State<EventQrCode> createState() => _EventQrCodeState();
}

class _EventQrCodeState extends State<EventQrCode> {
  late QrImage? _image = _encode(widget.data);

  static QrImage? _encode(String data) {
    final image = encodeQr(data);
    assert(
      image != null || data.isEmpty,
      'The QR data is too long for a QR code',
    );
    return image;
  }

  @override
  void didUpdateWidget(EventQrCode oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) _image = _encode(widget.data);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final loading = widget.state == QrCodeState.loading;
    final image = loading ? null : _image;
    final active = widget.state == QrCodeState.active && image != null;
    final label = loading
        ? l10n.qrCodeLoading
        : active
        ? l10n.qrCodeLabel
        : l10n.qrCodeInactive;
    return ProductFallbackWidth(
      width: DsSize.productListWidth,
      child: Semantics(
        image: !loading,
        label: label,
        excludeSemantics: true,
        child: AspectRatio(
          aspectRatio: 1,
          child: Theme(
            data: _plateTheme,
            child: _Plate(
              data: widget.data,
              image: image,
              loading: loading,
              active: active,
            ),
          ),
        ),
      ),
    );
  }
}

/// The light theme of the plate in both app themes.
final ThemeData _plateTheme = DsTheme.light();

class _Plate extends StatelessWidget {
  const _Plate({
    required this.data,
    required this.image,
    required this.loading,
    required this.active,
  });

  final String data;
  final QrImage? image;
  final bool loading;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final image = this.image;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: scheme.surfaceContainerLowest,
        shape: DsShape.shapeLarge,
      ),
      child: loading
          ? const Padding(
              padding: EdgeInsets.all(DsSize.qrPlatePadding),
              child: Center(child: DsSkeleton(type: DsSkeletonType.card)),
            )
          : image == null
          ? const SizedBox.expand()
          : CustomPaint(
              size: Size.infinite,
              painter: QrPainter(
                data: data,
                image: image,
                color: active ? scheme.onSurface : scheme.outlineVariant,
                devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
              ),
            ),
    );
  }
}
