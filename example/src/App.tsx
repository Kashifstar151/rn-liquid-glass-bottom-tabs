import { StyleSheet, Text, View } from 'react-native';
import { LiquidGlassTabView } from 'rn-liquid-glass-bottom-tabs';
import { useState } from 'react';

const TABS = [
  { key: 'analytics', title: 'Analytics', sfSymbol: 'house.fill' },
  { key: 'searching', title: 'Searching', sfSymbol: 'magnifyingglass' },
  { key: 'profile', title: 'Profile', sfSymbol: 'person.crop.circle.fill' },
  { key: 'setting', title: 'Settings', sfSymbol: 'gearshape.fill' },
];

// Distinct background per tab so it's obvious which screen is shown, plus a
// fixed-size box at the top to verify React Native's flex layout is applied
// (a 120pt box must stay 120pt, not stretch to fill).
const SCREENS = [
  { bg: '#1e3a8a', label: 'Analytics' },
  { bg: '#9d174d', label: 'Searching' },
  { bg: '#065f46', label: 'Profile' },
  { bg: '#7c2d12', label: 'Settings' },
];

function DemoScreen({ bg, label }: { bg: string; label: string }) {
  return (
    <View collapsable={false} style={[styles.flex, { backgroundColor: bg }]}>
      <View style={demoStyles.markerBox}>
        <Text style={demoStyles.markerText}>120pt box</Text>
      </View>
      <Text style={demoStyles.screenTitle}>{label}</Text>
      <Text style={demoStyles.screenBody}>
        If layout works, the bar above is exactly 120pt tall and this text sits
        below it — not stretched to fill.
      </Text>
    </View>
  );
}

const demoStyles = StyleSheet.create({
  markerBox: {
    height: 120,
    backgroundColor: 'rgba(255,255,255,0.25)',
    alignItems: 'center',
    justifyContent: 'center',
    marginTop: 80,
  },
  markerText: { color: 'white', fontSize: 22, fontWeight: '700' },
  screenTitle: {
    color: 'white',
    fontSize: 32,
    fontWeight: '800',
    margin: 20,
  },
  screenBody: { color: 'white', fontSize: 16, marginHorizontal: 20 },
});

export default function App() {
  const [selectedKey, setSelectedKey] = useState('analytics');

  return (
    <LiquidGlassTabView
      style={styles.flex}
      tabs={TABS}
      selectedKey={selectedKey}
      onTabChange={setSelectedKey}
    >
      {SCREENS.map((screen) => (
        <DemoScreen key={screen.label} bg={screen.bg} label={screen.label} />
      ))}
    </LiquidGlassTabView>
  );
}

const styles = StyleSheet.create({
  flex: {
    flex: 1,
  },
});
