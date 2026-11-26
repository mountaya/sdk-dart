# Trail

The one sample app every native SDK ships, here for Flutter on Android and iOS, as the contract's
`sdk/trail.yaml` describes it: a map with its controls and a search box, an itinerary's elevation
profile and tables, and navigation along the whole itinerary. The repository's
[README](../../README.md#examples-you-can-run), Examples you can run, says what each setting does
and what Trail shows without one.

```sh
cp .env.example .env   # then fill in what you have
flutter run --dart-define-from-file=.env
```

Search needs a session token, which [`../trail_session`](../trail_session) mints with your secret
key: `mise run trail:session` from the repository's root. Trail is MIT-licensed
([`../LICENSE`](../LICENSE)), so you copy it into your own app freely.
