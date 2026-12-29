@extends('layouts.site')

@section('content')
<article class="prose-page">
    <h1>Website privacy</h1>
    <p class="prose-intro">What this website records and what stays on your reader.</p>

    @php($analytics = config('landing.analytics.matomo_site_id') && config('landing.analytics.matomo_url'))
    <div class="prose-grid">
        <section>
            <h2>Website analytics</h2>
            @if($analytics)
            <p>With your permission, this website uses Matomo to count page visits, section views and link clicks.</p>
            <p>Analytics stays off until you choose Allow. You can change your choice at any time from the footer. We store your choice in a cookie for 180 days.</p>
            @else
            <p>Website analytics are disabled.</p>
            @endif
        </section>
        <section>
            <h2>The reader app</h2>
            <p>PokOPDS connects to the catalogs and download links you choose. It does not send catalog addresses, passwords, bookmarks, or downloaded books to this website.</p>
            <p>In version 0.2.0, checking for updates contacts GitHub. Automatic checks are off by default. If enabled, they run once a day when you open the app with Wi-Fi connected.</p>
            <p>PokOPDS 0.2.0 asks before loading a cover from another server. Approving the request shares your IP address and the requested cover with that server.</p>
        </section>
        <section>
            <h2>External links</h2>
            <p>Downloads, source code, and documentation are hosted on GitHub. GitHub has its own privacy policy.</p>
        </section>
        @if($analytics)
        <section>
            <h2>Your choice</h2>
            <p><button class="inline-button" type="button" data-consent-open>Change analytics settings</button>.</p>
        </section>
        @endif
    </div>

    <a class="button button-secondary" href="/">Back to PokOPDS</a>
</article>
@endsection
