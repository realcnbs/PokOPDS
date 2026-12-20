<?php

namespace App\Http\Controllers;

use Illuminate\Http\Response;

class LandingRuntimeController extends Controller
{
    public function runtimeConfig(): Response
    {
        $analytics = config('landing.analytics');
        $config = [
            'matomoUrl' => $analytics['matomo_url'],
            'matomoSiteId' => (string) $analytics['matomo_site_id'],
            'requireConsent' => (bool) $analytics['require_consent'],
            'useCookies' => (bool) $analytics['use_cookies'],
        ];

        $json = json_encode($config, JSON_UNESCAPED_SLASHES | JSON_HEX_TAG | JSON_HEX_AMP | JSON_HEX_APOS | JSON_HEX_QUOT);

        return response("window.__POKOPDS_RUNTIME_CONFIG__ = Object.freeze({$json});\n")
            ->header('Content-Type', 'application/javascript; charset=UTF-8')
            ->header('Cache-Control', 'no-store, max-age=0');
    }

    public function robots(): Response
    {
        $siteUrl = config('landing.site_url');

        return response("User-agent: *\nAllow: /\n\nSitemap: {$siteUrl}/sitemap.xml\n")
            ->header('Content-Type', 'text/plain; charset=UTF-8');
    }

    public function sitemap(): Response
    {
        $siteUrl = config('landing.site_url');
        $urls = [
            ['location' => $siteUrl.'/', 'priority' => '1.0'],
            ['location' => $siteUrl.'/privacy', 'priority' => '0.2'],
        ];

        $entries = array_map(static function (array $url): string {
            $location = htmlspecialchars($url['location'], ENT_QUOTES | ENT_XML1, 'UTF-8');

            return "    <url>\n"
                ."        <loc>{$location}</loc>\n"
                ."        <changefreq>monthly</changefreq>\n"
                ."        <priority>{$url['priority']}</priority>\n"
                ."    </url>";
        }, $urls);

        $xml = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
            ."<urlset xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\">\n"
            .implode("\n", $entries)."\n"
            ."</urlset>\n";

        return response($xml)->header('Content-Type', 'application/xml; charset=UTF-8');
    }

    public function llms(): Response
    {
        $repository = config('landing.repository_url');
        $release = config('landing.release_url');
        $body = <<<TEXT
# PokOPDS

> Browse OPDS catalogs and download books on supported PocketBook e-readers.

PokOPDS is a standalone app for browsing, searching, bookmarking and downloading books from OPDS 1 and 2 catalogs on PocketBook OS. Downloaded books open in the built-in reader.

## Links

- Source: {$repository}
- Releases: {$release}
- License: AGPL-3.0-or-later
TEXT;

        return response($body."\n")->header('Content-Type', 'text/plain; charset=UTF-8');
    }

    public function health(): Response
    {
        return response('ok', 200)->header('Content-Type', 'text/plain; charset=UTF-8');
    }
}
