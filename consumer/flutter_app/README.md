# mountaya_consumer_app

The outside-in Flutter consumer of `SPEC.md` section 7: an app that takes the four packages by path
and compiles against their public libraries alone. `mise run build` builds it for Android and, on
macOS, for iOS, which builds the two plugins' native sides with it. It is not a workspace member and
is never published.
