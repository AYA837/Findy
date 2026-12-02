import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_ensia/screens/communities/browseScreen.dart';
import 'package:hello_ensia/screens/communities/reported_item.dart';
import 'package:hello_ensia/screens/home/homePage.dart' hide AppColors;
import 'package:hello_ensia/profile/profile_screen.dart' hide ItemStatus;

void main() {
  testWidgets('found item opens the shared found details page', (tester) async {
    final item = ReportedItem(
      id: 'found-test',
      title: 'Car keys with red tag',
      category: ItemCategory.keys,
      location: 'Cafeteria',
      reportedAt: DateTime(2026, 12, 1),
      status: ItemStatus.found,
      description: 'Kept safe by the finder.',
      contactName: 'Sam Miller',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: CommunityBrowsePage(lostItems: const [], foundItems: [item]),
      ),
    );
    await tester.ensureVisible(find.text(item.title));
    await tester.tap(find.text(item.title));
    await tester.pumpAndSettle();

    expect(find.text('Found item'), findsOneWidget);
    expect(find.text(item.title), findsOneWidget);
    expect(find.text('Found at Cafeteria'), findsOneWidget);
    expect(find.text(item.description!), findsOneWidget);
    expect(find.text('Message the finder'), findsOneWidget);
  });

  testWidgets('lost item opens the shared lost details page', (tester) async {
    final item = ReportedItem(
      id: 'lost-test',
      title: 'Blue phone',
      category: ItemCategory.phones,
      location: 'Library',
      reportedAt: DateTime(2026, 12, 1),
      status: ItemStatus.lost,
      contactName: 'Taylor Jones',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: CommunityBrowsePage(lostItems: [item], foundItems: const []),
      ),
    );
    await tester.tap(find.text(item.title));
    await tester.pumpAndSettle();

    expect(find.text('Lost item'), findsOneWidget);
    expect(find.text('Lost at Library'), findsOneWidget);
    expect(find.text('Message the reporter'), findsOneWidget);
  });

  testWidgets('joining a community opens its own browse data', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.drag(find.byType(ListView).first, const Offset(0, -1200));
    await tester.pumpAndSettle();

    final joinButton = find.widgetWithText(OutlinedButton, 'Join').last;
    await tester.ensureVisible(joinButton);
    await tester.tap(joinButton);
    await tester.pumpAndSettle();

    expect(find.text('CyberParc'), findsOneWidget);
    expect(find.text('USB flash drive'), findsOneWidget);
    expect(find.text('Laptop charger'), findsOneWidget);
    expect(find.text('Car keys, red tag'), findsNothing);
  });

  testWidgets('opening a joined community opens its own browse data', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.drag(find.byType(ListView).first, const Offset(0, -350));
    await tester.pumpAndSettle();

    final openButton = find.widgetWithText(ElevatedButton, 'Open').last;
    await tester.ensureVisible(openButton);
    await tester.tap(openButton);
    await tester.pumpAndSettle();

    expect(find.text('Train Station EL Djamiaa'), findsOneWidget);
    expect(find.text('Blue travel bag'), findsOneWidget);
    expect(find.text('Black umbrella'), findsOneWidget);
    expect(find.text('Black leather wallet'), findsNothing);
  });

  testWidgets('profile found items open details without finder names', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
    await tester.scrollUntilVisible(
      find.text('Black wallet'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Black wallet'));
    await tester.pumpAndSettle();

    expect(find.text('Found item'), findsOneWidget);
    expect(find.text('Black wallet'), findsOneWidget);
    expect(find.text('Finder name'), findsNothing);
    expect(find.text('Message the finder'), findsNothing);
  });

  testWidgets('profile lost items open details without reporter names', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
    await tester.scrollUntilVisible(
      find.text('Blue headphones'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Blue headphones'));
    await tester.pumpAndSettle();

    expect(find.text('Lost item'), findsOneWidget);
    expect(find.text('Blue headphones'), findsOneWidget);
    expect(find.text('Reporter name'), findsNothing);
    expect(find.text('Message the reporter'), findsNothing);
  });

  testWidgets('profile see-all pages show the correct items and return', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));

    await tester.scrollUntilVisible(
      find.text('Your posted items'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('See all').first);
    await tester.pumpAndSettle();

    expect(find.text('Your posted items'), findsOneWidget);
    expect(find.text('Black wallet'), findsOneWidget);
    expect(find.text('Silver keys'), findsOneWidget);
    expect(find.text('Blue headphones'), findsNothing);

    await tester.tap(find.byTooltip('Back to profile'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Your lost items'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('See all').last);
    await tester.pumpAndSettle();

    expect(find.text('Your lost items'), findsOneWidget);
    expect(find.text('Blue headphones'), findsOneWidget);
    expect(find.text('Student ID card'), findsOneWidget);
    expect(find.text('Black wallet'), findsNothing);
  });
}
