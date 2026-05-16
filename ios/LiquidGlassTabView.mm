#import "LiquidGlassTabView.h"

#import <react/renderer/components/LiquidGlassViewSpec/ComponentDescriptors.h>
#import <react/renderer/components/LiquidGlassViewSpec/EventEmitters.h>
#import <react/renderer/components/LiquidGlassViewSpec/Props.h>
#import <react/renderer/components/LiquidGlassViewSpec/RCTComponentViewHelpers.h>

#import <React/UIView+React.h>

#import "RCTFabricComponentsPlugins.h"
#import "RCTConversions.h"

#if __has_include("LiquidGlass/LiquidGlass-Swift.h")
#import "LiquidGlass/LiquidGlass-Swift.h"
#else
#import "LiquidGlass-Swift.h"
#endif

using namespace facebook::react;

@interface LiquidGlassTabView () <RCTLiquidGlassTabViewViewProtocol>

@end

@implementation LiquidGlassTabView {
  LiquidGlassTabViewImpl *_view;
  BOOL _didSetupViewController;
}

+ (ComponentDescriptorProvider)componentDescriptorProvider
{
  return concreteComponentDescriptorProvider<LiquidGlassTabViewComponentDescriptor>();
}

// Fabric view recycling re-uses the native view across unrelated React trees,
// which leaves a stale UIViewController containment. Opt out.
+ (BOOL)shouldBeRecycled
{
  return NO;
}

- (instancetype)initWithFrame:(CGRect)frame
{
  if (self = [super initWithFrame:frame]) {
    static const auto defaultProps = std::make_shared<const LiquidGlassTabViewProps>();
    _props = defaultProps;

    _view = [[LiquidGlassTabViewImpl alloc] init];

    __weak LiquidGlassTabView *weakSelf = self;
    _view.onTabChange = ^(NSString *key) {
      LiquidGlassTabView *strongSelf = weakSelf;
      if (strongSelf == nil) {
        return;
      }
      const auto eventEmitter =
          std::static_pointer_cast<const LiquidGlassTabViewEventEmitter>(strongSelf->_eventEmitter);
      if (eventEmitter == nullptr) {
        return;
      }
      eventEmitter->onTabChange({ .key = std::string([key UTF8String]) });
    };

    self.contentView = _view;
  }

  return self;
}

- (void)didMoveToWindow
{
  [super didMoveToWindow];

  if (self.window == nil || _didSetupViewController) {
    return;
  }

  UIViewController *parentViewController = self.reactViewController;
  if (parentViewController == nil) {
    return;
  }

  _didSetupViewController = YES;
  UIViewController *hostingController = _view.hostingController;
  [parentViewController addChildViewController:hostingController];
  [hostingController didMoveToParentViewController:parentViewController];
}

- (void)dealloc
{
  if (!_didSetupViewController) {
    return;
  }
  UIViewController *hostingController = _view.hostingController;
  [hostingController willMoveToParentViewController:nil];
  [hostingController.view removeFromSuperview];
  [hostingController removeFromParentViewController];
}

- (void)updateProps:(Props::Shared const &)props oldProps:(Props::Shared const &)oldProps
{
  const auto &oldViewProps = *std::static_pointer_cast<LiquidGlassTabViewProps const>(_props);
  const auto &newViewProps = *std::static_pointer_cast<LiquidGlassTabViewProps const>(props);

  // The generated items struct has no equality operator, so diff element-wise.
  BOOL itemsChanged = oldViewProps.items.size() != newViewProps.items.size();
  if (!itemsChanged) {
    for (size_t i = 0; i < newViewProps.items.size(); i++) {
      const auto &o = oldViewProps.items[i];
      const auto &n = newViewProps.items[i];
      if (o.key != n.key || o.title != n.title || o.sfSymbol != n.sfSymbol ||
          o.badge != n.badge) {
        itemsChanged = YES;
        break;
      }
    }
  }
  if (itemsChanged) {
    NSMutableArray<LiquidGlassTabItemData *> *items = [NSMutableArray new];
    for (const auto &item : newViewProps.items) {
      [items addObject:[[LiquidGlassTabItemData alloc]
                           initWithKey:RCTNSStringFromString(item.key)
                                 title:RCTNSStringFromString(item.title)
                              sfSymbol:RCTNSStringFromString(item.sfSymbol)
                                 badge:RCTNSStringFromString(item.badge)]];
    }
    [_view setItems:items];
  }

  if (oldViewProps.selectedKey != newViewProps.selectedKey) {
    [_view setSelectedKey:RCTNSStringFromString(newViewProps.selectedKey)];
  }

  if (oldViewProps.minimizeBehavior != newViewProps.minimizeBehavior) {
    switch (newViewProps.minimizeBehavior) {
      case LiquidGlassTabViewMinimizeBehavior::Automatic:
        [_view setMinimizeBehavior:@"automatic"];
        break;
      case LiquidGlassTabViewMinimizeBehavior::Never:
        [_view setMinimizeBehavior:@"never"];
        break;
      case LiquidGlassTabViewMinimizeBehavior::OnScrollDown:
        [_view setMinimizeBehavior:@"onScrollDown"];
        break;
      case LiquidGlassTabViewMinimizeBehavior::OnScrollUp:
        [_view setMinimizeBehavior:@"onScrollUp"];
        break;
    }
  }

  if (oldViewProps.tintColor != newViewProps.tintColor) {
    [_view setEffectTintColor:RCTUIColorFromSharedColor(newViewProps.tintColor)];
  }

  [super updateProps:props oldProps:oldProps];
}

- (void)mountChildComponentView:(UIView<RCTComponentViewProtocol> *)childComponentView
                          index:(NSInteger)index
{
  [_view insertChild:childComponentView at:index];
}

- (void)unmountChildComponentView:(UIView<RCTComponentViewProtocol> *)childComponentView
                            index:(NSInteger)index
{
  [_view removeChildAt:index];
}

@end
