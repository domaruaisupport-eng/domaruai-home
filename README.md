# Domaru homepage

The public website for Domaru: plain HTML and CSS for GitHub Pages, built from Design's homepage (DR-314, Batch 74 in
`design-review/decisions.md`, approved by the owner on 2 December 2026). No build step, no cookies, no analytics, no
outside requests: the fonts are served from the site itself. The only script puts the Linux button first for a Linux
visitor; it stores and sends nothing.

| File | What it is |
| --- | --- |
| `index.html` | The one page: what Domaru is, three points, Get Domaru (Windows and Linux), your privacy in short |
| `privacy.html` | Privacy policy, made from `docs/legal/privacy-policy-draft.md` (the file keeps that name) |
| `terms.html` | Terms of use, made from `docs/legal/terms-of-use-draft.md` (the file keeps that name) |
| `notices.html` | Third-party notices and the LGPL source offer (footer: "Third-party notices") |
| `qt-kirigami-source.html`, `qt-kirigami-source/` | "Qt & Kirigami source" (footer): the exact Qt 6.8.3 and KDE Kirigami 6.13.0 source Domaru for Windows ships, the Kirigami patch and the script that remakes it, and `SHA256SUMS`, as the LGPL asks. Not Domaru's own code. When the Windows package changes its Qt or Kirigami, replace these files, their checksums and sizes on the page |
| `site.css` | Design's look (the app's own colours, light and dark), plus a few rules at the end for this site |
| `fonts/` | Bricolage Grotesque, IBM Plex Sans and Mono, with their OFL licence texts (the licence asks for them) |
| `favicon.svg`, `.nojekyll` | The tab icon; `.nojekyll` tells GitHub Pages to serve the files as they are |
| `tools/make-legal.ps1` | Remakes `privacy.html` and `terms.html` from those two files |

About 94 MB in all: 93 MB of Qt and Kirigami source in `qt-kirigami-source/`, most of the rest the three fonts.

## The legal pages follow the app's texts

`privacy.html` and `terms.html` carry the words of the terms and the privacy policy exactly (the text above the files'
`---` line, which is what the app ships). The owner approved both on 6 December 2026, so the pages carry no "draft"
line. When either text changes, remake both pages:

```powershell
powershell -ExecutionPolicy Bypass -File tools\make-legal.ps1 -Repo <path to ai-native-os>
```

Change the texts in the app (the privacy policy is made by `spec/privacy.py`), never these pages, so the website and
the app say the same thing.

The home page's promises come from those texts and the Store listing (`docs/store/listing.md`) too: "asks before it
changes anything" and the steps you decide on, "free for now, on Windows and on Linux" (terms §10), and the four privacy
lines (the policy's "In short"). If the texts change them, change `index.html` to match. Never put back "nothing happens
until you approve it", "asks before it does anything" or "every action approved": with Auto and Always rules they
aren't true.

### What the policy says about this website

The privacy policy makes promises about the site. As built, these hold: no cookies of any kind, no analytics, no
trackers, nothing loaded from another company (the fonts are in `fonts/`), and the one script sends nothing. Keep it
that way: Microsoft's Store badge must be a file in this folder, not a link to Microsoft's image, and no embed (video,
map, comments) may be added without changing the policy first.

With GitHub Pages, the host who receives visitors' IP addresses is GitHub, Inc., in the United States, and the
downloads come from GitHub Releases, also GitHub. GitHub keeps those logs under its own privacy statement; the owner
gets none of them. The policy says every download comes from GitHub: if the Domaru OS image is hosted anywhere else,
tell the legal session first, so the policy names that host.

## Before publishing: what the owner decides or fills in

Already filled in (owner, 6 December 2026): the publisher and contact address, in the legal texts and so on the legal
pages, and in the footer's Contact link and the source offer in `notices.html`; Domaru is free for now on Windows too,
so the home page no longer names a price. If either changes, change the texts and `index.html`/`notices.html` together.

**Published "coming soon" (6 December 2026).** The site went online before the downloads exist, so "Get Domaru" says
"coming soon" and the notices page says the LGPL source link comes with the first Windows release. The full download
section, with the placeholders below, is kept in `_later/get-domaru-full.html`, which `.gitignore` keeps out of the
repository. When the Store link and the first Linux release exist, put it back in `index.html` in place of the
coming-soon section, fill its placeholders and remove the "coming soon" from the two hero buttons.

Every placeholder shows on the page in an amber dashed box. Find them all with:

```powershell
Select-String -Path *.html -Pattern 'class="ph"|\[Store link\]|\[GitHub user\]|\[contact email\]' | Select-Object Path, LineNumber
```

| What | Where | Notes |
| --- | --- | --- |
| The website address | privacy, terms, Store listing | The texts name no address yet. Once there is one, tell the legal session; it adds it to the terms, the policy and the Store listing. See "The addresses you get" below |
| Whether Windows 10 is supported | home, Windows card | Design shows "Windows 11, 64-bit" |
| The Store link (`[Store link]`) | home, Windows card | `https://apps.microsoft.com/detail/<Store ID>`; the Store ID ("9N…") is in Partner Center › Product identity. It works only once the listing is public |
| Microsoft's official Store badge | home, Windows card | Replace the button with Microsoft's "Get it from Microsoft" badge, unchanged. Save the badge image in this folder: linking it from Microsoft's site would be an outside request |
| Whether Domaru OS (.iso) is on the page at launch | home, "Domaru OS (.iso)" block | Delete the block and its link in the Linux card to leave it out |
| The requirement numbers (8 GB, 16 GB, 7 GB, 2015) | home, "Your computer needs" | From `docs/deployment-readiness.md` |
| Whether Discover installs the keyring .deb by opening it | home, Linux card step 2 | Test on Kubuntu 26.04; the terminal block is the fallback |
| `[GitHub user]`, `[repository]`, `[version]`, file names, sizes, SHA-256s, key fingerprint | home, Linux card and "Check your download" | See "Linux downloads" below |
| `[LGPL source download link]` | notices | A release asset with the exact Qt/Kirigami source and the Kirigami patch |

## Publishing on GitHub Pages (free)

This folder is the public repository `domaruaisupport-eng/domaruai-home` (first pushed 6 December 2026). Domaru's code
repository stays private; only this site is public.

1. To publish a change, in this folder:

   ```powershell
   git add -A
   git commit -m "What changed"
   git push
   ```

2. Once: on GitHub, the repository › **Settings › Pages** › Source: **Deploy from a branch**, Branch: **main**, folder
   **/ (root)** › Save. After a minute or two the site is live; every push after that updates it.
3. Tick **Enforce HTTPS** on the same page once it is offered.

### The addresses you get

- Site: `https://domaruaisupport-eng.github.io/domaruai-home/`
- **Privacy policy (for Partner Center's "Privacy policy URL"):**
  `https://domaruaisupport-eng.github.io/domaruai-home/privacy.html`
- Terms of use: `https://domaruaisupport-eng.github.io/domaruai-home/terms.html`

With a domain of your own (Settings › Pages › Custom domain, plus a DNS record at your registrar) it becomes
`https://<your domain>/privacy.html`. Decide this before the Store listing goes public, so the privacy URL you give
Microsoft doesn't change, and tell the legal session the address so the terms and the policy name it.

## Linux downloads (GitHub Releases)

The big files never go in this repository: GitHub Pages allows 100 MB per file and 1 GB per site. They go in GitHub
Releases, which allows files up to 2 GB each and serves them for free.

What people download on Linux is one small file, `domaru-archive-keyring_<version>_all.deb`. It adds Domaru's signed
apt repository and its key, so Discover then finds Domaru (`domaru-hostkit`, Chat only), installs it with its other
packages (the Security AI, about 790 MB, and about 25 more) and keeps it updated. Chat+Act
(`domaru-hostkit-integrated`) is turned on later from Domaru's Settings.

1. **The apt repository**: one release with a fixed tag (e.g. `apt`) whose files are replaced on each release, so its
   address `https://github.com/<your GitHub user>/<repository>/releases/download/apt/` never changes. **That address is
   built into the keyring package, so the user and repository names must be final before the first Linux release.**
2. **The downloads**: a release per version (e.g. `v1.0.0`) with the keyring .deb, the Domaru OS image,
   `SHA256SUMS` and its signature `SHA256SUMS.asc` (signed with the release key).
3. Each file's address is then
   `https://github.com/<your GitHub user>/<repository>/releases/download/<tag>/<file name>`. Put those addresses, the
   checksums and the key's fingerprint into `index.html`.

**The Domaru OS image** will likely be over 2 GB now that it carries the Security AI, and it is already compressed
inside, so `.xz` won't shrink it much. Split it into parts or host it elsewhere: your call. Either way its steps then
need a line on getting the one file back.

Make `SHA256SUMS` on Linux, in the folder with the files: `sha256sum *.deb *.iso > SHA256SUMS`. Or on Windows:

```powershell
Get-FileHash *.deb, *.iso -Algorithm SHA256 | ForEach-Object { '{0}  {1}' -f $_.Hash.ToLower(), (Split-Path $_.Path -Leaf) } | Set-Content -Encoding ascii SHA256SUMS
```

## Still to settle before the first publish

- **The legal texts:** the owner approved the terms and the privacy policy on 6 December 2026 and took the "draft"
  line off both pages. No attorney has read them yet; the files' "Before publishing" lists in `docs/legal` say what a
  lawyer would check.
- **Licences on Linux.** Domaru's own Linux packages still say "Not licensed for redistribution", and `domaru-speech`
  uses eSpeak NG (GPL), which isn't in the notices yet. Both before the Linux downloads go up.
- **No release build or release GPG key exists yet**, so every Linux file name, size and checksum is a placeholder.

## Check it before every publish

Open `index.html` in a browser straight from this folder: every page and link works without a server. Look at it
narrow too (a phone, or the browser's device view), and in dark mode.
