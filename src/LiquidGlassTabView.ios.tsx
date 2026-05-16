import React, { Children } from 'react';
import { StyleSheet, View } from 'react-native';
import LiquidGlassTabViewNative from './LiquidGlassTabViewNativeComponent';
import {
  isLegacyGlassSupported,
  isLiquidGlassSupported,
} from './isLiquidGlassSupported';
import {
  LiquidGlassTabView as LiquidGlassTabViewFallback,
  type LiquidGlassTabViewProps,
  type LiquidGlassTabViewItem,
} from './LiquidGlassTabViewFallback';

export type { LiquidGlassTabViewProps, LiquidGlassTabViewItem };

/**
 * Three-tier rendering:
 *   1. iOS 26+ → SwiftUI `TabView` with the liquid glass tab bar.
 *   2. iOS < 26 → UIKit `UITabBarController` with the translucent system bar
 *      ("previous liquid glass" look). Native impl picks this at runtime.
 *   3. No glass support (e.g. tvOS without translucent tabs) → JS fallback.
 */
export const LiquidGlassTabView: React.FC<LiquidGlassTabViewProps> = ({
  tabs,
  selectedKey,
  onTabChange,
  tintColor,
  minimizeBehavior = 'automatic',
  style,
  children,
}) => {
  if (!isLiquidGlassSupported && !isLegacyGlassSupported) {
    return (
      <LiquidGlassTabViewFallback
        tabs={tabs}
        selectedKey={selectedKey}
        onTabChange={onTabChange}
        tintColor={tintColor}
        minimizeBehavior={minimizeBehavior}
        style={style}
      >
        {children}
      </LiquidGlassTabViewFallback>
    );
  }

  return (
    <LiquidGlassTabViewNative
      style={[styles.container, style]}
      items={tabs.map((tab) => ({
        key: tab.key,
        title: tab.title,
        sfSymbol: tab.sfSymbol ?? '',
        badge: tab.badge ?? '',
      }))}
      selectedKey={selectedKey}
      tintColor={tintColor}
      minimizeBehavior={minimizeBehavior}
      onTabChange={(event) => onTabChange(event.nativeEvent.key)}
    >
      {/*
        Each child must fill the whole tab view. Without absolute fill, the
        native view's Yoga node lays the N screens out in a column, giving
        each only 1/N of the height.
      */}
      {Children.map(children, (child, index) => (
        <View key={index} style={StyleSheet.absoluteFill}>
          {child}
        </View>
      ))}
    </LiquidGlassTabViewNative>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
});
