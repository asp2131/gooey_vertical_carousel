# gooey_vertical_carousel

A vertically-swipeable gooey blob carousel for Flutter 3+ / Dart 3.

Forked and rewritten from [davidsdearaujo/gooey_carousel](https://github.com/davidsdearaujo/gooey_carousel)
(original concept by the [gskinner](https://gskinner.com) team) with:

- ✅ Flutter 3.x / Dart 3 compatible (null-safe, no deprecated APIs)
- ✅ **Vertical swipe** direction (up = next, down = previous)
- ✅ External `GooeyCarouselController` for programmatic navigation
- ✅ Configurable blob `color`, `duration`, and `curve`
- ✅ Zero extra dependencies (pure Flutter/Dart)

---

## How it works

The gooey effect is built with a custom `CustomClipper` + `CustomPainter` pair:

1. The **current page** sits as the base layer.
2. A **blob path** is computed each frame — a stretched quadrilateral with
   cubic-bezier sides that bulge outward, creating the organic "liquid" feel.
3. The **next page** is clipped to that blob shape, revealing it as the blob
   expands from one edge to fill the screen.
4. A matching **blob painter** draws the blob on top for color continuity
   during the transition.

The blob's trailing edge lags the leading edge by a `sin(π·t)`-shaped gap,
which peaks mid-animation and gives the stretched gooey illusion.

---

## Quick start

```yaml
# pubspec.yaml (path dependency while local)
dependencies:
  gooey_vertical_carousel:
    path: ../gooey_vertical_carousel
```

```dart
import 'package:gooey_vertical_carousel/gooey_vertical_carousel.dart';

// Minimal
GooeyVerticalCarousel(
  children: [
    Container(color: Colors.red),
    Container(color: Colors.blue),
    Container(color: Colors.green),
  ],
)

// With controller
final controller = GooeyCarouselController();

GooeyVerticalCarousel(
  controller: controller,
  duration: const Duration(milliseconds: 650),
  curve: Curves.easeInOutCubic,
  blobColor: Colors.white,
  onPageChanged: (index) => print('Page: $index'),
  children: myPages,
)

// Navigate programmatically
controller.next();
controller.previous();
controller.goTo(2);
```

---

## API

### `GooeyVerticalCarousel`

| Property | Type | Default | Description |
|---|---|---|---|
| `children` | `List<Widget>` | required | Pages to display |
| `duration` | `Duration` | `600ms` | Transition duration |
| `curve` | `Curve` | `easeInOutCubic` | Animation curve |
| `blobColor` | `Color?` | `Colors.white` | Blob overlay color |
| `onPageChanged` | `ValueChanged<int>?` | — | Page change callback |
| `controller` | `GooeyCarouselController?` | — | External controller |

### `GooeyCarouselController`

| Method | Description |
|---|---|
| `next()` | Go to next page |
| `previous()` | Go to previous page |
| `goTo(int index)` | Jump to specific index |
| `currentIndex` | Current page index getter |

---

## Customizing the blob shape

The blob geometry lives in `_buildBlobPath()` in `src/gooey_vertical_carousel.dart`.
Two tuning functions control the feel:

- **`_blobGap(t)`** — gap between leading/trailing edges (bell curve). Increase
  the `peak` constant (default `0.28`) for a more exaggerated stretch.
- **`_bulgeAmount(t)`** — lateral bulge of the bezier sides. Multiply by a
  larger fraction (default `0.35 * w`) for wider bulges.

---

## License

MIT. Original concept © gskinner team. Flutter implementation
© davidsdearaujo (gooey_carousel). This fork © Akin / Storia.
