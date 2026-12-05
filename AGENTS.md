# Flutter project instructions

Use the skills that match the task. Open the skill's `SKILL.md` and follow its links for the detailed guide.

| When working on | Skill | Guide |
| --- | --- | --- |
| Feature structure, dependencies, or data access | [Flutter architecture](.agents/skills/flutter-architecture/SKILL.md) | [architecture.md](.agents/skills/flutter-architecture/references/architecture.md) |
| State ownership, view models, or async actions | [Flutter state management](.agents/skills/flutter-state-management/SKILL.md) | [state_management.md](.agents/skills/flutter-state-management/references/state_management.md) |
| Screens, widgets, layout, or accessibility | [Flutter presentation](.agents/skills/flutter-presentation/SKILL.md) | [presentation.md](.agents/skills/flutter-presentation/references/presentation.md) |
| Test coverage, fixtures, or failures | [Flutter testing](.agents/skills/flutter-testing/SKILL.md) | [test.md](.agents/skills/flutter-testing/references/test.md) |

Follow established project conventions as they emerge. Use the guides as defaults when starting new code. Check `pubspec.yaml` before adding dependencies and use the project's Flutter SDK pin when available.

When the Flutter package exists, format changed Dart files with `dart format`, run `flutter analyze` from the package root, and run the tests relevant to the change. Report which checks ran and which were unavailable.
