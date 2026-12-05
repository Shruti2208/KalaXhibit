# Flutter architecture

Organize app code by feature under `lib/features/`. Within a feature, use `presentation/` for screens, widgets, and view models, and `data/` for repositories and services. Keep app bootstrap, routing, and theme configuration together under `lib/app/` as they grow. Put code used by multiple features in `lib/shared/` once it has a concrete shared purpose.

| Component | Responsibility |
| --- | --- |
| View | Renders state and forwards user actions. |
| View model | Turns application data into screen state and handles screen actions. |
| Repository | Owns application data and decisions about fetching, caching, and refreshing it. |
| Service | Wraps I/O such as HTTP, local storage, or a platform plugin. |
| Domain logic | Holds complex or reused business rules when they need a home independent of a screen or data source. |

## Screens backed by application data

Every screen that loads and displays application data uses a dedicated view model in `presentation/` and a repository in `data/`. Reuse a repository when the feature already has one for the data. Keep the dependency flow **View → View model → Repository → Service**.

- The view renders the view model's state and forwards actions such as retry or load more. A Riverpod notifier can serve as the view model. Give the view model a class and file name that identify its role.
- Give each major screen section a dedicated widget in its own file. As the feature grows, group each section and its dedicated widgets and helpers in a shallow, purpose-named subfolder under `presentation/`. Keep the screen that composes them at the presentation root. Put widgets and helpers used by multiple sections in a feature-local `presentation/shared/` folder.
- The view model depends on the repository and owns presentation state, including loading, errors, and which results are currently displayed. Read state in the view and send user actions through view-model methods.
- Keep a screen’s view model and state together under `presentation/state/`, in separate files. The view model owns and publishes the immutable state.
- The repository calls the service and owns data retrieval and policies such as page size, pagination offsets, caching, and refresh. It returns application models to the view model. The service owns protocol details such as HTTP requests, decoding transport responses, and status codes.
- Keep API settings in a dedicated `api_config.dart` file under the feature’s `data/` directory. Centralize the base URL, endpoint paths, shared request headers, API limits, and provider documentation links there. The service reads those settings when building requests. The repository owns feature choices such as the gallery page size.
- Pass dependencies through constructors or feature providers and assemble them at the app or feature entry point. Use an interface where callers need to substitute an implementation, such as a fake repository in a test.
- Keep Flutter UI types out of the data layer. Map transport payloads into application models at the data boundary and keep user-facing error text in presentation so it can be localized.

[Flutter app architecture guide](https://docs.flutter.dev/app-architecture/guide)
