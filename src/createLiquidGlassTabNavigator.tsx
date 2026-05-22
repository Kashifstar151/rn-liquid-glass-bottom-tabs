import { StyleSheet, View, type ColorValue } from 'react-native';
import {
  CommonActions,
  createNavigatorFactory,
  type DefaultNavigatorOptions,
  type ParamListBase,
  type TabActionHelpers,
  type TabNavigationState,
  TabRouter,
  type TabRouterOptions,
  useNavigationBuilder,
} from '@react-navigation/native';
import { LiquidGlassTabView } from './LiquidGlassTabView';

/**
 * Options each screen can set via `<Tab.Screen options={{ ... }} />`.
 * Bar-wide options (tabBarTintColor, tabBarMinimizeBehavior) should be set
 * on the navigator's `screenOptions` so every screen agrees on the value;
 * the focused screen's value wins if they differ.
 */
export type LiquidGlassTabNavigationOptions = {
  /** Tab label. Falls back to the route name. */
  title?: string;
  /** SF Symbol name for the tab icon (iOS 26). */
  sfSymbol?: string;
  /** Badge text shown on the tab. */
  badge?: string;
  /** Selected-tab tint color. Bar-wide — read from the focused route. */
  tabBarTintColor?: ColorValue;
  /** Scroll-driven minimize behavior. iOS 26 only; ignored on the fallback. */
  tabBarMinimizeBehavior?:
    | 'automatic'
    | 'never'
    | 'onScrollDown'
    | 'onScrollUp';
};

export type LiquidGlassTabNavigationEventMap = {
  /** Fired when the user taps a tab. Preventable to block navigation. */
  tabPress: { data: undefined; canPreventDefault: true };
};

type Props = DefaultNavigatorOptions<
  ParamListBase,
  string | undefined,
  TabNavigationState<ParamListBase>,
  LiquidGlassTabNavigationOptions,
  LiquidGlassTabNavigationEventMap,
  unknown
> &
  TabRouterOptions;

function LiquidGlassTabNavigator({
  id,
  initialRouteName,
  children,
  layout,
  screenListeners,
  screenOptions,
}: Props) {
  const { state, descriptors, navigation, NavigationContent } =
    useNavigationBuilder<
      TabNavigationState<ParamListBase>,
      TabRouterOptions,
      TabActionHelpers<ParamListBase>,
      LiquidGlassTabNavigationOptions,
      LiquidGlassTabNavigationEventMap
    >(TabRouter, {
      id,
      initialRouteName,
      children,
      layout,
      screenListeners,
      screenOptions,
    });

  const tabs = state.routes.map((route) => {
    const { options } = descriptors[route.key]!;
    return {
      key: route.key,
      title: options.title ?? route.name,
      sfSymbol: options.sfSymbol ?? '',
      badge: options.badge ?? '',
    };
  });

  const selectedKey = state.routes[state.index]!.key;
  const focusedOptions = descriptors[selectedKey]!.options;

  return (
    <NavigationContent>
      <LiquidGlassTabView
        style={styles.container}
        tabs={tabs}
        selectedKey={selectedKey}
        tintColor={focusedOptions.tabBarTintColor}
        minimizeBehavior={focusedOptions.tabBarMinimizeBehavior}
        onTabChange={(key) => {
          const route = state.routes.find((r) => r.key === key);
          if (route == null) {
            return;
          }

          const isFocused = key === selectedKey;
          const event = navigation.emit({
            type: 'tabPress',
            target: key,
            canPreventDefault: true,
          });

          if (!isFocused && !event.defaultPrevented) {
            navigation.dispatch({
              ...CommonActions.navigate({ name: route.name, merge: true }),
              target: state.key,
            });
          }
        }}
      >
        {state.routes.map((route) => (
          <View key={route.key} style={styles.screen}>
            {descriptors[route.key]!.render()}
          </View>
        ))}
      </LiquidGlassTabView>
    </NavigationContent>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  screen: {
    flex: 1,
  },
});

/**
 * A React Navigation tab navigator backed by the native iOS 26 liquid glass
 * tab bar. Drop-in replacement for `createBottomTabNavigator`.
 */
export const createLiquidGlassTabNavigator = createNavigatorFactory(
  LiquidGlassTabNavigator
);
