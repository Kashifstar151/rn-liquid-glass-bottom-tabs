import {
  codegenNativeComponent,
  type ViewProps,
  type ColorValue,
  type CodegenTypes,
} from 'react-native';

/**
 * A single tab in the native tab bar.
 * `sfSymbol` and `badge` are required at the native layer — pass an empty
 * string for "none". The JS wrapper fills these defaults.
 */
export interface NativeTabItem {
  key: string;
  title: string;
  sfSymbol: string;
  badge: string;
}

export interface NativeProps extends ViewProps {
  /**
   * Ordered list of tabs. The Nth child of the component is rendered as the
   * content of the Nth item.
   */
  items: ReadonlyArray<NativeTabItem>;
  /**
   * Key of the currently selected tab. Controlled.
   */
  selectedKey: string;
  /**
   * Tint color applied to the selected tab item.
   */
  tintColor?: ColorValue;
  /**
   * How the tab bar minimizes on scroll (iOS 26+).
   *
   * Defaults to 'automatic'.
   */
  minimizeBehavior?: CodegenTypes.WithDefault<
    'automatic' | 'never' | 'onScrollDown' | 'onScrollUp',
    'automatic'
  >;
  /**
   * Fired when the user selects a different tab.
   */
  onTabChange?: CodegenTypes.DirectEventHandler<{ key: string }>;
}

export default codegenNativeComponent<NativeProps>('LiquidGlassTabView');
