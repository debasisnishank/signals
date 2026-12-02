# Signals for iOS

A native SwiftUI client for the daily Signals brief: curated world tech news,
newly discovered GitHub repositories, and source-linked app ideas.

The app reads the committed data behind signals.debasisnishank.com directly
from GitHub. It contains no server credentials and opens source links in Safari.

## Open and run

```sh
cd ios/Signals
xcodegen generate
open Signals.xcodeproj
```

Select an iOS 17+ simulator or device, then Run. Set your own signing team and
bundle identifier in Xcode before installing on a physical device or submitting
to App Store Connect.

## Data refresh

The app refreshes on launch and through pull-to-refresh. Its source JSON updates
when the Signals GitHub Actions collection and VPS curation jobs commit their
daily results.
