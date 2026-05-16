import React, { Children } from 'react';
import {
  Pressable,
  StyleSheet,
  Text,
  View,
  type ColorValue,
  type StyleProp,
  type ViewStyle,
} from 'react-native';

export type LiquidGlassTabViewItem = {
  key: string;
  /** Tab label. */
  title: string;
  /** SF Symbol name — used by the native tab bar, ignored by the fallback. */
  sfSymbol?: string;
  /** Badge text shown on the tab. */
  badge?: string;
};

export type LiquidGlassTabViewProps = {
  /** Ordered list of tabs. The Nth child renders as the Nth tab's content. */
  tabs: LiquidGlassTabViewItem[];
  /** Key of the selected tab. Controlled. */
  selectedKey: string;
  /** Called with the key of the newly selected tab. */
  onTabChange: (key: string) => void;
  /** Tint color of the selected tab. */
  tintColor?: ColorValue;
  /** How the tab bar minimizes on scroll. Native (iOS 26) only. */
  minimizeBehavior?: 'automatic' | 'never' | 'onScrollDown' | 'onScrollUp';
  style?: StyleProp<ViewStyle>;
  children?: React.ReactNode;
};

/**
 * Plain JS tab view used on Android and on iOS versions without liquid glass.
 * Renders the active child over a simple bottom tab bar.
 */
export const LiquidGlassTabView: React.FC<LiquidGlassTabViewProps> = ({
  tabs,
  selectedKey,
  onTabChange,
  tintColor = '#007AFF',
  style,
  children,
}) => {
  const childArray = Children.toArray(children);
  const activeIndex = Math.max(
    tabs.findIndex((t) => t.key === selectedKey),
    0
  );

  return (
    <View style={[styles.container, style]}>
      <View style={styles.content}>{childArray[activeIndex] ?? null}</View>
      <View style={styles.bar}>
        {tabs.map((tab) => {
          const isActive = tab.key === selectedKey;
          return (
            <Pressable
              key={tab.key}
              accessibilityRole="tab"
              accessibilityState={{ selected: isActive }}
              onPress={() => onTabChange(tab.key)}
              style={styles.tab}
            >
              <Text
                style={[
                  styles.label,
                  isActive && { color: tintColor as string },
                ]}
              >
                {tab.title}
              </Text>
              {tab.badge ? (
                <View style={styles.badge}>
                  <Text style={styles.badgeText}>{tab.badge}</Text>
                </View>
              ) : null}
            </Pressable>
          );
        })}
      </View>
    </View>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  content: {
    flex: 1,
  },
  bar: {
    flexDirection: 'row',
    borderTopWidth: StyleSheet.hairlineWidth,
    borderTopColor: 'rgba(0,0,0,0.2)',
    backgroundColor: 'rgba(255,255,255,0.92)',
    paddingBottom: 24,
    paddingTop: 8,
  },
  tab: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    paddingVertical: 4,
  },
  label: {
    fontSize: 12,
    fontWeight: '600',
    color: '#8E8E93',
  },
  badge: {
    position: 'absolute',
    top: 0,
    right: '30%',
    minWidth: 16,
    height: 16,
    borderRadius: 8,
    paddingHorizontal: 4,
    backgroundColor: '#FF3B30',
    alignItems: 'center',
    justifyContent: 'center',
  },
  badgeText: {
    color: 'white',
    fontSize: 10,
    fontWeight: '700',
  },
});
