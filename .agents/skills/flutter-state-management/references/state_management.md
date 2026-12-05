# Flutter state management

Use Riverpod (`flutter_riverpod`) for feature and shared state. Wrap the app in a `ProviderScope` at bootstrap and keep provider declarations near the features they serve. Follow the project's existing Riverpod declaration style. Manual declarations are sufficient when code generation has yet to be adopted.

## Choose the owner

- Keep transient interaction state with the widget that owns it. Use `setState` for simple UI changes such as expansion, and dispose text and animation controllers with the widget.
- Use `Provider` for dependencies such as repositories and for synchronous derived values. Keep repositories responsible for application data and let feature providers derive screen state from that data.
- Use `FutureProvider` or `StreamProvider` for read-only asynchronous data. Use `Notifier` for synchronous feature state with user actions and `AsyncNotifier` when a feature has asynchronous state and exposes actions such as saving or retrying.

## Connect views to providers

- Use `ref.watch` to render state in a consumer widget or declare a reactive dependency in a provider. Use `ref.read(myProvider.notifier)` in an event handler to invoke an action. Use `ref.listen` for state-driven effects such as navigation or snackbars, and check for the transition that should trigger the effect.
- Initialize state in the provider. Put writes such as form submissions in explicit notifier methods called by user actions.
- Expose immutable state. Use `AsyncValue` to represent loading, data, and errors. Treat an empty result as successful data and preserve existing content during a refresh when the screen calls for it.

## Manage lifecycle and concurrency

- Enable automatic disposal for screen-scoped providers and providers parameterized by values such as an item ID. Keep state alive when it needs to outlast its consumers.
- Register cleanup for provider-owned timers, subscriptions, and cancellable requests with `ref.onDispose`. Prevent late completions from publishing after disposal. When requests can overlap, discard stale search responses or suppress duplicate saves as appropriate.
- Test providers with a fresh `ProviderContainer` per test and override dependencies with fakes. Keep an active listener when testing an auto-disposed provider across asynchronous steps. In widget tests, use `ProviderScope` with overrides.

[Riverpod providers](https://riverpod.dev/docs/concepts2/providers) · [Refs](https://riverpod.dev/docs/concepts2/refs) · [Automatic disposal](https://riverpod.dev/docs/concepts2/auto_dispose) · [Provider testing](https://riverpod.dev/docs/how_to/testing)
