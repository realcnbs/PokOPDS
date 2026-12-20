@php
    $homePrefix = $path === '/' ? '' : '/';
    $siteUrl = config('landing.site_url');
    $asset = static fn (string $path): string => $path.'?v='.rawurlencode($assetVersion);
    $websiteId = $siteUrl.'/#website';
    $pageId = $canonical.'#webpage';
    $schemaGraph = [
        [
            '@type' => 'WebSite',
            '@id' => $websiteId,
            'url' => $siteUrl.'/',
            'name' => 'PokOPDS',
            'description' => 'Open-source OPDS catalog client for supported PocketBook e-readers.',
            'inLanguage' => 'en',
        ],
        [
            '@type' => 'WebPage',
            '@id' => $pageId,
            'url' => $canonical,
            'name' => $title,
            'description' => $description,
            'isPartOf' => ['@id' => $websiteId],
            'inLanguage' => 'en',
        ],
    ];
    if ($path === '/') {
        $softwareId = $siteUrl.'/#software';
        $schemaGraph[] = [
            '@type' => 'SoftwareApplication',
            '@id' => $softwareId,
            'name' => 'PokOPDS',
            'applicationCategory' => 'UtilitiesApplication',
            'applicationSubCategory' => 'OPDS catalog client',
            'operatingSystem' => 'PocketBook OS',
            'description' => $description,
            'url' => $siteUrl.'/',
            'downloadUrl' => $releaseUrl,
            'softwareHelp' => $repositoryUrl.'#install-and-try-it',
            'sameAs' => $repositoryUrl,
            'image' => $ogImage,
            'screenshot' => $siteUrl.$asset('/assets/screenshots/feed.webp'),
            'license' => 'https://www.gnu.org/licenses/agpl-3.0.html',
            'isAccessibleForFree' => true,
            'featureList' => 'OPDS 1 and OPDS 2 catalog browsing, search, bookmarks, and book downloads',
            'offers' => [
                '@type' => 'Offer',
                'price' => '0',
                'priceCurrency' => 'USD',
            ],
            'mainEntityOfPage' => ['@id' => $pageId],
        ];
        $schemaGraph[1]['mainEntity'] = ['@id' => $softwareId];
    }
    $schema = ['@context' => 'https://schema.org', '@graph' => $schemaGraph];
@endphp
<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ $title }}</title>
    <meta name="description" content="{{ $description }}">
    <meta name="robots" content="index,follow,max-image-preview:large,max-snippet:-1">
    <meta name="referrer" content="strict-origin-when-cross-origin">
    <meta name="theme-color" content="#f4f5f1" media="(prefers-color-scheme: light)">
    <meta name="theme-color" content="#141613" media="(prefers-color-scheme: dark)">
    <link rel="canonical" href="{{ $canonical }}">
    <link rel="icon" href="{{ $asset('/assets/pokopds-mark.svg') }}" type="image/svg+xml">
    <link rel="manifest" href="/manifest.webmanifest">
    <link rel="preload" href="/fonts/NotoSans-Regular.woff2?v=2" as="font" type="font/woff2" crossorigin>
    <link rel="preload" href="/fonts/NotoSans-Bold.woff2?v=2" as="font" type="font/woff2" crossorigin>
    <link rel="stylesheet" href="{{ $asset('/assets/site.css') }}">

    <meta property="og:type" content="website">
    <meta property="og:site_name" content="PokOPDS">
    <meta property="og:title" content="{{ $title }}">
    <meta property="og:description" content="{{ $description }}">
    <meta property="og:url" content="{{ $canonical }}">
    <meta property="og:image" content="{{ $ogImage }}">
    <meta property="og:image:type" content="image/png">
    <meta property="og:image:width" content="1200">
    <meta property="og:image:height" content="630">
    <meta property="og:image:alt" content="PokOPDS, an OPDS catalog client for PocketBook e-readers">
    <meta name="twitter:card" content="summary_large_image">
    <meta name="twitter:title" content="{{ $title }}">
    <meta name="twitter:description" content="{{ $description }}">
    <meta name="twitter:image" content="{{ $ogImage }}">

    <script type="application/ld+json">{!! json_encode($schema, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE) !!}</script>
    <script defer src="/runtime-config.js"></script>
    <script defer src="{{ $asset('/assets/analytics.js') }}"></script>
    <script defer src="{{ $asset('/assets/tour.js') }}"></script>
</head>
<body>
    <a class="skip-link" href="#content">Skip to content</a>
    <header class="site-header">
        <a class="brand" href="/" aria-label="PokOPDS home">
            <img src="{{ $asset('/assets/pokopds-mark.svg') }}" alt="" width="30" height="30">
            <span>PokOPDS</span>
        </a>
        <nav aria-label="Main navigation">
            <a href="{{ $homePrefix }}#screens">Screens</a>
            <a href="{{ $homePrefix }}#compatibility">Compatibility</a>
            <a href="{{ $homePrefix }}#install">Install</a>
            <a href="{{ $repositoryUrl }}" data-track="nav_source">GitHub</a>
        </nav>
    </header>

    <main id="content">
        @yield('content')
    </main>

    <footer class="site-footer">
        <div class="footer-brand">
            <img src="{{ $asset('/assets/pokopds-mark.svg') }}" alt="" width="26" height="26" loading="lazy" decoding="async">
            <strong>PokOPDS</strong>
        </div>
        <p>Open-source community software. Not affiliated with or endorsed by PocketBook or KOReader.</p>
        <div class="footer-links">
            <a href="/privacy">Privacy</a>
            @if(config('landing.analytics.matomo_site_id') && config('landing.analytics.matomo_url'))
                <button type="button" data-consent-open>Analytics settings</button>
            @endif
            <a href="{{ $repositoryUrl }}/tree/main/landing">Website source</a>
        </div>
    </footer>

    <section class="consent" id="analytics-consent" hidden aria-labelledby="consent-title" aria-describedby="consent-copy">
        <div>
            <h2 id="consent-title">Website analytics</h2>
            <p id="consent-copy">May we use Matomo to count page visits, section views and link clicks?</p>
        </div>
        <div class="consent-actions">
            <button class="button button-primary" type="button" data-consent-accept>Allow</button>
            <button class="button button-secondary" type="button" data-consent-reject>Decline</button>
        </div>
    </section>
</body>
</html>
