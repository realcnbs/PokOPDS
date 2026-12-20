<?php

namespace App\Http\Controllers;

use Illuminate\View\View;

class LandingPageController extends Controller
{
    public function home(): View
    {
        return view('pages.home', $this->pageData(
            '/',
            'PokOPDS — A better OPDS browser for PocketBook',
            'Search OPDS catalogs, bookmark authors and download several books at once on your PocketBook. Free and open source, tested on the PocketBook Era.'
        ));
    }

    public function privacy(): View
    {
        return view('pages.privacy', $this->pageData(
            '/privacy',
            'Privacy policy for the PokOPDS website',
            'Learn how PokOPDS uses optional Matomo analytics on its website and keeps catalog addresses, passwords, bookmarks, and downloaded books on your reader.'
        ));
    }

    /** @return array<string, mixed> */
    private function pageData(string $path, string $title, string $description): array
    {
        $siteUrl = config('landing.site_url');

        return [
            'path' => $path,
            'title' => $title,
            'description' => $description,
            'canonical' => $path === '/' ? $siteUrl : $siteUrl.$path,
            'repositoryUrl' => config('landing.repository_url'),
            'releaseUrl' => config('landing.release_url'),
            'assetVersion' => config('landing.asset_version'),
            'ogImage' => $siteUrl.'/assets/og-card.png?v='.rawurlencode(config('landing.asset_version')),
        ];
    }
}
