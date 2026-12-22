# Apps for SpellboundOS

The catalogue of watch apps for [SpellboundOS](https://github.com/Lwb89dev/SpellboundOS).
The SpellboundFit phone app reads it, next to the Nostr relays its owner chose.
Every accepted app is also sent, as the same events signed by its author, to
relay.damus.io, nos.lol and relay.primal.net. A relay decides what it keeps; to
take an app back, its author sends a deletion request (NIP-09), which each relay
may or may not follow.

**Nobody reviews these apps.** A program checks that each one is signed by its
author, that the file is the signed one, that the watch can run it, and that it
is built from its source: it fetches the commit the release names and builds the
app again, and the bytes must be the same. The source stays here too, next to
the file. Whether an app does what it promises, only its author and its source
code can tell you.
On the watch an app runs in a closed box: it has no network, and only the
permissions the phone shows before it installs.

## Publish an app

You need an app ([how to write one](https://github.com/Lwb89dev/SpellboundOS/blob/main/docs/WATCH_APPS.md);
if an agent writes it, give it [this skill](https://github.com/Lwb89dev/SpellboundOS/tree/main/skills/spellbound-watch-app))
and a Nostr key. Open a pull request that adds one directory:

```text
apps/<your npub>/<app id>/
  app.wasm        the packed app, at most 2 MB
  app.json        the signed event of kind 32267
  release.json    the signed event of kind 30063
  asset.json      the signed event of kind 3063
  source.tar      the app's directory at the commit it was built from
```

Commit the app (its directory holds the `.c` files, `spellbound.h`,
`manifest.json` and `listing.json`), push it to your public repository, then:

```sh
spellbound apps release <your clone> <commit> <app directory> npub1… unsigned/
go run ./cmd/store-sign unsigned/ signed/     # in SpellboundOS/pixel-watch3; asks for a bunker:// address
spellbound apps verify unsigned/app.wasm signed/
```

`apps release` builds the app from that commit with the fixed recipe and writes
`app.wasm`, `source.tar` and the three events, which name the commit. Build with
[wasi-sdk 35](https://github.com/WebAssembly/wasi-sdk/releases/tag/wasi-sdk-35)
(set `CLANG` and `WASM_LD` to its `bin/clang` and `bin/wasm-ld`): it is what the
catalogue builds with, and another compiler gives other bytes. The pull request
gets `app.wasm` and `source.tar` from `unsigned/` and the signed events.

`store-sign` has the events signed by your own signer (Amber on the phone, or any
NIP-46 bunker), so your private key stays there. Any other tool will do if it
signs the three events exactly as they are.

If everything is in order, the pull request is merged by itself within minutes,
and the app is on people's phones shortly after. If something is missing, the
answer says what. Push a correction and it is checked again.

To update, replace the five files with a higher version. Nobody can do that with
your app without your key. Two authors may use the same app id: each has their
own directory.

### The rules

- Zero Google: no Google Play Services, nor any other Google service, library or
  file. `app.wasm` passes `spellbound apps check`.
- The three events are signed by the key in the directory's name, and belong
  together. No dates in the future.
- Open source: a free licence by its SPDX name in the manifest, and the source
  code at a public https address in `repository`, which git can clone.
- Built from that source: `source.tar` is exactly the app's directory at the
  commit the release names, and building it again gives the signed `app.wasm`.
  Only the `.c` files of that directory and what they include from it are
  compiled, with fixed flags; no script runs.
- A module the watch's compiler takes quickly: at most 2 s and 128 MiB here.
- A name that cannot pass for another: no invisible characters, no letters of
  two alphabets mixed. If it looks like the name of another author's app here,
  the pull request waits for a person.
- Channel `main`, and a version higher than the one here. To change only the
  text, keep version and file and sign newer events.
- Only plain files below `apps/`, at most ten apps in one pull request.

Keep the source in your own repository as well. Each app has the licence its author gave it.

## Take an app down

Open an issue. Removals are done by hand, because a program cannot tell who is
asking. An app is removed if it harms the people who install it, breaks the law,
or pretends to come from somebody else.

## Keep a copy

The catalogue needs no trust: it can leave an app out, but it cannot change one,
because the phone and the watch check the author's signature. Every clone of this
repository is a complete copy. To serve one, build the web files

```sh
go run ./cmd/store-catalog build <clone> HEAD <new directory>   # in SpellboundOS/pixel-watch3
```

put them on any https server, and add its address to the store's sources in the
phone app.
