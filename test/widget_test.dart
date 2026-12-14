import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_list11flu/main.dart';

void main() {
  const emptyMessage = 'Задач пока нет. Нажмите +, чтобы добавить задачу.';

  Future<void> openApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
  }

  Future<void> addTask(WidgetTester tester, String title) async {
    await tester.tap(find.byTooltip('Новая задача'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), title);
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
  }

  testWidgets('Empty list shows a message and new tasks appear first', (
    tester,
  ) async {
    await openApp(tester);
    expect(find.text(emptyMessage), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNothing);

    await addTask(tester, 'Купить продукты');
    expect(find.text(emptyMessage), findsNothing);
    await addTask(tester, 'Сделать домашнее задание');
    await addTask(tester, 'Пойти в спортзал');

    final titles = tester
        .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
        .map((tile) => (tile.title! as Text).data)
        .toList();
    expect(titles, [
      'Пойти в спортзал',
      'Сделать домашнее задание',
      'Купить продукты',
    ]);
    expect(find.text('Мои задачи'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Completion belongs to its task and the summary stays fixed', (
    tester,
  ) async {
    await openApp(tester);
    final initialProgress = tester
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
        .value;

    await addTask(tester, 'Задача');
    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    expect(tester.widget<Checkbox>(find.byType(Checkbox).first).value, isTrue);

    await addTask(tester, 'Задача');
    expect(tester.widget<Checkbox>(find.byType(Checkbox).first).value, isFalse);
    expect(tester.widget<Checkbox>(find.byType(Checkbox).at(1)).value, isTrue);
    expect(find.text('1 из 4 выполнено'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      initialProgress,
    );
  });

  testWidgets('Choose a date and return the entered title to the list', (
    tester,
  ) async {
    await openApp(tester);
    await tester.tap(find.byTooltip('Новая задача'));
    await tester.pumpAndSettle();
    expect(find.text('14 сентября 2026'), findsOneWidget);

    await tester.tap(find.text('14 сентября 2026'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('15').last);
    await tester.tap(find.text('ОК'));
    await tester.pumpAndSettle();
    expect(find.text('15 сентября 2026'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '  Купить продукты  ');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Мои задачи'), findsOneWidget);
    expect(find.text('Купить продукты'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Empty names are rejected and back does not add a task', (
    tester,
  ) async {
    await openApp(tester);
    await tester.tap(find.byTooltip('Новая задача'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '   ');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Введите название задачи'), findsWidgets);
    expect(find.text('Новая задача'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Не сохранять');
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(find.byType(CheckboxListTile), findsNothing);
    expect(find.text(emptyMessage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Form fits a small screen with the keyboard open', (
    tester,
  ) async {
    await openApp(tester);
    tester.view.physicalSize = const Size(320, 568);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Новая задача'));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(find.text('Сохранить').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
