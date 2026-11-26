# Trail's session server

What Trail's `MOUNTAYA_SESSION_URL` points at: a Dart program on your machine that reads
`MOUNTAYA_PUBLISHABLE_KEY` and `MOUNTAYA_SECRET_KEY` from your shell and answers the app's
`POST /session` on `127.0.0.1:8787` with the session `postSession` mints for your publishable key,
so the secret key never reaches a device. The repository's
[README](../../README.md#examples-you-can-run), Examples you can run, says how to run it beside
the app:

```sh
MOUNTAYA_PUBLISHABLE_KEY=pk_… MOUNTAYA_SECRET_KEY=sk_… mise run trail:session
```

MIT-licensed ([`../LICENSE`](../LICENSE)), so you copy it into your own backend freely.
