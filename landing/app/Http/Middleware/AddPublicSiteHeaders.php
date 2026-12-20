<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class AddPublicSiteHeaders
{
    public function handle(Request $request, Closure $next): Response
    {
        $requestPath = parse_url($request->getRequestUri(), PHP_URL_PATH) ?: '/';
        if ($requestPath === '/index.php' || ($requestPath !== '/' && str_ends_with($requestPath, '/'))) {
            $canonicalPath = $requestPath === '/index.php' ? '/' : rtrim($requestPath, '/');
            $query = $request->getQueryString();
            $location = config('landing.site_url').$canonicalPath.($query ? '?'.$query : '');

            return redirect()->away($location, 301);
        }

        /** @var Response $response */
        $response = $next($request);

        $response->headers->set('X-Content-Type-Options', 'nosniff');
        $response->headers->set('X-Frame-Options', 'DENY');
        $response->headers->set('Referrer-Policy', 'strict-origin-when-cross-origin');
        $response->headers->set('Permissions-Policy', 'camera=(), microphone=(), geolocation=(), payment=()');
        $response->headers->set('Content-Security-Policy', $this->contentSecurityPolicy());

        if (app()->environment('production')) {
            $response->headers->set('Strict-Transport-Security', 'max-age=31536000; includeSubDomains');
        }

        if ($response->isSuccessful() && in_array($requestPath, ['/', '/privacy'], true)) {
            // Prevent Cloudflare from injecting a separate analytics beacon before consent.
            $response->headers->set('Cache-Control', 'public, no-transform, max-age=300, s-maxage=3600, stale-while-revalidate=86400');
        } elseif ($response->isSuccessful() && in_array($requestPath, ['/robots.txt', '/sitemap.xml', '/llms.txt'], true)) {
            $response->headers->set('Cache-Control', 'public, max-age=3600, s-maxage=86400');
        }

        return $response;
    }

    private function contentSecurityPolicy(): string
    {
        $scriptSources = ["'self'"];
        $connectSources = ["'self'"];
        $imageSources = ["'self'", 'data:'];
        $matomoUrl = (string) config('landing.analytics.matomo_url');
        $scheme = parse_url($matomoUrl, PHP_URL_SCHEME);
        $host = parse_url($matomoUrl, PHP_URL_HOST);
        $port = parse_url($matomoUrl, PHP_URL_PORT);

        if (in_array($scheme, ['http', 'https'], true) && is_string($host) && $host !== '') {
            $origin = $scheme.'://'.$host.($port ? ':'.$port : '');
            $scriptSources[] = $origin;
            $connectSources[] = $origin;
            $imageSources[] = $origin;
        }

        return implode('; ', [
            "default-src 'self'",
            'script-src '.implode(' ', array_unique($scriptSources)),
            "style-src 'self'",
            "font-src 'self'",
            'img-src '.implode(' ', array_unique($imageSources)),
            'connect-src '.implode(' ', array_unique($connectSources)),
            "object-src 'none'",
            "base-uri 'self'",
            "form-action 'none'",
            "frame-ancestors 'none'",
            "manifest-src 'self'",
            'upgrade-insecure-requests',
        ]).';';
    }
}
