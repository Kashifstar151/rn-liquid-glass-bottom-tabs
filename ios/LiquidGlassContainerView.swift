import UIKit

@objc public class LiquidGlassConatinerViewImpl: UIVisualEffectView {
  @objc public var spacing: CGFloat = 0 {
    didSet {
      setupView()
    }
  }

  public override func layoutSubviews() {
    setupView()
  }

  private func setupView() {
#if compiler(>=6.2)
    if #available(iOS 26.0, tvOS 26.0, *),
       NSClassFromString("UIGlassContainerEffect") != nil {
      let effect = UIGlassContainerEffect()
      effect.spacing = spacing
      self.effect = effect
      return
    }
#endif
    // "Previous liquid glass" fallback on iOS < 26: a translucent blur. The
    // container's per-item spacing isn't expressible with UIBlurEffect, so we
    // render the material background and let children stack normally.
    self.effect = UIBlurEffect(style: .systemUltraThinMaterial)
  }
}
