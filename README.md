# Plandalf for Refinery CMS

Setup guide with screenshots: https://plandalf.com/docs/websites/refinery

Add a Buy button to open a Checkout, an inline Checkout to pay on the page or a Deadline timer to show time remaining. Sellers need a Plandalf account. Free for your first $2k in sales.

## Install

Tested with Refinery CMS 4.1.1, Ruby 3.4.8, Rails 8.1.4.1 and SQLite. Use an authenticated Refinery site. Download [v1.0.0](https://github.com/plandalf/refinerycms-plandalf/releases/download/v1.0.0/refinerycms-plandalf-1.0.0.gem). With your site dependencies installed, run `gem install --local refinerycms-plandalf-1.0.0.gem`, add `gem "refinerycms-plandalf", "1.0.0"` after Refinery in Gemfile, then run:

    bundle install --local
    bin/rails refinery_plandalf:install:migrations db:migrate

Restart Rails. Superusers can open Plandalf in Refinery. The default unauthenticated adapter cannot edit settings. For initializer defaults use `Refinery::Plandalf.configure { |c| c.host = 'shop.plandalf.dev'; c.mode = 'live'; c.every = false }` in config/initializers/refinery/plandalf.rb. Saved settings take precedence. Clear any full page cache after changes.

In Pages put each tag in a separate plain paragraph in Body. Replace course and spring. Invalid options hide the element.

    [plandalf_buy_button link='course' label='Buy now' frame='modal' size='standard' align='left' css='plandalf-button' timer='spring']
    [plandalf_checkout link='course']
    [plandalf_deadline_timer timer='spring' frame='inline']

## Options

Use a Checkout link (the final path segment) or slug in `link`. Enter a Timer slug in `timer` for a Deadline timer or to apply a timer to a Buy button. Deadline timers need your shop's own host. Set Plandalf host to admin.plandalf.dev (default) or your shop hostname ending in .plandalf.dev. Default mode is Live. Load on every page starts off.

- Button text uses `label` (Buy now). CSS class uses `css` (plandalf-button).
- Opens as uses `frame`. Choose Centred box (modal), Panel from the side (slideout), Sheet from the bottom (bottom) or Full screen (fullscreen).
- Checkout size uses `size`. Choose standard, compact, wide or fullscreen.
- Alignment uses `align`. Choose left, center or right.
- Shows as uses `frame` for timers. Choose In the page (inline), Floating bar (bar) or Strip at the top of the page (banner).
- Mode uses `mode`. Leave it out for the site default or use live or test. For Test, add your site's address in Plandalf under Settings > Advanced > Test domains and connect a Stripe test account; without both the checkout is live even when you choose Test.

Visitors load Plandalf's script at `https://<host>/js/plandalf-sdk.js` asynchronously once on pages with an element or optionally on every page. The script can fetch Checkout and timer data. No API keys or server calls to Plandalf. Remove duplicate SDK tags. For restrictive policies see https://plandalf.com/docs/help/troubleshooting#csp.

## Checks and removal

Tested 23 December 2026 in Chrome with refinerycms-authentication-devise 2.0.1: settings, a refused host, tags typed as HTML and as plain text, a bad link and the site at 1280 and 390 wide with all three elements. Install, reinstall and removal were tested too. No test payment. To remove, delete the tags and any initializer, remove the Gemfile entry, run `bundle install`, restart Rails and run `bin/rails tmp:cache:clear`. Purge any generated public/refinery/cache/pages files and upstream caches. The settings row remains for reinstalls.

MIT licence. See LICENSE.
