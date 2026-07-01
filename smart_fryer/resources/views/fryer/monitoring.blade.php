@extends('fryer.layouts.app')
@section('title', 'Monitoring')
@section('page-title', 'Monitoring - ' . $deviceCode)

@push('styles')
<style>
    .status-badge {
        font-size: .85rem;
        padding: .45rem .9rem;
        border-radius: 999px;
        font-weight: 700;
    }
    .temp-display {
        font-size: 2.8rem;
        font-weight: 800;
        line-height: 1;
        color: #1a2035;
    }
    .info-row {
        border-bottom: 1px solid #eef1f5;
        padding: .55rem 0;
    }
    .info-row:last-child {
        border-bottom: none;
    }
    .info-label {
        color: #667085;
        font-size: .78rem;
        font-weight: 700;
        min-width: 150px;
    }
    .info-value {
        font-weight: 600;
    }
    .card {
        border: 1px solid #e8ecf3;
        border-radius: 14px;
        box-shadow: 0 2px 10px rgba(16, 24, 40, .04);
    }
    .state-chip {
        display: inline-flex;
        align-items: center;
        gap: .35rem;
        padding: .3rem .65rem;
        border-radius: 999px;
        font-size: .8rem;
        font-weight: 700;
        background: #eef2ff;
        color: #3730a3;
    }
    .workflow-note {
        font-size: .8rem;
        color: #667085;
    }
    .log-table {
        font-size: .82rem;
    }
</style>
@endpush

@section('content')
@php
    $state = strtoupper($monitoringPayload['current_state'] ?? 'IDLE');
    $displayStatus = $monitoringPayload['readiness_status'] ?? $monitoringPayload['status'] ?? 'OFFLINE';
    $currentTemperature = $monitoringPayload['current_temperature'] ?? null;
    $targetTemperature = $monitoringPayload['target_temperature'] ?? null;
    $motorDegree = (int) ($monitoringPayload['motor_degree'] ?? 0);
    $heaterStatus = strtoupper($monitoringPayload['heater_status'] ?? 'OFF');
    $waitingConfirmation = (bool) ($monitoringPayload['waiting_confirmation'] ?? false);
    $processFinished = (bool) ($monitoringPayload['process_finished'] ?? false);
    $finishStandbyMode = strtoupper($monitoringPayload['finish_standby_mode'] ?? 'OFF');
    $canInitialize = (bool) ($monitoringPayload['can_initialize'] ?? false);
    $canStart = (bool) ($monitoringPayload['can_start'] ?? false);
    $canFinishConfirm = (bool) ($monitoringPayload['can_finish_confirm'] ?? false);
    $canEnterStandby = (bool) ($monitoringPayload['can_enter_standby'] ?? false);
    $canManualOverride = (bool) ($monitoringPayload['can_manual_override'] ?? false);
    $canEmergencyStop = (bool) ($monitoringPayload['can_emergency_stop'] ?? false);

    $badgeClass = match ($state) {
        'READY' => 'bg-success',
        'INITIALIZING', 'PREHEATING' => 'bg-warning text-dark',
        'COOKING' => 'bg-primary',
        'WAITING_CONFIRMATION' => 'bg-warning text-dark',
        'FINISHED', 'STANDBY' => 'bg-success',
        'ERROR' => 'bg-danger',
        default => 'bg-secondary',
    };

    $heaterClass = match ($heaterStatus) {
        'ON' => 'bg-danger',
        'HOLD' => 'bg-warning text-dark',
        default => 'bg-secondary',
    };
@endphp

<div class="d-flex justify-content-between align-items-center mb-3">
    <div>
        <h5 class="mb-0 fw-bold">Monitoring Perangkat</h5>
        <small class="text-muted">Device: <strong>{{ $deviceCode }}</strong></small>
    </div>
    <div class="d-flex gap-2">
        @if($canUploadResult)
            <a
                href="{{ route('fryer.results.create', ['log_id' => $finishedLogId]) }}"
                class="btn btn-success btn-sm"
            >
                <i class="bi bi-upload me-1"></i> Upload Hasil
            </a>
        @endif
        <a href="{{ route('fryer.monitoring.index', ['device_code' => $deviceCode]) }}" class="btn btn-outline-secondary btn-sm" id="btn-refresh">
            <i class="bi bi-arrow-clockwise me-1"></i> Refresh
        </a>
    </div>
</div>

@if($waitingConfirmation)
    <div class="alert alert-warning">
        <strong>WAITING_CONFIRMATION aktif.</strong>
        Batch sudah selesai dimasak. Buzzer tetap aktif sampai operator mengirim command FINISH.
    </div>
@endif

@if(session('success'))
    <div class="alert alert-success">{{ session('success') }}</div>
@endif

@if(session('error'))
    <div class="alert alert-danger">{{ session('error') }}</div>
@endif

<div class="row g-3 mb-3">
    <div class="col-lg-4">
        <div class="card h-100">
            <div class="card-body">
                <div class="d-flex justify-content-between align-items-start mb-2">
                    <div class="stat-label">Runtime State</div>
                    <span class="badge {{ $badgeClass }} status-badge" data-monitor="current_state">{{ $state }}</span>
                </div>

                <div class="temp-display mb-2">
                    @if($currentTemperature !== null)
                        <span data-monitor="current_temperature">{{ number_format($currentTemperature, 1) }}</span> C
                    @else
                        <span data-monitor="current_temperature">-</span>
                    @endif
                </div>

                <div class="workflow-note mb-3" data-monitor="display_status">{{ $displayStatus }}</div>

                <div class="info-row d-flex">
                    <span class="info-label">Target Temp</span>
                    <span class="info-value" data-monitor="target_temperature">{{ $targetTemperature !== null ? number_format($targetTemperature, 1) . ' C' : '-' }}</span>
                </div>
                <div class="info-row d-flex">
                    <span class="info-label">Sisa Waktu</span>
                    <span class="info-value"><span data-monitor="timer_remaining">{{ $monitoringPayload['timer_remaining'] ?? 0 }}</span> detik</span>
                </div>
                <div class="info-row d-flex">
                    <span class="info-label">Last Seen</span>
                    <span class="info-value" data-monitor="last_seen">{{ $monitoringPayload['last_seen'] ?? '-' }}</span>
                </div>
                <div class="info-row d-flex align-items-center">
                    <span class="info-label">Heater</span>
                    <span class="badge {{ $heaterClass }}" data-monitor="heater_status">{{ $heaterStatus }}</span>
                </div>
            </div>
        </div>
    </div>

    <div class="col-lg-4">
        <div class="card h-100">
            <div class="card-body">
                <div class="stat-label mb-2">Preset dan Thermal</div>
                @if($activePreset)
                    <div class="fw-bold mb-2">{{ $activePreset->preset_name }}</div>
                @else
                    <div class="fw-bold mb-2">Default</div>
                @endif

                <div class="info-row d-flex">
                    <span class="info-label">Min Temp</span>
                    <span class="info-value"><span data-monitor="min_temperature">{{ $monitoringPayload['min_temperature'] ?? '-' }}</span> C</span>
                </div>
                <div class="info-row d-flex">
                    <span class="info-label">Max Temp</span>
                    <span class="info-value"><span data-monitor="max_temperature">{{ $monitoringPayload['max_temperature'] ?? '-' }}</span> C</span>
                </div>
                <div class="info-row d-flex">
                    <span class="info-label">Durasi</span>
                    <span class="info-value"><span data-monitor="duration_seconds">{{ $monitoringPayload['duration_seconds'] ?? '-' }}</span> detik</span>
                </div>
                <div class="info-row d-flex">
                    <span class="info-label">Motor Degree</span>
                    <span class="info-value"><span data-monitor="motor_degree">{{ $motorDegree }}</span> deg</span>
                </div>
                <div class="info-row d-flex">
                    <span class="info-label">Standby Finish</span>
                    <span class="info-value" data-monitor="finish_standby_mode">{{ $finishStandbyMode }}</span>
                </div>
                <div class="info-row d-flex">
                    <span class="info-label">Online Status</span>
                    <span class="info-value" data-monitor="online_status">{{ $monitoringPayload['online_status'] ?? 'OFFLINE' }}</span>
                </div>
            </div>
        </div>
    </div>

    <div class="col-lg-4">
        <div class="card h-100">
            <div class="card-body">
                <div class="stat-label mb-2">Workflow Flags</div>

                <div class="info-row d-flex">
                    <span class="info-label">Process Active</span>
                    <span class="info-value" data-monitor="process_active">{{ ($monitoringPayload['process_active'] ?? false) ? 'YA' : 'TIDAK' }}</span>
                </div>
                <div class="info-row d-flex">
                    <span class="info-label">Process Finished</span>
                    <span class="info-value" data-monitor="process_finished">{{ $processFinished ? 'YA' : 'TIDAK' }}</span>
                </div>
                <div class="info-row d-flex">
                    <span class="info-label">Waiting Confirm</span>
                    <span class="info-value" data-monitor="waiting_confirmation">{{ $waitingConfirmation ? 'YA' : 'TIDAK' }}</span>
                </div>
                <div class="info-row d-flex">
                    <span class="info-label">Can Initialize</span>
                    <span class="info-value" data-monitor="can_initialize">{{ $canInitialize ? 'YA' : 'TIDAK' }}</span>
                </div>
                <div class="info-row d-flex">
                    <span class="info-label">Can Start</span>
                    <span class="info-value" data-monitor="can_start">{{ $canStart ? 'YA' : 'TIDAK' }}</span>
                </div>
                <div class="info-row d-flex">
                    <span class="info-label">Manual Override</span>
                    <span class="info-value" data-monitor="can_manual_override">{{ $canManualOverride ? 'DIIZINKAN' : 'TERKUNCI' }}</span>
                </div>
            </div>
        </div>
    </div>
</div>

<div class="row g-3 mb-3">
    <div class="col-lg-7">
        <div class="card h-100">
            <div class="card-body">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <div class="stat-label mb-0">Kontrol Proses</div>
                    <span class="state-chip" data-monitor="state_chip">{{ $state }}</span>
                </div>

                <div class="workflow-note mb-3">
                    Semua tombol mengikuti workflow state. Backend akan menolak transisi yang tidak valid.
                </div>

                <div class="row g-2">
                    <div class="col-md-4">
                        <form method="POST" action="{{ route('fryer.dashboard.command') }}">
                            @csrf
                            <input type="hidden" name="device_code" value="{{ $deviceCode }}">
                            <input type="hidden" name="command_type" value="INITIALIZE">
                            <button type="submit" class="btn btn-dark btn-sm w-100" data-command="initialize" @disabled(!$canInitialize)>Inisiasi</button>
                        </form>
                    </div>
                    <div class="col-md-4">
                        <form method="POST" action="{{ route('fryer.dashboard.command') }}">
                            @csrf
                            <input type="hidden" name="device_code" value="{{ $deviceCode }}">
                            <input type="hidden" name="command_type" value="START">
                            <button type="submit" class="btn btn-success btn-sm w-100" data-command="start" @disabled(!$canStart)>Start Cooking</button>
                        </form>
                    </div>
                    <div class="col-md-4">
                        <form method="POST" action="{{ route('fryer.dashboard.command') }}">
                            @csrf
                            <input type="hidden" name="device_code" value="{{ $deviceCode }}">
                            <input type="hidden" name="command_type" value="FINISH">
                            <button type="submit" class="btn btn-warning btn-sm w-100" data-command="finish" @disabled(!$canFinishConfirm)>Finish Confirm</button>
                        </form>
                    </div>
                    <div class="col-md-6">
                        <form method="POST" action="{{ route('fryer.dashboard.command') }}">
                            @csrf
                            <input type="hidden" name="device_code" value="{{ $deviceCode }}">
                            <input type="hidden" name="command_type" value="ENTER_STANDBY">
                            <button type="submit" class="btn btn-outline-primary btn-sm w-100" data-command="standby" @disabled(!$canEnterStandby)>Masuk Standby</button>
                        </form>
                    </div>
                    <div class="col-md-6">
                        <form method="POST" action="{{ route('fryer.dashboard.command') }}">
                            @csrf
                            <input type="hidden" name="device_code" value="{{ $deviceCode }}">
                            <input type="hidden" name="command_type" value="EMERGENCY_STOP">
                            <button type="submit" class="btn btn-danger btn-sm w-100" data-command="emergency" @disabled(!$canEmergencyStop)>Emergency Stop</button>
                        </form>
                    </div>
                </div>

                <hr>

                <div class="stat-label mb-2">Konfigurasi Finish Standby</div>
                <div class="d-flex gap-2">
                    <form method="POST" action="{{ route('fryer.dashboard.command') }}" class="flex-fill">
                        @csrf
                        <input type="hidden" name="device_code" value="{{ $deviceCode }}">
                        <input type="hidden" name="command_type" value="SET_STANDBY_MODE">
                        <input type="hidden" name="standby_mode" value="OFF">
                        <button type="submit" class="btn btn-outline-secondary btn-sm w-100">Standby OFF</button>
                    </form>
                    <form method="POST" action="{{ route('fryer.dashboard.command') }}" class="flex-fill">
                        @csrf
                        <input type="hidden" name="device_code" value="{{ $deviceCode }}">
                        <input type="hidden" name="command_type" value="SET_STANDBY_MODE">
                        <input type="hidden" name="standby_mode" value="LOW">
                        <button type="submit" class="btn btn-outline-secondary btn-sm w-100">Standby LOW</button>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <div class="col-lg-5">
        <div class="card h-100">
            <div class="card-body">
                <div class="stat-label mb-2">Manual Service Controls</div>
                <div class="workflow-note mb-3">
                    Test dan override manual dikunci saat state aktif seperti PREHEATING, READY, COOKING, dan WAITING_CONFIRMATION.
                </div>

                <div class="row g-2 mb-2">
                    <div class="col-6">
                        <form method="POST" action="{{ route('fryer.dashboard.command') }}">
                            @csrf
                            <input type="hidden" name="device_code" value="{{ $deviceCode }}">
                            <input type="hidden" name="command_type" value="TEST_BUZZER">
                            <button type="submit" class="btn btn-outline-dark btn-sm w-100" data-command="manual" @disabled(!$canManualOverride)>Test Buzzer</button>
                        </form>
                    </div>
                    <div class="col-6">
                        <form method="POST" action="{{ route('fryer.dashboard.command') }}">
                            @csrf
                            <input type="hidden" name="device_code" value="{{ $deviceCode }}">
                            <input type="hidden" name="command_type" value="SYNC_PRESET">
                            <button type="submit" class="btn btn-outline-dark btn-sm w-100" data-command="sync" @disabled(!$canInitialize && !$canManualOverride && $state !== 'FINISHED')>Sync Preset</button>
                        </form>
                    </div>
                </div>

                <div class="row g-2 mb-2">
                    <div class="col-6">
                        <form method="POST" action="{{ route('fryer.dashboard.command') }}">
                            @csrf
                            <input type="hidden" name="device_code" value="{{ $deviceCode }}">
                            <input type="hidden" name="command_type" value="SET_MOTOR">
                            <input type="hidden" name="motor_position" value="OFF">
                            <button type="submit" class="btn btn-outline-secondary btn-sm w-100" data-command="manual" @disabled(!$canManualOverride)>Motor OFF</button>
                        </form>
                    </div>
                    <div class="col-6">
                        <form method="POST" action="{{ route('fryer.dashboard.command') }}">
                            @csrf
                            <input type="hidden" name="device_code" value="{{ $deviceCode }}">
                            <input type="hidden" name="command_type" value="SET_MOTOR">
                            <input type="hidden" name="motor_position" value="LOW">
                            <button type="submit" class="btn btn-outline-secondary btn-sm w-100" data-command="manual" @disabled(!$canManualOverride)>Motor LOW</button>
                        </form>
                    </div>
                    <div class="col-6">
                        <form method="POST" action="{{ route('fryer.dashboard.command') }}">
                            @csrf
                            <input type="hidden" name="device_code" value="{{ $deviceCode }}">
                            <input type="hidden" name="command_type" value="SET_MOTOR">
                            <input type="hidden" name="motor_position" value="MEDIUM">
                            <button type="submit" class="btn btn-outline-secondary btn-sm w-100" data-command="manual" @disabled(!$canManualOverride)>Motor MID</button>
                        </form>
                    </div>
                    <div class="col-6">
                        <form method="POST" action="{{ route('fryer.dashboard.command') }}">
                            @csrf
                            <input type="hidden" name="device_code" value="{{ $deviceCode }}">
                            <input type="hidden" name="command_type" value="SET_MOTOR">
                            <input type="hidden" name="motor_position" value="HIGH">
                            <button type="submit" class="btn btn-outline-secondary btn-sm w-100" data-command="manual" @disabled(!$canManualOverride)>Motor HIGH</button>
                        </form>
                    </div>
                </div>

                <form method="POST" action="{{ route('fryer.dashboard.command') }}">
                    @csrf
                    <input type="hidden" name="device_code" value="{{ $deviceCode }}">
                    <input type="hidden" name="command_type" value="SEND_LOG">
                    <button type="submit" class="btn btn-outline-primary btn-sm w-100">Kirim Log Sekarang</button>
                </form>
            </div>
        </div>
    </div>
</div>

<div class="card">
    <div class="card-header bg-white d-flex justify-content-between align-items-center py-2">
        <span class="fw-semibold" style="font-size:.85rem;">
            <i class="bi bi-table me-1"></i> Log Monitoring Terbaru
        </span>
        <small class="text-muted">20 data terakhir</small>
    </div>
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-hover mb-0 log-table">
                <thead>
                    <tr>
                        <th>Waktu</th>
                        <th>State</th>
                        <th>Suhu</th>
                        <th>Status</th>
                        <th>Motor</th>
                        <th>Buzzer</th>
                        <th>Proses</th>
                        <th>Sisa</th>
                    </tr>
                </thead>
                <tbody id="recent-logs-body">
                    @forelse($recentLogs as $log)
                        @php
                            $payload = $log->toMonitoringPayload($activePreset);
                        @endphp
                        <tr>
                            <td class="text-nowrap">{{ $log->created_at?->format('H:i:s') }}</td>
                            <td><span class="badge bg-light text-dark">{{ $payload['current_state'] }}</span></td>
                            <td>
                                @if($payload['current_temperature'] !== null)
                                    {{ number_format($payload['current_temperature'], 1) }} C
                                @else
                                    <span class="text-muted">-</span>
                                @endif
                            </td>
                            <td>{{ $payload['readiness_status'] ?? '-' }}</td>
                            <td>{{ $payload['motor_degree'] }} deg</td>
                            <td>{{ $payload['buzzer_status'] ?? '-' }}</td>
                            <td>{{ ($payload['process_active'] ?? false) ? 'AKTIF' : 'IDLE' }}</td>
                            <td>{{ $payload['timer_remaining'] ?? 0 }}</td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="8" class="text-center py-4 text-muted">
                                Belum ada data log untuk perangkat ini.
                            </td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
</div>
@endsection
