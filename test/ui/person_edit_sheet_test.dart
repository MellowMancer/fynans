import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/person.dart';
import 'package:fynans/ui/theme/app_theme.dart';
import 'package:fynans/ui/widgets/person_edit_sheet.dart';
import 'package:fynans/use_cases/person_actions.dart';

void main() {
  testWidgets('a spelling typed but not added with + is saved', (tester) async {
    const person = Person(
      key: 'rahul',
      name: 'Rahul',
      type: PersonType.person,
      aliases: {'RAHUL'},
      spellings: ['RAHUL'],
      count: 1,
      spent: 0,
      received: 0,
      isFrequent: false,
    );
    PersonEdit? edit;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => edit = await showModalBottomSheet<PersonEdit>(
            context: context,
            isScrollControlled: true,
            builder: (_) => const PersonEditSheet(person: person),
          ),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextField, 'Add a spelling'), 'Rahul S');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(edit?.added, {'Rahul S'});
  });
}
