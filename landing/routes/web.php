<?php

use App\Http\Controllers\LandingPageController;
use App\Http\Controllers\LandingRuntimeController;
use Illuminate\Support\Facades\Route;

Route::get('/', [LandingPageController::class, 'home']);
Route::get('/privacy', [LandingPageController::class, 'privacy']);

Route::get('/runtime-config.js', [LandingRuntimeController::class, 'runtimeConfig']);
Route::get('/robots.txt', [LandingRuntimeController::class, 'robots']);
Route::get('/sitemap.xml', [LandingRuntimeController::class, 'sitemap']);
Route::get('/llms.txt', [LandingRuntimeController::class, 'llms']);
Route::get('/healthz', [LandingRuntimeController::class, 'health']);
