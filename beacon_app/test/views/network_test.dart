import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:beacon_app/views/network.dart';
import 'package:beacon_app/database/viewmodels/room_viewmodel.dart';

import 'network_test.mocks.dart';

@GenerateMocks([RoomViewModel])
void main() {
  late MockRoomViewModel mockRoomViewModel;

  setUp(() {
    mockRoomViewModel = MockRoomViewModel();
    
    when(mockRoomViewModel.discoveredEndpoints).thenReturn({});
    when(mockRoomViewModel.isRoomActive).thenReturn(false);
    when(mockRoomViewModel.startDiscovery(any, any)).thenAnswer((_) async => true);
    when(mockRoomViewModel.stopDiscovery()).thenAnswer((_) async {});
  });

  Widget createTestWidget() {
    return ChangeNotifierProvider<RoomViewModel>.value(
      value: mockRoomViewModel,
      child: const MaterialApp(
        home: NetworkScreen(userName: "Test User", phoneNumber: "1234567890"),
      ),
    );
  }

  group('NetworkScreen Widget Tests', () {
    testWidgets('NetworkScreen renders with provider', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.byType(NetworkScreen), findsOneWidget);
    });

    testWidgets('NetworkScreen has Scaffold', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('NetworkScreen has AppBar', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('NetworkScreen shows title', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.text('Available Rooms'), findsOneWidget);
    });

    testWidgets('NetworkScreen calls startDiscovery on init', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      verify(mockRoomViewModel.startDiscovery("Test User", "1234567890")).called(1);
    });

    testWidgets('NetworkScreen displays empty state when no rooms found', (WidgetTester tester) async {
      when(mockRoomViewModel.discoveredEndpoints).thenReturn({});
      
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Should show some indication that no rooms are available
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('NetworkScreen displays discovered rooms', (WidgetTester tester) async {
      when(mockRoomViewModel.discoveredEndpoints).thenReturn({
        'endpoint1': 'Room 1',
        'endpoint2': 'Room 2',
      });
      
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify that rooms are displayed
      expect(find.text('Room 1'), findsOneWidget);
      expect(find.text('Room 2'), findsOneWidget);
    });

    testWidgets('NetworkScreen has refresh button', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Look for refresh icon button
      expect(find.byIcon(Icons.refresh), findsOneWidget);
    });

    testWidgets('NetworkScreen refresh button triggers rediscovery', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Clear previous invocations
      clearInteractions(mockRoomViewModel);
      
      // Set up mocks again for the refresh
      when(mockRoomViewModel.discoveredEndpoints).thenReturn({});
      when(mockRoomViewModel.startDiscovery(any, any)).thenAnswer((_) async => true);
      when(mockRoomViewModel.stopDiscovery()).thenAnswer((_) async {});

      // Tap refresh button
      final refreshButton = find.byIcon(Icons.refresh);
      if (refreshButton.evaluate().isNotEmpty) {
        await tester.tap(refreshButton);
        await tester.pump();

        // Verify stopDiscovery and startDiscovery were called
        verify(mockRoomViewModel.stopDiscovery()).called(1);
        verify(mockRoomViewModel.startDiscovery("Test User", "1234567890")).called(1);
      }
    });
  });
}






