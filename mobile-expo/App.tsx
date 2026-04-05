import 'react-native-gesture-handler';
import { StatusBar } from 'expo-status-bar';
import { NavigationContainer } from '@react-navigation/native';
import { createBottomTabNavigator } from '@react-navigation/bottom-tabs';
import React, { useEffect, useMemo, useState } from 'react';
import {
  ActivityIndicator,
  Alert,
  FlatList,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  TouchableOpacity,
  View,
} from 'react-native';
import axios from 'axios';
import { SafeAreaProvider, SafeAreaView, useSafeAreaInsets } from 'react-native-safe-area-context';

type ServiceRequest = {
  id: number;
  title: string;
  summary: string;
  category: string;
  priority: string;
  status: string;
  assigned_to?: string | null;
};

type Dashboard = {
  total_requests: number;
  by_status: Record<string, number>;
  by_priority: Record<string, number>;
  open_sla_breaches: number;
};

const Tab = createBottomTabNavigator();
const API_BASE = 'http://10.16.134.25:8000';
const api = axios.create({ baseURL: API_BASE, timeout: 10000 });

function DashboardScreen() {
  const [loading, setLoading] = useState(true);
  const [data, setData] = useState<Dashboard | null>(null);

  const load = async () => {
    try {
      setLoading(true);
      const res = await api.get('/dashboard');
      setData(res.data as Dashboard);
    } catch {
      Alert.alert('Error', 'Unable to load dashboard. Check backend/API URL.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    void load();
  }, []);

  if (loading) return <ActivityIndicator style={styles.loader} size="large" />;

  return (
    <SafeAreaView style={styles.safeArea} edges={['top', 'left', 'right']}>
      <ScrollView contentContainerStyle={[styles.screen, styles.screenContent]} keyboardShouldPersistTaps="handled">
        <Text style={styles.heading}>Dashboard</Text>
        <View style={styles.cardRow}>
          <StatCard label="Total" value={String(data?.total_requests ?? 0)} />
          <StatCard label="SLA" value={String(data?.open_sla_breaches ?? 0)} />
        </View>
        <Text style={styles.sectionTitle}>By Status</Text>
        {Object.entries(data?.by_status ?? {}).map(([k, v]) => (
          <Text key={k} style={styles.lineItem}>{k}: {v}</Text>
        ))}
        <Text style={styles.sectionTitle}>By Priority</Text>
        {Object.entries(data?.by_priority ?? {}).map(([k, v]) => (
          <Text key={k} style={styles.lineItem}>{k}: {v}</Text>
        ))}
        <TouchableOpacity style={styles.button} onPress={() => void load()}>
          <Text style={styles.buttonText}>Refresh</Text>
        </TouchableOpacity>
      </ScrollView>
    </SafeAreaView>
  );
}

function RequestsScreen() {
  const [items, setItems] = useState<ServiceRequest[]>([]);
  const [loading, setLoading] = useState(true);

  const load = async () => {
    try {
      setLoading(true);
      const res = await api.get('/requests');
      setItems(res.data as ServiceRequest[]);
    } catch {
      Alert.alert('Error', 'Unable to load requests.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    void load();
  }, []);

  if (loading) return <ActivityIndicator style={styles.loader} size="large" />;

  return (
    <SafeAreaView style={styles.safeArea} edges={['top', 'left', 'right']}>
      <View style={styles.screen}>
        <Text style={styles.heading}>Requests</Text>
        <FlatList
          data={items}
          keyExtractor={(item) => String(item.id)}
          contentContainerStyle={{ gap: 10, paddingBottom: 20 }}
          renderItem={({ item }) => (
            <View style={styles.requestCard}>
              <Text style={styles.requestTitle}>#{item.id} {item.title}</Text>
              <Text style={styles.requestMeta}>{item.category} | {item.priority} | {item.status}</Text>
              <Text style={styles.requestSummary}>{item.summary}</Text>
            </View>
          )}
        />
        <TouchableOpacity style={styles.button} onPress={() => void load()}>
          <Text style={styles.buttonText}>Reload</Text>
        </TouchableOpacity>
      </View>
    </SafeAreaView>
  );
}

function CreateScreen() {
  const [title, setTitle] = useState('');
  const [description, setDescription] = useState('');
  const [location, setLocation] = useState('');
  const [busy, setBusy] = useState(false);
  const canSubmit = useMemo(() => title.trim() && description.trim() && location.trim(), [title, description, location]);

  const submit = async () => {
    try {
      setBusy(true);
      const res = await api.post('/requests', {
        title,
        description,
        category: 'AUTO',
        priority: 'AUTO',
        location,
        timestamp: new Date().toISOString(),
      });
      Alert.alert('Success', `Request #${res.data.id} created`);
      setTitle('');
      setDescription('');
      setLocation('');
    } catch (e: any) {
      const msg = e?.response?.data?.detail ?? 'Unable to create request';
      Alert.alert('Error', String(msg));
    } finally {
      setBusy(false);
    }
  };

  return (
    <SafeAreaView style={styles.safeArea} edges={['top', 'left', 'right']}>
      <ScrollView contentContainerStyle={[styles.screen, styles.screenContent]} keyboardShouldPersistTaps="handled">
        <Text style={styles.heading}>Create Request</Text>
        <TextInput style={styles.input} placeholder="Title" value={title} onChangeText={setTitle} />
        <TextInput
          style={[styles.input, styles.textArea]}
          placeholder="Description"
          multiline
          value={description}
          onChangeText={setDescription}
        />
        <TextInput style={styles.input} placeholder="Location" value={location} onChangeText={setLocation} />
        <TouchableOpacity
          style={[styles.button, !canSubmit || busy ? styles.buttonDisabled : null]}
          disabled={!canSubmit || busy}
          onPress={() => void submit()}
        >
          <Text style={styles.buttonText}>{busy ? 'Creating...' : 'Create'}</Text>
        </TouchableOpacity>
        <Text style={styles.hint}>API URL: {API_BASE}</Text>
      </ScrollView>
    </SafeAreaView>
  );
}

function StatCard({ label, value }: { label: string; value: string }) {
  return (
    <View style={styles.statCard}>
      <Text style={styles.statValue}>{value}</Text>
      <Text style={styles.statLabel}>{label}</Text>
    </View>
  );
}

export default function App() {
  return (
    <SafeAreaProvider>
      <AppShell />
    </SafeAreaProvider>
  );
}

function AppShell() {
  const insets = useSafeAreaInsets();

  return (
    <NavigationContainer>
      <StatusBar style="dark" />
      <Tab.Navigator
        screenOptions={{
          headerShown: false,
          tabBarStyle: {
            paddingBottom: Math.max(insets.bottom, 8),
            height: 60 + Math.max(insets.bottom, 8),
          },
        }}
      >
        <Tab.Screen name="Dashboard" component={DashboardScreen} />
        <Tab.Screen name="Requests" component={RequestsScreen} />
        <Tab.Screen name="Create" component={CreateScreen} />
      </Tab.Navigator>
    </NavigationContainer>
  );
}

const styles = StyleSheet.create({
  safeArea: { flex: 1, backgroundColor: '#f4f8fb' },
  screen: { flex: 1, paddingHorizontal: 16, paddingTop: 12, backgroundColor: '#f4f8fb' },
  screenContent: { paddingBottom: 16 },
  loader: { flex: 1, justifyContent: 'center' },
  heading: { fontSize: 24, fontWeight: '700', marginTop: 4, marginBottom: 14, color: '#0f172a' },
  sectionTitle: { fontSize: 16, fontWeight: '700', marginTop: 16, marginBottom: 8 },
  lineItem: { fontSize: 14, color: '#334155', marginBottom: 4 },
  cardRow: { flexDirection: 'row', gap: 10 },
  statCard: {
    flex: 1,
    backgroundColor: '#ffffff',
    borderRadius: 12,
    padding: 14,
    borderWidth: 1,
    borderColor: '#dbe4ef',
  },
  statValue: { fontSize: 24, fontWeight: '700', color: '#0f766e' },
  statLabel: { fontSize: 12, color: '#475569' },
  requestCard: {
    backgroundColor: '#ffffff',
    borderRadius: 12,
    padding: 12,
    borderWidth: 1,
    borderColor: '#dbe4ef',
  },
  requestTitle: { fontSize: 15, fontWeight: '700', color: '#0f172a' },
  requestMeta: { fontSize: 12, color: '#0f766e', marginTop: 4 },
  requestSummary: { fontSize: 13, color: '#334155', marginTop: 8 },
  input: {
    backgroundColor: '#ffffff',
    borderWidth: 1,
    borderColor: '#dbe4ef',
    borderRadius: 10,
    padding: 12,
    marginBottom: 10,
  },
  textArea: { minHeight: 110, textAlignVertical: 'top' },
  button: {
    backgroundColor: '#0f766e',
    borderRadius: 10,
    paddingVertical: 12,
    alignItems: 'center',
    marginTop: 4,
  },
  buttonDisabled: { opacity: 0.5 },
  buttonText: { color: '#fff', fontWeight: '700' },
  hint: { marginTop: 10, color: '#64748b', fontSize: 12 },
});
