@extends('layouts.site')

@php($asset = static fn (string $path): string => $path.'?v='.rawurlencode($assetVersion))

@section('content')
    <section data-section="hero" class="hero" aria-labelledby="hero-title">
      <div class="hero-copy">
        <h1 id="hero-title">A better OPDS browser for PocketBook</h1>
        <p>Find the built-in app clunky? With PokOPDS, you can search a catalog, bookmark an author and download a whole series in one go. Open your books in the PocketBook reader you already use.</p>
        <div class="hero-actions">
          <a class="button button-primary" href="{{ $releaseUrl }}" data-track="hero_download">Download PokOPDS</a>
          <a class="button button-secondary" href="#install" data-track="installation">Installation guide</a>
        </div>
        <p>Using a Kobo? <a class="text-link" href="https://bokopds.com/" data-track="bokopds">Try BokOPDS</a></p>
      </div>
      <figure class="hero-screen">
        <img src="{{ $asset('/assets/screenshots/selection.webp') }}" alt="Persuasion and Northanger Abbey selected in a list of Jane Austen novels" width="758" height="1024" fetchpriority="high">
        <figcaption>Two books selected, ready to download</figcaption>
      </figure>
    </section>
    <section class="section" data-section="features" aria-labelledby="features-title">
      <div class="section-heading">
        <h2 id="features-title">From catalog to bookshelf</h2>
        <p>OPDS is a standard for browsing ebook collections. Add an HTTPS link from a public catalog or your own library server. PokOPDS supports both OPDS 1 and 2.</p>
      </div>
      <dl class="capability-list">
        <div><dt>Find a book</dt><dd>Browse by section or use the catalog’s search. Filter by language and read the description before you download.</dd></div>
        <div><dt>Save your place</dt><dd>Bookmark an author, series or shelf. Give it a name and come straight back next time.</dd></div>
        <div><dt>Pick several books</dt><dd>Keep your selection as you turn pages. Choose a folder and download the books together.</dd></div>
        <div><dt>Stay in control on slow Wi-Fi</dt><dd>When a catalog takes a while, see how long you’ve waited. Give it more time or cancel without leaving the app.</dd></div>
      </dl>
    </section>
    <section class="section" id="screens" data-section="screens" aria-labelledby="screens-title">
      <div class="section-heading">
        <h2 id="screens-title">Inside PokOPDS</h2>
        <p>Explore PokOPDS, including download progress and signed app updates. The screenshots use sample catalogs.</p>
      </div>
      <div class="screen-tour">
        <figure class="tour-preview" aria-live="polite">
          <img id="tour-image" src="{{ $asset('/assets/screenshots/home.webp') }}" alt="Two saved catalogs on the PokOPDS home screen" width="758" height="1024" loading="lazy">
          <figcaption><strong id="tour-title">Catalogs</strong><span id="tour-description">Open a saved catalog or add a new one.</span></figcaption>
        </figure>
        <div class="tour-index" role="group" aria-label="Choose a screenshot">
          <button aria-pressed="true" data-tour-item data-src="{{ $asset('/assets/screenshots/home.webp') }}" data-alt="Two saved catalogs on the PokOPDS home screen" data-title="Catalogs" data-description="Open a saved catalog or add a new one.">Catalogs</button>
          <button aria-pressed="false" data-tour-item data-src="{{ $asset('/assets/screenshots/form.webp') }}" data-alt="New catalog form with the on-screen keyboard" data-title="Add a catalog" data-description="Enter the name and HTTPS address of your library.">Add a catalog</button>
          <button aria-pressed="false" data-tour-item data-src="{{ $asset('/assets/screenshots/feed.webp') }}" data-alt="Sections for new arrivals, authors, series and genres" data-title="Browse" data-description="Follow a catalog’s own sections and shelves.">Browse</button>
          <button aria-pressed="false" data-tour-item data-src="{{ $asset('/assets/screenshots/search.webp') }}" data-alt="Catalog search box above an on-screen keyboard" data-title="Search" data-description="Look up a title, author or keyword in a searchable catalog.">Search</button>
          <button aria-pressed="false" data-tour-item data-src="{{ $asset('/assets/screenshots/preferences.webp') }}" data-alt="English and Russian selected in language preferences" data-title="Languages" data-description="Choose which book languages to show.">Languages</button>
          <button aria-pressed="false" data-tour-item data-src="{{ $asset('/assets/screenshots/app-updates.webp') }}" data-alt="PokOPDS update settings with optional daily checks turned off" data-title="App updates" data-description="Check GitHub for signed app updates. Choose when to install them.">App updates</button>
          <button aria-pressed="false" data-tour-item data-src="{{ $asset('/assets/screenshots/bookmarks.webp') }}" data-alt="Bookmarks for an author and a fiction shelf" data-title="Bookmarks" data-description="Return to a favorite page or rename a bookmark.">Bookmarks</button>
          <button aria-pressed="false" data-tour-item data-src="{{ $asset('/assets/screenshots/detail.webp') }}" data-alt="Persuasion by Jane Austen with a description and format choices" data-title="Book details" data-description="Read the synopsis and choose an available format.">Book details</button>
          <button aria-pressed="false" data-tour-item data-src="{{ $asset('/assets/screenshots/selection.webp') }}" data-alt="Two novels checked in the search results" data-title="Select books" data-description="Select several titles across pages.">Select books</button>
          <button aria-pressed="false" data-tour-item data-src="{{ $asset('/assets/screenshots/batch-download.webp') }}" data-alt="Confirmation screen for two selected books" data-title="Download together" data-description="Check the destination before starting a batch.">Download together</button>
          <button aria-pressed="false" data-tour-item data-src="{{ $asset('/assets/screenshots/batch-folder.webp') }}" data-alt="Creating a Weekend reading folder" data-title="Save location" data-description="Create a folder for the selected titles.">Save location</button>
          <button aria-pressed="false" data-tour-item data-src="{{ $asset('/assets/screenshots/bulk-busy.webp') }}" data-alt="The second of three downloads at 43% with a cancel button" data-title="Download progress" data-description="See how much has downloaded and cancel the remaining queue at any time.">Download progress</button>
          <button aria-pressed="false" data-tour-item data-src="{{ $asset('/assets/screenshots/download-complete.webp') }}" data-alt="List of downloaded files with sizes and destination" data-title="Downloads complete" data-description="See which files were saved and where to find them.">Downloads complete</button>
        </div>
      </div>
    </section>
    <section class="section compatibility" id="compatibility" data-section="compatibility" aria-labelledby="compatibility-title">
      <div class="section-heading">
        <h2 id="compatibility-title">Will it work on my PocketBook?</h2>
        <p>PokOPDS runs on Linux-based PocketBook OS. One ZIP includes both ARM builds. The launcher chooses the right one for your reader.</p>
      </div>
      <div class="compatibility-record">
        <div><span>Tested reader</span><strong>PocketBook Era (PB700)</strong></div>
        <div><span>Firmware</span><strong>6.10.3209</strong></div>
        <div><span>Status</span><strong>Tested on device</strong></div>
      </div>
      <p>Other models are unverified. PocketBook Q support is experimental. Android devices are unsupported.</p>
      <a class="text-link" href="{{ $repositoryUrl }}/blob/main/PORTING.md#coverage-and-distribution">Check model coverage</a>
    </section>
    <section class="section" id="install" data-section="install" aria-labelledby="install-title">
      <div class="section-heading">
        <h2 id="install-title">Install PokOPDS</h2>
        <p>Back up your books and settings first. All you need is a computer and a USB cable.</p>
      </div>
      <ol class="install-list">
        <li><h3>Download and unzip</h3><p>Get the PokOPDS ZIP from the latest release. Extract it on your computer and enable <strong>Show hidden files</strong>.</p></li>
        <li><h3>Copy both items over USB</h3><p>Open the extracted <code>applications</code> folder. Copy <code>PokOPDS.app</code> and the hidden <code>.pokopds</code> folder into the reader’s <code>applications</code> folder. Keep your other apps in place.</p></li>
        <li><h3>Open your first catalog</h3><p>Safely eject the reader, connect to Wi-Fi and go to <strong>Apps → User’s → PokOPDS</strong>. Tap <strong>Add catalog</strong> and enter its HTTPS address. Downloads go to <code>Books/PokOPDS</code> by default.</p></li>
      </ol>
      <div class="install-links">
        <a class="button button-primary" href="{{ $releaseUrl }}" data-track="install_download">Download latest release</a>
        <a class="text-link" href="{{ $repositoryUrl }}#install-and-try-it">Setup, upgrades and removal</a>
        <a class="text-link" href="{{ $repositoryUrl }}#optional-launcher-icon">Add the po icon on PocketBook Era</a>
      </div>
    </section>
    <section class="section project" data-section="project" aria-labelledby="project-title">
      <div><h2 id="project-title">Free and open source</h2><p>PokOPDS is an independent project based on <a href="https://github.com/realcnbs/BokOPDS">BokOPDS for Kobo</a> and KOReader. Tried it on a different PocketBook? Share your model and firmware to help other readers.</p></div>
      <a class="button button-secondary" href="{{ $repositoryUrl }}/issues" data-track="issues">Report an issue</a>
    </section>
@endsection
