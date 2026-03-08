import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:star_war_game/main.dart';

void main() {
  testWidgets('StarWarApp launches correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const StarWarApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
