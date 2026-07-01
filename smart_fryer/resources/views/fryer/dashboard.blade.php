@extends('fryer.layouts.app')

@section('title', 'Dashboard')
@section('page-title', 'Dashboard Overview')
@section('page-breadcrumb', 'Smart Fryer / Dashboard')

@php
    $currentStatus = strtoupper($latestLog->readiness_status ?? $latestLog->status ?? 'OFFLINE');
    $statusBadge = match (true) {
        $currentStatus === 'READY' => 'bg-success',
        $currentStatus === 'MENGGORENG' => 'bg-primary',
        $currentStatus === 'SELESAI' => 'bg-success',
        $currentStatus === 'SELESAI DIKONFIRMASI' => 'bg-success',
        $currentStatus === 'MENUNGGU KONFIRMASI' => 'bg-warning text-dark',
        str_contains($currentStatus, 'BELUM READY') => 'bg-warning text-dark',
        str_contains($currentStatus, 'TERLALU PANAS') => 'bg-danger',
        str_contains($currentStatus, 'BAHAYA') => 'bg-danger',
        str_contains($currentStatus, 'ERROR') => 'bg-danger',
        default => 'bg-secondary',
    };
    $waitingConfirmation = (bool) ($latestLog?->waiting_confirmation ?? false);
    $processFinished = (bool) ($latestLog?->process_finished ?? false);
    $finishStandbyMode = strtoupper($latestLog?->finish_standby_mode ?? 'OFF');
@endphp

@section('content')
<div class="row g-3 mb-4">
    <div class="col-6 col-lg-3">
        <div class="stat-card">
            <div class="d-flex align-items-center gap-3">
                <div class="stat-icon" style="background:#eff6ff;color:#2563eb"><i class="bi bi-hdd-network"></i></div>
                <div>
                    <div class="stat-label">Total Log</div>
                    <div class="stat-value">{{ $totalLogs }}</div>
                </div>
            </div>
        </div>
    </div>
    <div class="col-6 col-lg-3">
        <div class="stat-card">
            <div class="d-flex align-items-center gap-3">
                <div class="stat-icon" style="background:#f0fdf4;color:#16a34a"><i class="bi bi-check2-circle"></i></div>
                <div>
                    <div class="stat-label">Batch Selesai</div>
                    <div class="stat-value">{{ $completedBatches }}</div>
                </div>
            </div>
        </div>
    </div>
    <div class="col-6 col-lg-3">
        <div class="stat-card">
            <div class="d-flex align-items-center gap-3">
                <div class="stat-icon" style="background:#fefce8;color:#ca8a04"><i class="bi bi-camera"></i></div>
                <div>
                    <div class="stat-label">Hasil Upload</div>
                    <div class="stat-value">{{ $totalResults }}</div>
                </div>
            </div>
        </div>
    </div>
    <div class="col-6 col-lg-3">
        <div class="stat-card">
            <div class="d-flex align-items-center gap-3">
                <div class="stat-icon" style="background:#eef2ff;color:#4338ca"><i class="bi bi-broadcast-pin"></i></div>
                <div>
                    <div class="stat-label">Status Saat Ini</div>
                    <div class="mt-1"><span class="badge {{ $statusBadge }}">{{ $currentStatus }}</span></div>
                </div>
            </div>
        </div>
    </div>
</div>

@if($waitingConfirmation)
<div class="sf-alert sf-alert-warning mb-4">
    <i class="bi bi-bell-fill"></i>
    <div>
        <strong>Batch selesai dan menunggu konfirmasi operator.</strong>
        Buzzer tetap aktif sampai command <code>FINISH</code> dikirim dari halaman monitoring atau mobile app.
    </div>
</div>
@endif

@if($pendingUploadLog)
<div class="sf-alert sf-alert-warning mb-4">
    <i class="bi bi-clock-history"></i>
    <div>
        <strong>Log #{{ $pendingUploadLog->id }} sudah selesai</strong> dan belum memiliki hasil upload.
        <a href="{{ route('fryer.results.create', ['log_id' => $pendingUploadLog->id]) }}" class="ms-2 fw-bold">Upload Sekarang -></a>
    </div>
</div>
@endif

<div class="row g-3 mb-4">
    <div class="col-lg-4">
        <div class="sf-card h-100">
            <div class="sf-card-header">
                <div class="sf-card-title"><i class="bi bi-activity me-2"></i>Kondisi Perangkat</div>
            </div>
            <div class="sf-card-body">
                <div class="mb-3">
                    <div class="text-muted" style="font-size:.8rem;">Device</div>
                    <div class="fw-bold">{{ $deviceCode }}</div>
                </div>
                <div class="mb-3">
                    <div class="text-muted" style="font-size:.8rem;">Suhu Terakhir</div>
                    <div class="fs-2 fw-bold">
                        {{ $latestLog?->temperature !== null ? number_format($latestLog->temperature, 1).' C' : '-' }}
                    </div>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom">
                    <span class="text-muted">Sensor</span>
                    <span>{{ $latestLog?->sensor_status ?? 'BELUM DIBACA' }}</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom">
                    <span class="text-muted">Motor Posisi</span>
                    <span>{{ $latestLog?->motor_status ?? 'OFF' }}</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom">
                    <span class="text-muted">Motor Step Saat Ini</span>
                    <span>{{ $latestLog?->motor_step_current ?? 0 }}</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom">
                    <span class="text-muted">Menunggu Konfirmasi</span>
                    <span>{{ $waitingConfirmation ? 'YA' : 'TIDAK' }}</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom">
                    <span class="text-muted">Finish Terkonfirmasi</span>
                    <span>{{ $processFinished && ! $waitingConfirmation ? 'YA' : 'TIDAK' }}</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom">
                    <span class="text-muted">Buzzer</span>
                    <span>{{ $latestLog?->buzzer_status ?? 'OFF' }}</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom">
                    <span class="text-muted">Online</span>
                    <span>{{ $latestLog?->online_status ?? 'OFFLINE' }}</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom">
                    <span class="text-muted">Proses Aktif</span>
                    <span>{{ $latestLog?->process_active ? 'YA' : 'TIDAK' }}</span>
                </div>
                <div class="d-flex justify-content-between pt-2">
                    <span class="text-muted">Sisa Waktu</span>
                    <span>{{ $latestLog?->remaining_time ?? 0 }} detik</span>
                </div>
            </div>
        </div>
    </div>

    <div class="col-lg-4">
        <div class="sf-card h-100">
            <div class="sf-card-header">
                <div class="sf-card-title"><i class="bi bi-sliders me-2"></i>Preset Aktif</div>
            </div>
            <div class="sf-card-body">
                @if($activePreset)
                <div class="fw-bold mb-3">{{ $activePreset->preset_name }}</div>
                <div class="d-flex justify-content-between py-2 border-bottom">
                    <span class="text-muted">Min Temp</span>
                    <span>{{ number_format($activePreset->min_temp, 1) }} C</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom">
                    <span class="text-muted">Max Temp</span>
                    <span>{{ number_format($activePreset->max_temp, 1) }} C</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom">
                    <span class="text-muted">Danger Temp</span>
                    <span>{{ number_format($activePreset->danger_temp, 1) }} C</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom">
                    <span class="text-muted">Durasi</span>
                    <span>{{ $activePreset->duration_seconds }} detik</span>
                </div>
                <div class="d-flex justify-content-between py-2 border-bottom">
                    <span class="text-muted">Motor OPEN / CLOSE</span>
                    <span>{{ $activePreset->motor_open_step }}/{{ $activePreset->motor_close_step }}</span>
                </div>
                <div class="d-flex justify-content-between pt-2">
                    <span class="text-muted">Motor LOW / MED / HIGH</span>
                    <span>{{ $activePreset->motor_low_step }}/{{ $activePreset->motor_medium_step }}/{{ $activePreset->motor_high_step }}</span>
                </div>
                @else
                <div class="text-muted">Belum ada preset aktif. Sistem akan memakai nilai default seperti di firmware ESP32.</div>
                @endif
            </div>
        </div>
    </div>

    <div class="col-lg-4">
        <div class="sf-card h-100">
            <div class="sf-card-header">
                <div class="sf-card-title"><i class="bi bi-pie-chart me-2"></i>Distribusi Hasil</div>
            </div>
            <div class="sf-card-body">
                @if($totalResults > 0)
                <canvas id="chartQuality" height="220"></canvas>
                @else
                <div class="text-muted py-5 text-center">Belum ada hasil upload.</div>
                @endif
            </div>
        </div>
    </div>
</div>

<div class="row g-3 mb-4">
    <div class="col-lg-8">
        <div class="sf-card h-100">
            <div class="sf-card-header">
                <div class="sf-card-title"><i class="bi bi-graph-up-arrow me-2"></i>Tren Log Terbaru</div>
                <small class="text-muted">24 data terakhir dari endpoint log ESP32</small>
            </div>
            <div class="sf-card-body">
                @if(count($chartLogs) > 0)
                <canvas id="chartLogs" height="240"></canvas>
                @else
                <div class="text-muted text-center py-5">Belum ada log masuk dari perangkat.</div>
                @endif
            </div>
        </div>
    </div>

    <div class="col-lg-4">
        <div class="sf-card h-100">
            <div class="sf-card-header">
                <div class="sf-card-title"><i class="bi bi-images me-2"></i>Hasil Terbaru</div>
                <a href="{{ route('fryer.results.index') }}" style="font-size:.78rem">Lihat semua -></a>
            </div>
            <div class="sf-card-body">
                @forelse($recentResults as $r)
                <div class="result-card">
                    @if($r->image_url)
                    <img src="{{ $r->image_url }}" class="result-photo" alt="Foto hasil">
                    @else
                    <div class="result-photo"><i class="bi bi-image" style="font-size:20px"></i></div>
                    @endif
                    <div class="flex-grow-1">
                        <div class="fw-bold" style="font-size:.83rem">{{ $r->preset_name ?? 'Default' }}</div>
                        <div style="font-size:.75rem;color:#64748b">
                            {{ $r->final_temperature ? number_format($r->final_temperature, 1).' C' : '-' }}
                            | {{ $r->duration_seconds ? $r->duration_seconds.' detik' : '-' }}
                        </div>
                        <div class="mt-1">
                            <span class="sf-badge {{ $r->result_status === 'baik' ? 'sf-badge-ready' : ($r->result_status === 'kurang_baik' ? 'sf-badge-heating' : ($r->result_status === 'gosong' ? 'sf-badge-danger' : 'sf-badge-error')) }}">
                                {{ ucfirst(str_replace('_', ' ', $r->result_status)) }}
                            </span>
                        </div>
                    </div>
                </div>
                @empty
                <div class="text-muted text-center py-5">Belum ada hasil upload.</div>
                @endforelse
            </div>
        </div>
    </div>
</div>

<div class="sf-card mb-4">
    <div class="sf-card-header">
        <div class="sf-card-title"><i class="bi bi-list-ul me-2"></i>Riwayat Batch Selesai</div>
    </div>
    <div class="sf-card-body p-0">
        <div class="table-responsive">
            <table class="table sf-table mb-0">
                <thead>
                    <tr>
                        <th>Log ID</th>
                        <th>Preset</th>
                        <th>Suhu Akhir</th>
                        <th>Durasi</th>
                        <th>Status</th>
                        <th>Wait Confirm</th>
                        <th>Upload</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($finishedHistory as $item)
                    @php
                        $log = $item['log'];
                        $result = $item['result'];
                    @endphp
                    <tr>
                        <td class="text-muted">#{{ $log->id }}</td>
                        <td class="fw-bold">{{ $log->preset_name ?? 'Default' }}</td>
                        <td>{{ $log->temperature !== null ? number_format($log->temperature, 1).' C' : '-' }}</td>
                        <td>{{ $log->duration_seconds ? $log->duration_seconds.' detik' : '-' }}</td>
                        <td><span class="badge {{ ($log->waiting_confirmation ?? false) ? 'bg-warning text-dark' : 'bg-success' }}">{{ $log->status ?? 'SELESAI' }}</span></td>
                        <td>{{ ($log->waiting_confirmation ?? false) ? 'YA' : 'TIDAK' }}</td>
                        <td>
                            @if($result)
                            <a href="{{ route('fryer.results.show', $result) }}" class="btn btn-sm btn-outline-primary">Detail</a>
                            @else
                            <a href="{{ route('fryer.results.create', ['log_id' => $log->id]) }}" class="btn btn-sm btn-sf-success">Upload</a>
                            @endif
                        </td>
                    </tr>
                    @empty
                    <tr>
                        <td colspan="7" class="text-center py-4 text-muted">Belum ada batch selesai.</td>
                    </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
</div>

<div class="sf-card">
    <div class="sf-card-header">
        <div class="sf-card-title"><i class="bi bi-clock-history me-2"></i>Log Monitoring Terbaru</div>
    </div>
    <div class="sf-card-body p-0">
        <div class="table-responsive">
            <table class="table sf-table mb-0">
                <thead>
                    <tr>
                        <th>Waktu</th>
                        <th>Suhu</th>
                        <th>Status</th>
                        <th>Sensor</th>
                        <th>Motor</th>
                        <th>Buzzer</th>
                        <th>Finish</th>
                        <th>Sisa</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($recentLogs->reverse() as $log)
                    <tr>
                        <td>{{ $log->created_at?->format('H:i:s') }}</td>
                        <td>{{ $log->temperature !== null ? number_format($log->temperature, 1).' C' : '-' }}</td>
                        <td>{{ $log->readiness_status ?? $log->status ?? 'OFFLINE' }}</td>
                        <td>{{ $log->sensor_status ?? '-' }}</td>
                        <td>{{ $log->motor_status ?? '-' }}</td>
                        <td>{{ $log->buzzer_status ?? '-' }}</td>
                        <td>{{ ($log->waiting_confirmation ?? false) ? 'WAIT' : (($log->process_finished ?? false) ? 'DONE' : '-') }}</td>
                        <td>{{ $log->remaining_time ?? 0 }}</td>
                    </tr>
                    @empty
                    <tr>
                        <td colspan="8" class="text-center py-4 text-muted">Belum ada log monitoring.</td>
                    </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
</div>
@endsection

@push('scripts')
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.7/dist/chart.umd.min.js"></script>
<script>
@if(count($chartLogs) > 0)
(function () {
    const data = @json($chartLogs);

    new Chart(document.getElementById('chartLogs'), {
        type: 'line',
        data: {
            labels: data.map((item) => item.time),
            datasets: [
                {
                    label: 'Suhu (C)',
                    data: data.map((item) => item.temperature),
                    borderColor: '#2563eb',
                    backgroundColor: 'rgba(37,99,235,0.08)',
                    fill: true,
                    tension: 0.28,
                    pointRadius: 2,
                    borderWidth: 2,
                },
                {
                    label: 'Sisa Waktu (detik)',
                    data: data.map((item) => item.remaining),
                    borderColor: '#f59e0b',
                    backgroundColor: 'rgba(245,158,11,0.04)',
                    fill: false,
                    tension: 0.2,
                    pointRadius: 0,
                    borderDash: [6, 4],
                    yAxisID: 'y1',
                }
            ]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: { position: 'bottom' }
            },
            scales: {
                y: {
                    title: { display: true, text: 'Suhu (C)' }
                },
                y1: {
                    position: 'right',
                    title: { display: true, text: 'Sisa Waktu' },
                    grid: { drawOnChartArea: false }
                }
            }
        }
    });
})();
@endif

@if($totalResults > 0)
(function () {
    const stats = @json($qualityStats);
    const labels = [];
    const values = [];
    const colors = [];
    const colorMap = { baik: '#22c55e', kurang_baik: '#eab308', gosong: '#ef4444', gagal: '#64748b' };
    const labelMap = { baik: 'Baik', kurang_baik: 'Kurang Baik', gosong: 'Gosong', gagal: 'Gagal' };

    Object.entries(stats).forEach(([key, value]) => {
        labels.push(labelMap[key] || key);
        values.push(value);
        colors.push(colorMap[key] || '#94a3b8');
    });

    new Chart(document.getElementById('chartQuality'), {
        type: 'doughnut',
        data: {
            labels: labels,
            datasets: [{ data: values, backgroundColor: colors, borderWidth: 2, borderColor: '#fff' }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: { position: 'bottom' }
            }
        }
    });
})();
@endif
</script>
@endpush
