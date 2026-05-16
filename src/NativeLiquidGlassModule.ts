import { TurboModuleRegistry, type TurboModule } from 'react-native';

type LiquidGlassModuleConstants = {
  /** True when iOS 26+ liquid glass APIs (UIGlassEffect / SwiftUI TabView) work. */
  isLiquidGlassSupported: boolean;
  /**
   * True when the "previous liquid glass" fallback is available — UIBlurEffect
   * materials and UITabBarController. Effectively any iOS 13+ runtime.
   */
  isLegacyGlassSupported: boolean;
};

export interface Spec extends TurboModule {
  getConstants(): LiquidGlassModuleConstants;
}

export default TurboModuleRegistry.getEnforcing<Spec>(
  'NativeLiquidGlassModule'
);
