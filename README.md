# annemarkisgraham.com

Static site for annemarkisgraham.com.

## Structure

```
.
├── public/              ← deployable site content (this is what goes live)
│   ├── index.html       ← homepage
│   ├── style.css        ← shared styles
│   ├── all-posts/       ← post archive
│   ├── 2024/.../        ← blog posts at their permalink paths
│   └── static/images/   ← images
├── Makefile             ← serve / deploy / diff commands
├── nginx.conf.reference ← copy of the live nginx config (for reference)
└── .gitignore
```

Only the contents of `public/` are deployed. Everything else is tooling.

## Daily workflow

```bash
make serve      # preview locally at http://localhost:8000
make diff       # see what a deploy would change (safe, no upload)
make deploy     # push live to Lightsail
make deploy-game # rebuild the Software Factory game, then deploy everything
```



## Setup notes

- **SSH key:** `make deploy` needs your Lightsail key. Path is set at the top
  of the `Makefile` (`KEY_PATH`). The key itself is gitignored — never commit it.
- **Server:** Lightsail instance, nginx serving `public/` from
  `/var/www/annemarkisgraham.com/public/`.
- **SSL:** Let's Encrypt via Certbot, auto-renewing.
- **Embedded game:** `make build-game` / `make deploy-game` build the
  `software-factory-the-game` repo from a sibling checkout
  (`~/Code/software-factory-the-game` by default — override with `GAME_DIR`
  in `.makerc`) and copy its output into `public/software-factory-game/`,
  which is gitignored since it's a build artifact. Live at
  `/software-factory-game/`.

## Local preview caveat

`make serve` uses Python's built-in HTTP server, which serves directory
`index.html` files automatically — so clean URLs like
`/2024/09/23/how-llms-unlearn/` behave exactly as they do in production.

## Adding a new post

Deprecated. New posts use substack: https://annemarkisgraham.substack.com

1. Create a folder under `public/` matching the URL you want, e.g.
   `public/2025/03/15/my-new-post/`
2. Add an `index.html` inside it (copy an existing post as a template)
3. Add a link to it in `public/index.html` and `public/all-posts/index.html`
4. `make serve` to preview, then `make deploy`