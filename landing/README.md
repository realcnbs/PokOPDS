# PokOPDS Landing

Laravel website for [PokOPDS](https://github.com/realcnbs/PokOPDS). It serves the project page, privacy page, search-engine metadata, and optional Matomo analytics.

## Local development

```sh
mkdir -p storage/framework/{sessions,views,cache/data} storage/logs
cp .env.example .env
composer install
php artisan key:generate
php artisan serve --host=127.0.0.1 --port=4305
```

Open <http://127.0.0.1:4305>.

With the local site running, use Python Playwright and Chromium to check
keyboard focus, clicks and taps in the screenshot tour.

```sh
python3 tests/tour_test.py http://127.0.0.1:4305/
```

## Container

Use the generated local APP_KEY from the previous step.

```sh
docker compose up --build
```

The Apache/PHP image is available at <http://localhost:8081>. Its health endpoint is `/healthz`.

Before deployment, verify the dependency audit and render the site locally:

```sh
composer audit
curl --fail http://127.0.0.1:4305/healthz
curl --fail http://127.0.0.1:4305/
```

## Domain configuration

Set both values to the final HTTPS origin:

```dotenv
APP_URL=https://pokopds.com
POKOPDS_SITE_URL=https://pokopds.com
```

The site uses `POKOPDS_SITE_URL` for canonical links, social previews, the sitemap, and robots.txt. Redirect alternate hostnames to this address at the proxy or CDN.

## Analytics

Matomo is runtime-configured and is disabled when either `MATOMO_URL` or `MATOMO_SITE_ID` is empty.

```dotenv
MATOMO_URL=https://analytics.example.org
MATOMO_SITE_ID=123
MATOMO_REQUIRE_CONSENT=true
MATOMO_USE_COOKIES=false
```

The default configuration waits for consent and disables Matomo cookies. It records page views, link clicks, and one view event for each major page section. Visitors can reopen analytics settings from the footer.

## Public endpoints

- `/` — landing page
- `/privacy` — website privacy explanation
- `/runtime-config.js` — non-secret runtime analytics configuration
- `/robots.txt`
- `/sitemap.xml`
- `/llms.txt`
- `/healthz`

## License

Application code is AGPL-3.0-or-later. Bundled Noto fonts are covered by the SIL Open Font License in `licenses/Noto-Fonts-OFL.txt`. Catalog content shown in screenshots belongs to its authors and providers.
