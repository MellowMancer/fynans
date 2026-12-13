import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/person.dart';
import 'package:fynans/ui/theme/app_theme.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/ui/widgets/person_card.dart';

void main() {
  testWidgets('money received shows green and money spent shows plain',
      (tester) async {
    const person = Person(
      key: 'rahul sharma',
      name: 'Rahul Sharma',
      type: PersonType.person,
      aliases: {'RAHUL SHARMA', 'Rahul S'},
      spellings: ['RAHUL SHARMA', 'Rahul S'],
      count: 4,
      spent: 3200,
      received: 1500,
      isFrequent: true,
    );
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: SingleChildScrollView(
          child: PersonCard(person: person, onEdit: () {}),
        ),
      ),
    ));

    final tiles = tester.widgetList<AppMetricTile>(find.byType(AppMetricTile));
    expect(tiles.map((t) => (t.label, t.amount, t.tone)), [
      ('Received', 1500.0, MoneyTone.positive),
      ('Spent', 3200.0, MoneyTone.neutral),
    ]);
    expect(tester.takeException(), isNull, reason: 'the card fits');
  });
}
