import Flutter
import UIKit

/// Shows the system date and time pickers: `UIDatePicker` wheels in a sheet
/// with Cancel and Done. iOS has no system date range picker.
public class NativePickersPlugin: NSObject, FlutterPlugin, NativePickersHostApi {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = NativePickersPlugin()
    NativePickersHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: instance)
  }

  @MainActor
  func pickDate(
    style: NativePickerStyle, first: NativeDay, last: NativeDay, initial: NativeDay?
  ) async throws -> NativeDay? {
    let calendar = Calendar.current
    let minimum = Self.date(first, calendar)
    let maximum = Self.date(last, calendar)
    let start = min(max(initial.map { Self.date($0, calendar) } ?? Date(), minimum), maximum)
    guard
      let picked = await present(
        style: style, mode: .date, value: start, minimum: minimum, maximum: maximum,
        minuteInterval: 1)
    else { return nil }
    let parts = calendar.dateComponents([.year, .month, .day], from: picked)
    return NativeDay(
      year: Int64(parts.year ?? 0), month: Int64(parts.month ?? 1), day: Int64(parts.day ?? 1))
  }

  @MainActor
  func pickTime(
    style: NativePickerStyle, initial: NativeTime, minuteInterval: Int64, use24Hour: Bool
  ) async throws -> NativeTime? {
    let calendar = Calendar.current
    let start =
      calendar.date(
        bySettingHour: Int(initial.hour), minute: Int(initial.minute), second: 0, of: Date())
      ?? Date()
    guard
      let picked = await present(
        style: style, mode: .time, value: start, minimum: nil, maximum: nil,
        minuteInterval: Int(minuteInterval))
    else { return nil }
    let parts = calendar.dateComponents([.hour, .minute], from: picked)
    return NativeTime(hour: Int64(parts.hour ?? 0), minute: Int64(parts.minute ?? 0))
  }

  private static func date(_ day: NativeDay, _ calendar: Calendar) -> Date {
    var parts = DateComponents()
    parts.year = Int(day.year)
    parts.month = Int(day.month)
    parts.day = Int(day.day)
    parts.hour = 12
    return calendar.date(from: parts) ?? Date()
  }

  /// Presents the sheet over the topmost view controller and waits for Done
  /// (the date) or Cancel and a swipe down (nil).
  @MainActor
  private func present(
    style: NativePickerStyle, mode: UIDatePicker.Mode, value: Date, minimum: Date?, maximum: Date?,
    minuteInterval: Int
  ) async -> Date? {
    guard let presenter = Self.topViewController() else {
      NSLog("native_pickers: no view controller to present from")
      return nil
    }
    return await withCheckedContinuation { continuation in
      let sheet = DatePickerSheetController(
        style: style, mode: mode, value: value, minimum: minimum, maximum: maximum,
        minuteInterval: minuteInterval
      ) { result in continuation.resume(returning: result) }
      presenter.present(sheet, animated: true)
    }
  }

  @MainActor
  private static func topViewController() -> UIViewController? {
    let windows = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
    let window =
      windows.first(where: { $0.isKeyWindow }) ?? windows.first(where: { !$0.isHidden })
      ?? windows.first
    var top = window?.rootViewController
    while let presented = top?.presentedViewController { top = presented }
    return top
  }
}

/// A sheet with a Cancel and a Done button around a `UIDatePicker`.
private final class DatePickerSheetController: UIViewController,
  UIAdaptivePresentationControllerDelegate
{
  private let picker = UIDatePicker()
  private let style: NativePickerStyle
  private let completion: (Date?) -> Void
  private var finished = false

  init(
    style: NativePickerStyle, mode: UIDatePicker.Mode, value: Date, minimum: Date?, maximum: Date?,
    minuteInterval: Int, completion: @escaping (Date?) -> Void
  ) {
    self.style = style
    self.completion = completion
    super.init(nibName: nil, bundle: nil)
    modalPresentationStyle = .pageSheet
    overrideUserInterfaceStyle = style.dark ? .dark : .light
    if let tint = style.tint {
      // The wheels stay system; the Done button takes the accent of the app.
      let argb = UInt32(truncatingIfNeeded: tint)
      view.tintColor = UIColor(
        red: CGFloat((argb >> 16) & 0xFF) / 255, green: CGFloat((argb >> 8) & 0xFF) / 255,
        blue: CGFloat(argb & 0xFF) / 255, alpha: CGFloat((argb >> 24) & 0xFF) / 255)
    }
    picker.datePickerMode = mode
    picker.preferredDatePickerStyle = .wheels
    picker.minimumDate = minimum
    picker.maximumDate = maximum
    picker.minuteInterval = max(1, min(30, minuteInterval))
    picker.date = value
    if let sheet = sheetPresentationController {
      if #available(iOS 16.0, *) {
        // The bar and the wheels, so the sheet is not a half-empty page.
        sheet.detents = [.custom { _ in 340 }]
      } else {
        sheet.detents = [.medium()]
      }
      sheet.prefersGrabberVisible = true
    }
    presentationController?.delegate = self
  }

  required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .systemBackground

    let cancel = UIButton(type: .system)
    cancel.setTitle(style.cancelLabel, for: .normal)
    cancel.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)

    let done = UIButton(type: .system)
    done.setTitle(style.confirmLabel, for: .normal)
    done.titleLabel?.font = .preferredFont(forTextStyle: .headline)
    done.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)

    let title = UILabel()
    title.text = style.title
    title.font = .preferredFont(forTextStyle: .headline)
    title.textAlignment = .center
    title.adjustsFontSizeToFitWidth = true

    let bar = UIStackView(arrangedSubviews: [cancel, title, done])
    bar.distribution = .equalCentering
    bar.alignment = .center
    bar.translatesAutoresizingMaskIntoConstraints = false
    picker.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(bar)
    view.addSubview(picker)
    NSLayoutConstraint.activate([
      bar.topAnchor.constraint(equalTo: view.topAnchor, constant: 24),
      bar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
      bar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
      bar.heightAnchor.constraint(equalToConstant: 44),
      picker.topAnchor.constraint(equalTo: bar.bottomAnchor, constant: 8),
      picker.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      picker.trailingAnchor.constraint(equalTo: view.trailingAnchor),
    ])
  }

  @objc private func cancelTapped() { finish(nil) }

  @objc private func doneTapped() { finish(picker.date) }

  /// Dismisses the sheet and reports the result once.
  private func finish(_ date: Date?) {
    guard !finished else { return }
    finished = true
    dismiss(animated: true) { self.completion(date) }
  }

  /// A swipe down counts as Cancel.
  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
    guard !finished else { return }
    finished = true
    completion(nil)
  }
}
