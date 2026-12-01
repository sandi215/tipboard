# TipBoard — an on-chain tip board on Gno.land

Post a message. Tip the ones you love with GNOT. The best rise to the top.

TipBoard is a social + DeFi realm on [Gno.land](https://gno.land). Anyone can post
a short message, and anyone can tip a post's author with GNOT — directly on-chain.
Posts are ranked by total tips, and the top authors appear on a leaderboard.
The whole board renders in **gnoweb — no frontend needed**.

Built for the **Gnome Tavern hackathon** (Gno.land, Dec 2026).

## Live deployment (testnet)

- **Realm:** `gno.land/r/g1zpzrewk0rkc2te7uun50ck0lnqef5wau9rp0gw/tipboard`
- **Network:** Gno testnet (Onyx, `onyx-1`)
- **View it:** open the realm path in gnoweb on the testnet explorer.

## How it works

| Action | Function | Notes |
|---|---|---|
| Post a message | `Post(text)` | Max 280 chars. Returns the post ID. You are the author. |
| Tip a post | `Tip(postID)` | Attach ugnot to the call. The tip is forwarded **straight to the author** — the realm keeps nothing. Returns the post's new total tips (ugnot). |
| See the board | `Render()` | Markdown: leaderboard of top authors + posts ranked by tips. |
| Helpers | `GetPost(id)`, `PostCount()`, `TopPosts(n)` | Read-only queries. |

**Money flow (real, on-chain):** tipping sends `ugnot` (1 GNOT = 1,000,000 ugnot)
with the `Tip` call. The realm receives the coins and immediately forwards them
to the post author via the realm banker. No custody, no fees taken by the realm.

**Ranking:** posts are ordered by total tips (descending), ties broken by lowest
ID (earliest post first). The leaderboard aggregates tips per author.

## Try it (testnet)

You need a Gno testnet account with testnet GNOT (faucet: https://faucet.gno.land)
and `gnokey` installed.

```sh
# Post a message
gnokey maketx call -pkgpath gno.land/r/g1zpzrewk0rkc2te7uun50ck0lnqef5wau9rp0gw/tipboard \
  -func Post -args "Hello, TipBoard!" \
  -gas-fee 5000ugnot -gas-wanted 2000000 \
  -chainid onyx-1 -remote https://rpc.latest.testnets.gno.land:443 <your-key>

# Tip post #1 with 0.5 GNOT (500000 ugnot)
gnokey maketx call -pkgpath gno.land/r/g1zpzrewk0rkc2te7uun50ck0lnqef5wau9rp0gw/tipboard \
  -func Tip -args 1 -send 500000ugnot \
  -gas-fee 5000ugnot -gas-wanted 2000000 \
  -chainid onyx-1 -remote https://rpc.latest.testnets.gno.land:443 <your-key>
```

Then open the realm in gnoweb to see the updated board and leaderboard.

## Run locally (devnet)

```sh
# Requires the Gno toolchain (gno, gnokey, gnodev) with GNOROOT set to a
# gnolang/gno source checkout.
cd tipboard
gno test ./...   # unit tests (pure logic: formatting, ranking, leaderboard)
gnodev .         # local devnet + hot reload + web UI (pre-funded accounts)
```

## Project layout

```
tipboard/
  tipboard.gno       Realm: Post, Tip, Render, ranking + leaderboard
  tipboard_test.gno  Unit tests (gno test)
  gnomod.toml        Module: gno.land/r/<addr>/tipboard
  deploy/            Clean deploy bundle (realm + gnomod only, no tests)
  README.md
```

## Why TipBoard

- **Social + DeFi in one realm** — two of the hackathon's suggested categories.
- **Real money flow on-chain** — tipping moves GNOT, not a mock.
- **Small, auditable logic** (~200 lines) — minimal bug surface.
- **Zero frontend** — the board is fully usable from gnoweb's `Render()`.
- **Tipping as curation** — a fresh angle vs a plain forum: the community's
  money decides what rises, and good writers get paid for it.

## License

MIT
