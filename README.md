# KalaXhibit

KalaXhibit is a Flutter Web gallery for exploring the Cleveland Museum of Art’s open-access collection. Browse a masonry gallery, search by artist, title, or subject, or discover a few works in the rotating Collection Spotlight. Select an artwork to see a larger image and its museum catalogue details.

The name KalaXhibit combines *kala* (the Hindi word for art) with *exhibit*.

[Explore the live gallery](https://shruti2208.github.io/KalaXhibit/)

![KalaXhibit homepage with keyword search and Portrait of a Family Playing Music in the Collection Spotlight](docs/screenshots/gallery.jpg)

## Run locally

Install Flutter with Dart 3.14 or later within Dart 3, and have Chrome available. This project was developed with Flutter 3.50.1 and Dart 3.14.0.

```sh
flutter pub get
flutter run -d chrome
```

Browsing live artwork requires internet access. The app uses a public API and requires no API key, account or environment variables.

## Explore the gallery

- **Search.** Enter an artist, title, or subject and select **Search** or press Enter. The gallery scrolls to the results when they’re ready. You can edit and resubmit while a request is in flight.
- **Filter by artwork type.** Choose **Paintings**, **Drawings**, **Prints**, **Photographs**, or **Sculptures** above the results. For example, search for “landscape” and select **Paintings**. Choose **All types** to clear the filter and keep your keyword. The **×** in the search field clears the keyword and keeps the selected type.
- **Open an artwork.** Select a gallery card or an artwork in the Collection Spotlight for a larger image, artist, date, medium, credit, and museum description when available. **Back to gallery** restores your results, filter, and scroll position.
- **Share an artwork.** Copy the address from the detail page. A link such as `/#/artwork/147016` opens the artwork in a fresh tab and survives a refresh. The hash route works on static hosting.
- **Use the keyboard.** Submit a search with Enter, tab through the artwork types and results, and press Enter to open an artwork. Returning to the gallery restores focus to the artwork you opened by keyboard.

### Browse paintings

Select **Paintings** to narrow the gallery before opening a work.

![Collection grid with the Paintings filter selected and Nathaniel Hurd shown as the first artwork](docs/screenshots/paintings-filter.jpg)

### Open an artwork

Open **Nathaniel Hurd** to see the full image and the museum’s catalogue notes.

![Nathaniel Hurd detail page with the painting, artist, museum description, date, medium, and credit](docs/screenshots/artwork-detail.jpg)

## Artwork source

I chose the **Culture Explorer** track to make the Cleveland Museum of Art’s open-access collection easy to explore. Visitors can search by artist, title, or subject, or discover works through the rotating Collection Spotlight.

I chose the [Cleveland Museum of Art Open Access API](https://openaccess-api.clevelandart.org/) because one keyless endpoint provides keyword search, offset pagination, CC0 filtering, and image URLs alongside artwork metadata. I also evaluated the Art Institute of Chicago API. Its search endpoint returned a Cloudflare verification page during browser checks, while Cleveland returned distinct results across two pages and its artwork images rendered in the Flutter app in Chrome.

The gallery shows CC0 artworks from the Cleveland Museum of Art that have an online image, along with their metadata.
CC0 (Creative Commons Zero) is a public domain dedication. Anyone can copy, share, or adapt these images, including for commercial use, without asking permission or giving credit.

## Architecture and trade-offs

- **Feature-first MVVM.** I chose MVVM so I could test search, pagination, and retry behavior without rendering the gallery. The view handles rendering and input, `GalleryViewModel` owns those actions and their state, and `ArtworkRepository` handles HTTP, response parsing, and caching.
- **Riverpod.** I chose Riverpod because `AsyncNotifier` lets the ViewModel publish loading, data, and error states and expose actions such as search and retry. Provider overrides let tests supply a repository backed by a fake HTTP client to reproduce failures and verify recovery without a live API.
- **Search and filtering.** A new query or artwork type starts at the first page. Late responses from an earlier search, refresh, or pagination request cannot replace the current results. The museum API applies the type filter across all pages, and each query, type, and page combination has its own cache entry.
- **Artwork routes.** `go_router` keeps the gallery in the navigation stack while an artwork is open. The repository reuses the artwork data from a cached gallery page when available and fetches the museum record by ID when you open a shared link directly.
- **Bounded resilience.** API requests time out after eight seconds. The repository keeps up to 20 successful pages, including empty results, in memory for ten minutes. On a temporary failure or malformed response, it can show a matching saved page with a banner. Refresh keeps loaded cards visible until a fresh first page arrives. A readable HTTP 429 starts a 30-second app-defined cooldown. Pagination errors keep existing cards visible and retry the same offset.
- **Artwork presentation.** Image metadata sizes the masonry tiles and the spotlight frame. Images keep their proportions. Missing or broken images get a placeholder, and missing creator or date information is omitted.

### Where to find things

| Path | Responsibility |
| --- | --- |
| [`lib/main.dart`](lib/main.dart), [`lib/app/`](lib/app/), and [`lib/theme/`](lib/theme/) | App startup, URL routing, and shared theme |
| [`lib/features/gallery/presentation/state/`](lib/features/gallery/presentation/state/) | Gallery ViewModel and state |
| [`lib/features/gallery/data/`](lib/features/gallery/data/) | Cleveland API configuration, repository, models, and cache |
| [`lib/features/gallery/presentation/`](lib/features/gallery/presentation/) | Gallery screen, search controls, collection grid and filters, connectivity messages, and footer |
| [`lib/features/gallery/presentation/detail/`](lib/features/gallery/presentation/detail/) | Responsive artwork detail page and museum catalogue notes |

## Testing and manual QA

```sh
flutter analyze
flutter test
flutter test --platform chrome test/gallery_browser_test.dart
```

The automated tests use fake HTTP responses. The [repository tests](test/artwork_repository_test.dart) cover cache keys, empty results, malformed records, expiry and stale fallback, eviction, and the rate-limit cooldown. The [ViewModel tests](test/gallery_view_model_test.dart) cover overlapping requests, filter preservation through retry and pagination, and refresh and pagination failures. The [widget tests](test/artwork_detail_navigation_test.dart) cover applying a filter, opening a result, returning to the same scroll position, and reading the detail page at a narrow width with larger text.

The [Chrome browser tests](test/gallery_browser_test.dart) cover timeout and retry, offline messaging, an artwork image losing its layout space, and keyboard focus through search, filtering, detail, and back. The browser suite supplies controlled HTTP responses and connectivity changes.

| Manual check | Expected result |
| --- | --- |
| Open the gallery, cycle the spotlight, then resize to desktop, tablet and phone widths. | Artwork stays uncropped and the gallery columns adapt. |
| Search for Monet, resize across the hero breakpoint, submit an unlikely query, then clear search with **×**. | The query survives resizing, the empty message appears, and clearing restores browsing. |
| Throttle the network, then submit one search and immediately submit a different keyword. | The field stays editable. Only the current query’s results appear, and the gallery scrolls to them when they’re ready. |
| Search for “landscape,” select **Paintings**, use **Load more**, and choose **All types**. | The filter applies to every page, and clearing it keeps “landscape” as the keyword. |
| Open an artwork from filtered results or the Collection Spotlight. Resize the detail page, then go back. | The image and catalogue information adapt to the viewport. The gallery restores the previous results, filter, and scroll position. |
| Paste an artwork URL into a fresh tab and reload it. | The same painting and museum notes load by catalogue ID. |
| Use Tab and Enter to search, select **Paintings**, open a result, and go back in Chrome and Safari. Inspect the controls with the browser’s accessibility tree or a screen reader. | The selected type is exposed, artworks have button labels, and returning restores focus to the artwork you opened. |
| Block requests to `openaccess-api.clevelandart.org` in DevTools and reload. Unblock the API, then click **Retry**. | The first-load error appears with a Retry button, and the collection loads after the API is reachable again. |
| While results are visible, set DevTools Network to **Offline** and use **Load more**. Restore the connection and retry a failed page. | The offline banner and existing cards stay visible. A failed page can be retried without duplicating cards. |
| In Chrome DevTools, throttle the network and reload the gallery. Once the artwork cards appear, switch to **Offline** before their images finish loading. Wait for an **Image unavailable** placeholder, then restore the connection. | The gallery automatically retries the failed image requests. The images appear on their existing cards without a page refresh. |
| Block a Cleveland image request in DevTools and navigate with Tab and Enter. | The image placeholder keeps its caption visible. Search, carousel controls and pagination are reachable by keyboard. |

**Browser smoke checks**

- **Chrome (macOS).** Verified live landscape results with **Paintings** selected. The accessibility tree exposed the selected filter and named artwork buttons. Earlier checks also covered the broken-image fallback and retry after an offline pagination failure.
- **Safari (macOS).** Used the keyboard to submit a search, select **Paintings**, and open a result. The accessibility tree exposed the selected filter and detail heading.
- **Shared artwork link.** Opened `/#/artwork/147016` directly and refreshed it in Safari and Chromium. Both loaded the same museum record.
- **VoiceOver.** Spoken announcements remain a manual check. The browser accessibility trees and the automated Chrome keyboard test cover the labels, selected state, and focus behaviour.

## Known limitations and next steps

The gallery keeps artwork details until you reload or close the page. If you go offline, you may still see titles and artist names. Images are available offline if your browser has saved them. The browser reports whether you’re online, and the app checks whether the museum responds to each request.

With more time, I’d make these improvements.

- Verify spoken announcements for the full gallery journey with VoiceOver and other screen readers.
- Let visitors narrow results by creation date.
- Show a short quote containing the search term and label where it came from, such as the artwork’s description or inscription.
- Separate the data source from the screens more clearly. Use a mapper to turn each source’s fields into the artwork details the screens need, so switching sources only requires changes in the data layer.

## AI assistance

I started by using ChatGPT to create UI mockups and choose a visual direction for the gallery. Before implementation, I created [`AGENTS.md`](AGENTS.md), project-specific Flutter skills, and Markdown reference guides covering architecture, state management, UI, and testing.

I used the mockups and those guides to direct the AI-assisted implementation of KalaXhibit. I made the final UI and architecture decisions, reviewed code suggestions as I iterated, and tested the gallery in Chrome and Safari.

As I developed and tested the app, I refined the Markdown guidelines, Flutter skills, and reference guides to address mistakes the AI assistant made.
