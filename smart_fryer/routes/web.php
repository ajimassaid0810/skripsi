<?php

use App\Http\Controllers\FryerDashboardController;
use App\Http\Controllers\FryerMonitoringController;
use App\Http\Controllers\FryerPresetController;
use App\Http\Controllers\FryerResultController;
use App\Http\Controllers\FryerResultWebController;
use Illuminate\Support\Facades\Route;

// ── Root → redirect ke Smart Fryer Dashboard
Route::get('/', fn() => redirect()->route('fryer.dashboard'))->name('home');

// ── Dashboard Overview
Route::get('/fryer/dashboard', [FryerDashboardController::class, 'index'])
    ->name('fryer.dashboard');
Route::post('/fryer/dashboard/command', [FryerDashboardController::class, 'sendCommand'])
    ->name('fryer.dashboard.command');

// (Auth Inertia routes tidak dipakai, dinonaktifkan)
// Route::middleware(['auth', 'verified'])->group(function () {
//     Route::inertia('dashboard', 'Dashboard')->name('dashboard');
//     Route::resource('fryer-results', FryerResultController::class);
// });


// ═══════════════════════════════════════════════════
// FRYER DASHBOARD - Blade (tanpa Inertia)
// Route ini bisa diakses tanpa auth untuk kemudahan demo.
// Jika ingin dilindungi auth, tambahkan ->middleware('auth')
// ═══════════════════════════════════════════════════

// Monitoring
Route::get('/fryer/monitoring', [FryerMonitoringController::class, 'index'])
    ->name('fryer.monitoring.index');

// Preset Management
Route::prefix('fryer/presets')->name('fryer.presets.')->group(function () {
    Route::get('/', [FryerPresetController::class, 'index'])->name('index');
    Route::get('/create', [FryerPresetController::class, 'create'])->name('create');
    Route::post('/', [FryerPresetController::class, 'store'])->name('store');
    Route::get('/{preset}/edit', [FryerPresetController::class, 'edit'])->name('edit');
    Route::put('/{preset}', [FryerPresetController::class, 'update'])->name('update');
    Route::delete('/{preset}', [FryerPresetController::class, 'destroy'])->name('destroy');
    Route::post('/{preset}/set-active', [FryerPresetController::class, 'setActive'])->name('set-active');
});

// Hasil Penggorengan
Route::prefix('fryer/results')->name('fryer.results.')->group(function () {
    Route::get('/', [FryerResultWebController::class, 'index'])->name('index');
    Route::get('/create', [FryerResultWebController::class, 'create'])->name('create');
    Route::post('/', [FryerResultWebController::class, 'store'])->name('store');
    Route::get('/{result}', [FryerResultWebController::class, 'show'])->name('show');
});

require __DIR__.'/settings.php';
