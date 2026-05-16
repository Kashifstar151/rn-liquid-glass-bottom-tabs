#import "LiquidGlassModule.h"

@implementation LiquidGlassModule {
  facebook::react::ModuleConstants<JS::NativeLiquidGlassModule::Constants> _constants;
}

- (void)initialize
{
  // `isLegacyGlassSupported` is true on every iOS version we run on — the
  // "previous liquid glass" fallback (UIBlurEffect / UITabBarController) is
  // available since iOS 13/15. We surface it as a constant so the JS layer
  // can reason about a 3-tier fallback uniformly with Android.
#if (defined(__IPHONE_OS_VERSION_MAX_ALLOWED) && __IPHONE_OS_VERSION_MAX_ALLOWED >= 260000) || \
    (defined(__TV_OS_VERSION_MAX_ALLOWED) && __TV_OS_VERSION_MAX_ALLOWED >= 260000)
  if (@available(iOS 26.0, tvOS 26.0, *)) {
    NSDictionary *infoPlist = [[NSBundle mainBundle] infoDictionary];
    BOOL requiresDesignCompatibility = [infoPlist[@"UIDesignRequiresCompatibility"] boolValue];

    _constants = facebook::react::typedConstants<JS::NativeLiquidGlassModule::Constants>({
      .isLiquidGlassSupported = !requiresDesignCompatibility,
      .isLegacyGlassSupported = YES
    });

    return;
  }
#endif

  _constants = facebook::react::typedConstants<JS::NativeLiquidGlassModule::Constants>({
    .isLiquidGlassSupported = NO,
    .isLegacyGlassSupported = YES
  });
}

- (facebook::react::ModuleConstants<JS::NativeLiquidGlassModule::Constants>)constantsToExport
{
  return (facebook::react::ModuleConstants<JS::NativeLiquidGlassModule::Constants>)[self getConstants];
}

+ (NSString *)moduleName {
  return @"NativeLiquidGlassModule";
}


- (facebook::react::ModuleConstants<JS::NativeLiquidGlassModule::Constants>)getConstants
{
  return _constants;
}

- (std::shared_ptr<facebook::react::TurboModule>)getTurboModule:(const facebook::react::ObjCTurboModule::InitParams &)params {
  return std::make_shared<facebook::react::NativeLiquidGlassModuleSpecJSI>(params);
}

@end
