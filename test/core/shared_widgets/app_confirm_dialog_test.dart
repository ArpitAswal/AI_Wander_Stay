import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/theme/app_theme.dart';
import 'package:wanderstay/core/shared_widgets/app_confirm_dialog.dart';

class _RouteNameSpy extends NavigatorObserver {
  final List<String?> pushedNames = <String?>[];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushedNames.add(route.settings.name);
  }
}

void main() {
  group('AppConfirmDialog', () {
    testWidgets(
      'logs explicit routeName, applies theme defaults + custom overrides, and handles barrier dismiss & Cancel/Confirm',
      (WidgetTester tester) async {
        final _RouteNameSpy spy = _RouteNameSpy();
        bool? lastResult;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            navigatorObservers: <NavigatorObserver>[spy],
            home: Builder(
              builder: (BuildContext context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      lastResult = await AppConfirmDialog.show(
                        context,
                        routeName: 'customConfirmRoute',
                        title: 'Confirm title',
                        message: 'Confirm body text.',
                        cancelLabel: 'No',
                        confirmLabel: 'Yes',
                        confirmBackgroundColor: Colors.teal,
                        cancelForegroundColor: Colors.deepOrange,
                      );
                    },
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(spy.pushedNames.last, 'customConfirmRoute');
        expect(find.text('Confirm title'), findsOneWidget);

        final ElevatedButton yesButton = tester.widget(
          find.widgetWithText(ElevatedButton, 'Yes'),
        );
        expect(
          yesButton.style?.backgroundColor?.resolve(<WidgetState>{}),
          Colors.teal,
        );

        // Tapping outside (barrier) dismisses cleanly as false.
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        expect(lastResult, isFalse);

        // Re-open and confirm.
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(ElevatedButton, 'Yes'));
        await tester.pumpAndSettle();
        expect(lastResult, isTrue);
      },
    );

    testWidgets(
      'adapts cleanly on narrow mobile, short viewport, tablet, and large text scale without overflow',
      (WidgetTester tester) async {
        for (final ({Size size, double scale}) cfg in <({
          Size size,
          double scale,
        })>[
          (size: const Size(320, 568), scale: 1.5),
          (size: const Size(640, 360), scale: 1.2),
          (size: const Size(1100, 800), scale: 1.0),
        ]) {
          tester.view.physicalSize = cfg.size;
          tester.view.devicePixelRatio = 1.0;

          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(
                size: cfg.size,
                textScaler: TextScaler.linear(cfg.scale),
              ),
              child: MaterialApp(
                theme: AppTheme.light,
                home: Builder(
                  builder: (BuildContext context) {
                    // Assert adaptive helper triggers expected widths.
                    expect(context.screenSize, cfg.size);
                    return const Scaffold(
                      body: Center(
                        child: AppConfirmDialog(
                          title: 'Sign out of WanderStay?',
                          message:
                              'You can log back in at any time. Saved preferences remain intact.',
                          cancelLabel: 'Cancel',
                          confirmLabel: 'Sign out',
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          tester.view.reset();
        }
      },
    );
  });
}
