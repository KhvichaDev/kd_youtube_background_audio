## 0.0.8

* Docs: Completely overhauled `README.md` to emphasize the package's architecture as a wrapper.
* Docs: Clarified technical considerations and added a legal disclaimer.
* Docs: Highlighted the `cookies` parameter for authenticated playback.
* Chore: Updated `pubspec.yaml` description to reflect the new professional messaging.

## 0.0.7

* Fix: Refactored state management to bypass `rxdart` BehaviorSubject getter issues during pub.dev downgrade analysis.

## 0.0.6

* Fix: Tightened dependency constraints to pass pub.dev downgrade analysis.

## 0.0.5

* Fix: Resolved static analysis compilation error in `example` application.
* Feature: `playFromYoutube` now automatically fetches title, artist, and thumbnail if omitted (Synchronized with README docs).
* Fix: Updated pubspec.yaml description length to meet pub.dev scoring requirements.

## 0.0.4

* Fix: Updated pubspec.yaml description length to meet pub.dev scoring requirements.

## 0.0.3

* Feature: Added `getMetadata` method in `KdYoutubeExtractor` to fetch video title, author, duration, and thumbnail seamlessly.
* Feature: Introduced `KdVideoMetadata` class for structured data handling.

## 0.0.2

* Fixed pub.dev scoring issues.
* Added documentation for public APIs.
* Added an example application.

## 0.0.1

* Initial public release.
* Added KdYoutubeAudioHandler for background playback.
* Added KdYoutubeExtractor for direct stream extraction.