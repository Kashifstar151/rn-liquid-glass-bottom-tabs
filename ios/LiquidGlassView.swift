import UIKit

@objc public enum LiquidGlassEffect: Int {
  case regular
  case clear
  case none

#if compiler(>=6.2)
  @available(iOS 26.0, tvOS 26.0, *)
  var converted: UIGlassEffect.Style? {
    switch self {
    case .regular:
      return .regular
    case .clear:
      return .clear
    case .none:
      return nil
    }
  }
#endif

  /// UIBlurEffect style used when iOS 26's UIGlassEffect is unavailable.
  /// Closest "previous liquid glass" look on iOS 13–25.
  var legacyBlurStyle: UIBlurEffect.Style? {
    switch self {
    case .regular:
      return .systemUltraThinMaterial
    case .clear:
      return .systemThinMaterial
    case .none:
      return nil
    }
  }
}

@objc public class LiquidGlassViewImpl: UIVisualEffectView {
  private var isFirstMount: Bool = true
  @objc public var effectTintColor: UIColor?
  @objc public var interactive: Bool = false
  @objc public var style: LiquidGlassEffect = .regular

  public override func layoutSubviews() {
    if (self.effect != nil) { return }
    setupView()

    if isFirstMount {
      isFirstMount = false
    }
  }

  @objc public func setupView() {
#if compiler(>=6.2)
    if #available(iOS 26.0, tvOS 26.0, *),
       let glassEffectClass = NSClassFromString("UIGlassEffect") as? NSObject.Type,
       glassEffectClass.responds(to: Selector(("effectWithStyle:"))) {
      applyLiquidGlassEffect()
      return
    }
#endif
    applyLegacyBlurEffect()
  }

#if compiler(>=6.2)
  @available(iOS 26.0, tvOS 26.0, *)
  private func applyLiquidGlassEffect() {
    guard let preferredStyle = style.converted else {
      UIView.animate {
        // TODO: Looks like only assigning nil is not working, check this after stable iOS 26 is rolled out.
        self.effect = UIVisualEffect()
      }
      return
    }

    let glassEffect = UIGlassEffect(style: preferredStyle)
    glassEffect.isInteractive = interactive
    glassEffect.tintColor = effectTintColor

    if isFirstMount {
      self.effect = glassEffect
    } else {
      UIView.animate { self.effect = glassEffect }
    }

    // UIGlassEffect can reconfigure the internal contentView in a way that
    // disables user interaction when no subviews are present at the time the
    // effect is applied. In React Native (Fabric), child component views may
    // be mounted into contentView *after* layoutSubviews triggers setupView(),
    // leaving contentView with userInteractionEnabled == false for the
    // lifetime of this view. Force it back on so touches always reach children.
    self.contentView.isUserInteractionEnabled = true
  }
#endif

  private func applyLegacyBlurEffect() {
    guard let blurStyle = style.legacyBlurStyle else {
      if #available(iOS 17.0, *) {
        UIView.animate { self.effect = nil }
      } else {
        self.effect = nil
      }
      return
    }
    let blur = UIBlurEffect(style: blurStyle)
    if isFirstMount {
      self.effect = blur
    } else {
      if #available(iOS 17.0, *) {
        UIView.animate { self.effect = blur }
      } else {
        self.effect = blur
      }
    }
    if let tint = effectTintColor {
      self.contentView.backgroundColor = tint.withAlphaComponent(0.2)
    } else {
      self.contentView.backgroundColor = .clear
    }
    self.contentView.isUserInteractionEnabled = true
  }
}
