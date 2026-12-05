# Flutter testing

| Level | Use it for | Location |
| --- | --- | --- |
| Unit | Model transformations, repository behavior, and view-model state transitions. | `test/` |
| Widget | Rendering, user interaction, accessibility semantics, and screen behavior under different states. | `test/` |
| Integration | Critical flows that depend on real app wiring, platform plugins, or device behavior. | `integration_test/` |

- Mirror the feature layout under `test/` and name test files `*_test.dart`. Assert visible outcomes, returned data, or published state.
- Inject fakes at network, storage, plugin, and time boundaries when they are outside the behavior under test. Use controlled futures or streams for async scenarios instead of wall-clock sleeps. In widget tests, pump the frame or duration the UI needs. An indeterminate animation can keep `pumpAndSettle()` waiting.
- For a regression, exercise the behavior at the lowest reliable level. For example, test failure and retry in a view model with a fake repository, and use a widget test when the regression is how the retry control is displayed or invoked.
- From the Flutter package root, run `flutter test test/path/to/feature_test.dart` for the affected file, then `flutter test` for the unit and widget suite when available. Run `flutter analyze` for static checks and `flutter test integration_test` when the relevant device and test setup are available.

[Flutter architecture testing guide](https://docs.flutter.dev/app-architecture/case-study/testing)
