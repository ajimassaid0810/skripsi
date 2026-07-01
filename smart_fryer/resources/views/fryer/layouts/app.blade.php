<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <title>@yield('title', 'Smart Fryer') — Dashboard</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --sidebar-width: 250px;
            --topbar-height: 60px;
            --sidebar-bg: #0f172a;
            --sidebar-hover: rgba(255,255,255,.07);
            --sidebar-active: rgba(251,191,36,.12);
            --sidebar-active-border: #fbbf24;
            --accent: #fbbf24;
        }
        * { box-sizing: border-box; }
        body {
            font-family: 'Inter', sans-serif;
            background: #f1f5f9;
            font-size: .875rem;
            color: #1e293b;
        }

        /* ── Sidebar ─────────────────────────────────── */
        #sidebar {
            width: var(--sidebar-width);
            min-height: 100vh;
            background: var(--sidebar-bg);
            position: fixed;
            top: 0; left: 0;
            z-index: 1040;
            display: flex;
            flex-direction: column;
            border-right: 1px solid rgba(255,255,255,.06);
        }
        .sidebar-brand {
            height: var(--topbar-height);
            display: flex;
            align-items: center;
            padding: 0 1.5rem;
            background: rgba(0,0,0,.2);
            border-bottom: 1px solid rgba(255,255,255,.06);
            gap: 10px;
            text-decoration: none;
        }
        .sidebar-brand .brand-icon {
            width: 36px; height: 36px;
            background: var(--accent);
            border-radius: 10px;
            display: flex; align-items: center; justify-content: center;
            font-size: 18px;
            flex-shrink: 0;
        }
        .sidebar-brand .brand-text {
            line-height: 1.2;
        }
        .sidebar-brand .brand-name {
            font-weight: 700;
            font-size: .95rem;
            color: #fff;
        }
        .sidebar-brand .brand-sub {
            font-size: .67rem;
            color: #64748b;
            letter-spacing: .3px;
        }
        .sidebar-nav { flex: 1; padding: 16px 12px; overflow-y: auto; }
        .nav-section {
            font-size: .65rem;
            font-weight: 700;
            letter-spacing: 1.2px;
            text-transform: uppercase;
            color: #475569;
            padding: 16px 10px 6px;
        }
        .sidebar-nav .nav-link {
            color: #94a3b8;
            border-radius: 8px;
            padding: 9px 12px;
            margin-bottom: 2px;
            font-size: .83rem;
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 10px;
            transition: all .15s;
            border-left: 3px solid transparent;
        }
        .sidebar-nav .nav-link:hover {
            background: var(--sidebar-hover);
            color: #e2e8f0;
        }
        .sidebar-nav .nav-link.active {
            background: var(--sidebar-active);
            color: var(--accent);
            border-left-color: var(--sidebar-active-border);
        }
        .sidebar-nav .nav-link i {
            font-size: 16px;
            flex-shrink: 0;
        }
        .sidebar-footer {
            padding: 12px 16px;
            border-top: 1px solid rgba(255,255,255,.06);
            font-size: .72rem;
            color: #475569;
            line-height: 1.6;
        }

        /* ── Main wrapper ────────────────────────────── */
        #main-wrapper {
            margin-left: var(--sidebar-width);
            min-height: 100vh;
            display: flex;
            flex-direction: column;
        }

        /* ── Topbar ──────────────────────────────────── */
        #topbar {
            height: var(--topbar-height);
            background: #fff;
            border-bottom: 1px solid #e2e8f0;
            display: flex;
            align-items: center;
            padding: 0 1.75rem;
            position: sticky;
            top: 0;
            z-index: 1030;
            gap: 12px;
        }
        .topbar-title {
            font-weight: 700;
            font-size: .95rem;
            color: #0f172a;
            flex: 1;
        }
        .topbar-breadcrumb {
            font-size: .75rem;
            color: #94a3b8;
            font-weight: 400;
        }

        /* ── Content ─────────────────────────────────── */
        #content { flex: 1; padding: 1.5rem 1.75rem; }

        /* ── Stat card ───────────────────────────────── */
        .stat-card {
            background: #fff;
            border-radius: 12px;
            border: 1px solid #e2e8f0;
            padding: 1.1rem 1.25rem;
            height: 100%;
        }
        .stat-card .stat-icon {
            width: 44px; height: 44px;
            border-radius: 10px;
            display: flex; align-items: center; justify-content: center;
            font-size: 20px;
            flex-shrink: 0;
        }
        .stat-card .stat-label {
            font-size: .72rem;
            color: #64748b;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: .5px;
        }
        .stat-card .stat-value {
            font-size: 1.7rem;
            font-weight: 700;
            color: #0f172a;
            line-height: 1;
        }
        .stat-card .stat-sub {
            font-size: .76rem;
            color: #94a3b8;
            margin-top: 2px;
        }

        /* ── Card umum ───────────────────────────────── */
        .sf-card {
            background: #fff;
            border-radius: 12px;
            border: 1px solid #e2e8f0;
            overflow: hidden;
        }
        .sf-card-header {
            padding: .85rem 1.25rem;
            border-bottom: 1px solid #f1f5f9;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }
        .sf-card-title {
            font-weight: 700;
            font-size: .85rem;
            color: #0f172a;
        }
        .sf-card-body { padding: 1.25rem; }

        /* ── Status badge ────────────────────────────── */
        .sf-badge {
            display: inline-block;
            padding: .3em .85em;
            border-radius: 20px;
            font-size: .75rem;
            font-weight: 700;
            letter-spacing: .3px;
        }
        .sf-badge-ready    { background: #dcfce7; color: #15803d; }
        .sf-badge-cooking  { background: #dbeafe; color: #1d4ed8; }
        .sf-badge-heating  { background: #fef9c3; color: #a16207; }
        .sf-badge-done     { background: #dcfce7; color: #15803d; }
        .sf-badge-danger   { background: #fee2e2; color: #dc2626; }
        .sf-badge-error    { background: #fee2e2; color: #dc2626; }
        .sf-badge-hot      { background: #ffedd5; color: #c2410c; }
        .sf-badge-offline  { background: #f1f5f9; color: #64748b; }

        /* ── Temp display ────────────────────────────── */
        .temp-big {
            font-size: 3.2rem;
            font-weight: 800;
            letter-spacing: -2px;
            line-height: 1;
        }

        /* ── Info row ────────────────────────────────── */
        .info-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 7px 0;
            border-bottom: 1px solid #f8fafc;
            font-size: .82rem;
        }
        .info-row:last-child { border-bottom: none; }
        .info-label { color: #64748b; font-weight: 500; }
        .info-value { font-weight: 600; }

        /* ── Komponen badge inline ───────────────────── */
        .comp-badge {
            font-size: .72rem;
            padding: .2em .6em;
            border-radius: 8px;
            font-weight: 600;
        }
        .comp-ok    { background: #dcfce7; color: #15803d; }
        .comp-warn  { background: #fef9c3; color: #a16207; }
        .comp-err   { background: #fee2e2; color: #dc2626; }
        .comp-idle  { background: #f1f5f9; color: #64748b; }
        .comp-on    { background: #fef9c3; color: #a16207; }

        /* ── Alert ───────────────────────────────────── */
        .sf-alert {
            border-radius: 10px;
            padding: .75rem 1rem;
            font-size: .83rem;
            border: 1px solid;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        .sf-alert-success { background: #f0fdf4; border-color: #bbf7d0; color: #15803d; }
        .sf-alert-warning { background: #fffbeb; border-color: #fde68a; color: #92400e; }
        .sf-alert-danger  { background: #fef2f2; border-color: #fecaca; color: #b91c1c; }
        .sf-alert-info    { background: #eff6ff; border-color: #bfdbfe; color: #1d4ed8; }

        /* ── Chart bar mini ──────────────────────────── */
        .mini-chart { display: flex; align-items: flex-end; gap: 3px; height: 50px; }
        .mini-bar {
            flex: 1;
            background: #3b82f6;
            border-radius: 3px 3px 0 0;
            min-height: 4px;
            position: relative;
            transition: opacity .2s;
        }
        .mini-bar:hover { opacity: .7; }

        /* ── Result card ─────────────────────────────── */
        .result-card {
            display: flex;
            gap: 12px;
            padding: 10px;
            border-radius: 10px;
            border: 1px solid #e2e8f0;
            margin-bottom: 10px;
            background: #fff;
        }
        .result-photo {
            width: 60px; height: 60px;
            border-radius: 8px;
            object-fit: cover;
            flex-shrink: 0;
            background: #f1f5f9;
            display: flex; align-items: center; justify-content: center;
            color: #94a3b8;
        }

        /* ── Table ───────────────────────────────────── */
        .sf-table { font-size: .8rem; }
        .sf-table thead th {
            background: #f8fafc;
            font-weight: 700;
            font-size: .72rem;
            text-transform: uppercase;
            letter-spacing: .5px;
            color: #64748b;
            border-bottom: 2px solid #e2e8f0;
            padding: 10px 12px;
        }
        .sf-table td { padding: 9px 12px; vertical-align: middle; }

        /* ── Tombol ──────────────────────────────────── */
        .btn-sf-primary {
            background: #0f172a;
            color: #fff;
            border: none;
            border-radius: 8px;
            padding: 8px 18px;
            font-size: .83rem;
            font-weight: 600;
            transition: background .15s;
        }
        .btn-sf-primary:hover { background: #1e293b; color: #fff; }
        .btn-sf-success {
            background: #16a34a;
            color: #fff;
            border: none;
            border-radius: 8px;
            padding: 8px 18px;
            font-size: .83rem;
            font-weight: 600;
        }
        .btn-sf-success:hover { background: #15803d; color: #fff; }

        /* ── Responsive ──────────────────────────────── */
        @media (max-width: 768px) {
            #sidebar { display: none; }
            #main-wrapper { margin-left: 0; }
        }
    </style>
    @stack('styles')
</head>
<body>

<!-- ══════════════ SIDEBAR ══════════════ -->
<nav id="sidebar">
    <a href="{{ route('fryer.dashboard') }}" class="sidebar-brand">
        <div class="brand-icon">🔥</div>
        <div class="brand-text">
            <div class="brand-name">Smart Fryer</div>
            <div class="brand-sub">ESP32 + MAX6675 Monitoring</div>
        </div>
    </a>

    <div class="sidebar-nav">
        {{-- UTAMA --}}
        <div class="nav-section">Utama</div>
        <a href="{{ route('fryer.dashboard') }}"
           class="nav-link @if(request()->routeIs('fryer.dashboard')) active @endif">
            <i class="bi bi-grid-1x2"></i> Dashboard
        </a>
        <a href="{{ route('fryer.monitoring.index') }}"
           class="nav-link @if(request()->routeIs('fryer.monitoring.*')) active @endif">
            <i class="bi bi-activity"></i> Monitoring
        </a>

        {{-- KONFIGURASI --}}
        <div class="nav-section">Konfigurasi</div>
        <a href="{{ route('fryer.presets.index') }}"
           class="nav-link @if(request()->routeIs('fryer.presets.*')) active @endif">
            <i class="bi bi-sliders2"></i> Preset Penggorengan
        </a>

        {{-- DATA --}}
        <div class="nav-section">Data & Laporan</div>
        <a href="{{ route('fryer.results.index') }}"
           class="nav-link @if(request()->routeIs('fryer.results.*') && !request()->routeIs('fryer.results.create')) active @endif">
            <i class="bi bi-card-checklist"></i> Riwayat Hasil
        </a>
        <a href="{{ route('fryer.results.create') }}"
           class="nav-link @if(request()->routeIs('fryer.results.create')) active @endif">
            <i class="bi bi-upload"></i> Upload Hasil
        </a>

        {{-- API --}}
        <div class="nav-section">Integrasi</div>
        <a href="{{ url('/api/fryer/monitoring/latest?device_code=FRYER-001') }}" target="_blank" class="nav-link">
            <i class="bi bi-braces"></i> API Monitoring
        </a>
        <a href="{{ url('/api/fryer/presets/active?device_code=FRYER-001') }}" target="_blank" class="nav-link">
            <i class="bi bi-braces-asterisk"></i> API Preset
        </a>
    </div>

    <div class="sidebar-footer">
        Smart Fryer Dashboard v1.0<br>
        Laravel {{ app()->version() }} · PHP {{ PHP_MAJOR_VERSION }}.{{ PHP_MINOR_VERSION }}
    </div>
</nav>

<!-- ══════════════ MAIN WRAPPER ══════════════ -->
<div id="main-wrapper">

    <!-- TOPBAR -->
    <div id="topbar">
        <div>
            <div class="topbar-title">@yield('page-title', 'Dashboard')</div>
            <div class="topbar-breadcrumb">@yield('page-breadcrumb', 'Smart Fryer / Dashboard')</div>
        </div>
        <div class="ms-auto d-flex align-items-center gap-3">
            {{-- Device selector --}}
            <form method="GET" action="{{ request()->url() }}" class="d-flex align-items-center gap-2">
                <select name="device_code" onchange="this.form.submit()"
                        class="form-select form-select-sm" style="font-size:.78rem; width:140px;">
                    @foreach(\App\Models\Device::orderBy('device_code')->get() as $dev)
                        <option value="{{ $dev->device_code }}"
                            {{ request()->query('device_code', 'FRYER-001') === $dev->device_code ? 'selected' : '' }}>
                            {{ $dev->device_code }}
                        </option>
                    @endforeach
                    @if(\App\Models\Device::count() === 0)
                        <option value="FRYER-001">FRYER-001</option>
                    @endif
                </select>
            </form>
            <small class="text-muted">{{ now()->format('d M Y, H:i') }}</small>
        </div>
    </div>

    <!-- CONTENT -->
    <div id="content">
        {{-- Flash messages --}}
        @if(session('success'))
            <div class="sf-alert sf-alert-success mb-3">
                <i class="bi bi-check-circle-fill"></i> {{ session('success') }}
            </div>
        @endif
        @if(session('error'))
            <div class="sf-alert sf-alert-danger mb-3">
                <i class="bi bi-exclamation-triangle-fill"></i> {{ session('error') }}
            </div>
        @endif
        @if($errors->any())
            <div class="sf-alert sf-alert-danger mb-3">
                <i class="bi bi-x-circle-fill"></i>
                <ul class="mb-0 ps-3">
                    @foreach($errors->all() as $e)<li>{{ $e }}</li>@endforeach
                </ul>
            </div>
        @endif

        @yield('content')
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
@stack('scripts')
</body>
</html>
