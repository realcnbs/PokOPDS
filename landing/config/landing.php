<?php

return [
    'site_url' => rtrim(env('POKOPDS_SITE_URL', env('APP_URL', 'http://127.0.0.1:4305')), '/'),
    'repository_url' => env('POKOPDS_REPOSITORY_URL', 'https://github.com/realcnbs/PokOPDS'),
    'release_url' => env('POKOPDS_RELEASE_URL', 'https://github.com/realcnbs/PokOPDS/releases/latest'),
    'asset_version' => env('POKOPDS_ASSET_VERSION', '20261229-3'),
    'analytics' => [
        'matomo_url' => rtrim(env('MATOMO_URL', ''), '/'),
        'matomo_site_id' => env('MATOMO_SITE_ID', ''),
        'require_consent' => filter_var(env('MATOMO_REQUIRE_CONSENT', true), FILTER_VALIDATE_BOOL),
        'use_cookies' => filter_var(env('MATOMO_USE_COOKIES', false), FILTER_VALIDATE_BOOL),
    ],
];
