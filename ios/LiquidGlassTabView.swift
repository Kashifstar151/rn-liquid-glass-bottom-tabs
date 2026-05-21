import UIKit

@objc public class LiquidGlassTabItemData: NSObject {
  @objc public let key: String
  @objc public let title: String
  @objc public let sfSymbol: String
  @objc public let badge: String

  @objc public init(key: String, title: String, sfSymbol: String, badge: String) {
    self.key = key
    self.title = title
    self.sfSymbol = sfSymbol
    self.badge = badge
  }
}

// Renders an arbitrary UIView as a UIViewController, so we can drop a
// React-Native child view into a UITabBarController's `viewControllers` (iOS < 26)
// or a SwiftUI `TabView` via `UIViewControllerRepresentable` (iOS 26+).
//
// View-controller containment is what keeps the React Native view a first-class
// hosted view: RN's mounting layer continues to size the child's subtree from
// the shadow tree. Wrapping the bare UIView in a `UIViewRepresentable` instead
// detaches it from that layout pass, which collapses or stretches the content.
final class TabContentViewController: UIViewController {
  let contentView: UIView

  init(contentView: UIView) {
    self.contentView = contentView
    super.init(nibName: nil, bundle: nil)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .clear
    contentView.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(contentView)
    NSLayoutConstraint.activate([
      contentView.topAnchor.constraint(equalTo: view.topAnchor),
      contentView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
      contentView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      contentView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
    ])
  }
}

#if compiler(>=6.2)

import SwiftUI

@available(iOS 26.0, tvOS 26.0, *)
class LiquidGlassTabViewModel: ObservableObject {
  /// One view controller per tab, each hosting a React Native screen. Holding
  /// view controllers (rather than bare views) lets SwiftUI perform proper
  /// child-VC containment so RN keeps laying out the screen.
  @Published var children: [UIViewController] = []
  @Published var items: [LiquidGlassTabItemData] = []
  @Published var selectedKey: String = ""
  @Published var minimizeBehavior: String = "automatic"
  var onTabSelected: ((String) -> Void)?
}

/// Hosts a React Native screen inside SwiftUI through view-controller
/// containment. SwiftUI calls `addChild`/`didMove(toParent:)` on the vended
/// controller, so the RN view stays a first-class hosted view and is laid out
/// by React Native's mounting layer.
@available(iOS 26.0, tvOS 26.0, *)
struct RNTabContentVC: UIViewControllerRepresentable {
  let viewController: UIViewController

  func makeUIViewController(context: Context) -> UIViewController { viewController }
  func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}

@available(iOS 26.0, tvOS 26.0, *)
struct LiquidGlassTabViewContent: View {
  @ObservedObject var model: LiquidGlassTabViewModel

  private var selection: Binding<String> {
    Binding(
      get: { model.selectedKey },
      set: { newValue in
        model.selectedKey = newValue
        model.onTabSelected?(newValue)
      }
    )
  }

  private var minimizeBehavior: TabBarMinimizeBehavior {
    switch model.minimizeBehavior {
    case "never": return .never
    case "onScrollDown": return .onScrollDown
    case "onScrollUp": return .onScrollUp
    default: return .automatic
    }
  }

  var body: some View {
    TabView(selection: selection) {
      ForEach(Array(model.items.enumerated()), id: \.element.key) { index, item in
        Tab(item.title, systemImage: item.sfSymbol, value: item.key) {
          if index < model.children.count {
            RNTabContentVC(viewController: model.children[index])
              .ignoresSafeArea(.container, edges: .all)
          }
        }
        .badge(item.badge.isEmpty ? nil : Text(item.badge))
      }
    }
    .tabBarMinimizeBehavior(minimizeBehavior)
  }
}

#endif

/// Hosts either:
///   1. SwiftUI `TabView` with the iOS 26 liquid glass tab bar (preferred), or
///   2. A UIKit `UITabBarController` with the system translucent tab bar (the
///      "previous liquid glass" look) when iOS 26 APIs are unavailable.
@objc public class LiquidGlassTabViewImpl: UIView, UITabBarControllerDelegate {
  /// Called when the user selects a tab. Wired up by the Fabric component.
  @objc public var onTabChange: ((NSString) -> Void)?

  /// The child view controller; the Fabric component installs it as a child VC
  /// of the React-Native screen. Renamed from `hostingController` to keep the
  /// SwiftUI and UIKit paths interchangeable.
  @objc public var childViewController: UIViewController {
#if compiler(>=6.2)
    if #available(iOS 26.0, tvOS 26.0, *), let hosting = hostingVC {
      return hosting
    }
#endif
    return tabBarVC
  }

  /// Back-compat alias: existing .mm bridge references `hostingController`.
  @objc public var hostingController: UIViewController { childViewController }

  // SwiftUI path (iOS 26+)
#if compiler(>=6.2)
  @available(iOS 26.0, tvOS 26.0, *)
  private var model: LiquidGlassTabViewModel {
    if let m = _model as? LiquidGlassTabViewModel { return m }
    let m = LiquidGlassTabViewModel()
    _model = m
    return m
  }
  private var hostingVC: UIViewController?
#endif
  private var _model: AnyObject?

  // UIKit fallback path (iOS < 26)
  private let tabBarVC: UITabBarController = UITabBarController()
  private var items: [LiquidGlassTabItemData] = []
  private var selectedKey: String = ""

  private var usesSwiftUIPath: Bool {
#if compiler(>=6.2)
    if #available(iOS 26.0, tvOS 26.0, *) {
      return true
    }
#endif
    return false
  }

  override init(frame: CGRect) {
    super.init(frame: frame)

#if compiler(>=6.2)
    if #available(iOS 26.0, tvOS 26.0, *) {
      let model = LiquidGlassTabViewModel()
      _model = model
      let host = UIHostingController(rootView: LiquidGlassTabViewContent(model: model))
      hostingVC = host
      model.onTabSelected = { [weak self] key in
        self?.onTabChange?(key as NSString)
      }
      host.view.backgroundColor = .clear
      host.view.translatesAutoresizingMaskIntoConstraints = false
      addSubview(host.view)
      NSLayoutConstraint.activate([
        host.view.topAnchor.constraint(equalTo: topAnchor),
        host.view.bottomAnchor.constraint(equalTo: bottomAnchor),
        host.view.leadingAnchor.constraint(equalTo: leadingAnchor),
        host.view.trailingAnchor.constraint(equalTo: trailingAnchor),
      ])
      return
    }
#endif

    // Legacy UIKit path.
    tabBarVC.delegate = self
    tabBarVC.tabBar.isTranslucent = true
    tabBarVC.view.backgroundColor = .clear
    tabBarVC.view.translatesAutoresizingMaskIntoConstraints = false
    addSubview(tabBarVC.view)
    NSLayoutConstraint.activate([
      tabBarVC.view.topAnchor.constraint(equalTo: topAnchor),
      tabBarVC.view.bottomAnchor.constraint(equalTo: bottomAnchor),
      tabBarVC.view.leadingAnchor.constraint(equalTo: leadingAnchor),
      tabBarVC.view.trailingAnchor.constraint(equalTo: trailingAnchor),
    ])
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  // MARK: - Children

  @objc public func insertChild(_ view: UIView, at index: Int) {
#if compiler(>=6.2)
    if #available(iOS 26.0, tvOS 26.0, *) {
      let vc = TabContentViewController(contentView: view)
      if index >= model.children.count {
        model.children.append(vc)
      } else {
        model.children.insert(vc, at: index)
      }
      return
    }
#endif
    var vcs = tabBarVC.viewControllers ?? []
    let vc = TabContentViewController(contentView: view)
    if index >= vcs.count {
      vcs.append(vc)
    } else {
      vcs.insert(vc, at: index)
    }
    tabBarVC.setViewControllers(vcs, animated: false)
    applyTabBarItems()
    applySelectedKey()
  }

  @objc public func removeChild(at index: Int) {
#if compiler(>=6.2)
    if #available(iOS 26.0, tvOS 26.0, *) {
      guard index >= 0, index < model.children.count else { return }
      model.children.remove(at: index)
      return
    }
#endif
    var vcs = tabBarVC.viewControllers ?? []
    guard index >= 0, index < vcs.count else { return }
    vcs.remove(at: index)
    tabBarVC.setViewControllers(vcs, animated: false)
  }

  // MARK: - Props

  @objc public func setItems(_ items: [LiquidGlassTabItemData]) {
#if compiler(>=6.2)
    if #available(iOS 26.0, tvOS 26.0, *) {
      model.items = items
      return
    }
#endif
    self.items = items
    applyTabBarItems()
    applySelectedKey()
  }

  @objc public func setSelectedKey(_ key: String) {
#if compiler(>=6.2)
    if #available(iOS 26.0, tvOS 26.0, *) {
      model.selectedKey = key
      return
    }
#endif
    self.selectedKey = key
    applySelectedKey()
  }

  @objc public func setMinimizeBehavior(_ behavior: String) {
#if compiler(>=6.2)
    if #available(iOS 26.0, tvOS 26.0, *) {
      model.minimizeBehavior = behavior
      return
    }
#endif
    // UIKit tab bars don't support minimize-on-scroll; ignored.
  }

  @objc public func setEffectTintColor(_ color: UIColor?) {
#if compiler(>=6.2)
    if #available(iOS 26.0, tvOS 26.0, *) {
      hostingVC?.view.tintColor = color
      return
    }
#endif
    tabBarVC.tabBar.tintColor = color
    tabBarVC.view.tintColor = color
  }

  // MARK: - UIKit helpers

  private func applyTabBarItems() {
    let vcs = tabBarVC.viewControllers ?? []
    for (idx, vc) in vcs.enumerated() {
      guard idx < items.count else { break }
      let item = items[idx]
      let image: UIImage? = item.sfSymbol.isEmpty ? nil : UIImage(systemName: item.sfSymbol)
      let tabItem = UITabBarItem(title: item.title, image: image, tag: idx)
      tabItem.badgeValue = item.badge.isEmpty ? nil : item.badge
      vc.tabBarItem = tabItem
    }
  }

  private func applySelectedKey() {
    guard !selectedKey.isEmpty,
          let idx = items.firstIndex(where: { $0.key == selectedKey }) else {
      return
    }
    let vcs = tabBarVC.viewControllers ?? []
    if idx < vcs.count {
      tabBarVC.selectedIndex = idx
    }
  }

  // MARK: - UITabBarControllerDelegate

  public func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
    let idx = tabBarController.selectedIndex
    guard idx < items.count else { return }
    let key = items[idx].key
    onTabChange?(key as NSString)
  }
}
