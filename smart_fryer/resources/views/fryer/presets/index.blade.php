@extends('fryer.layouts.app')
@section('title', 'Preset Penggorengan')
@section('page-title', 'Preset Penggorengan')

@section('content')

<div class="d-flex justify-content-between align-items-center mb-3">
    <div>
        <h5 class="mb-0 fw-bold">Daftar Preset</h5>
        <small class="text-muted">Kelola konfigurasi suhu dan durasi penggorengan</small>
    </div>
    <a href="{{ route('fryer.presets.create') }}" class="btn btn-primary btn-sm">
        <i class="bi bi-plus-lg me-1"></i> Tambah Preset
    </a>
</div>

{{-- Filter device --}}
<form method="GET" class="mb-3">
    <div class="input-group" style="max-width:300px;">
        <span class="input-group-text"><i class="bi bi-search"></i></span>
        <input type="text" name="device_code" class="form-control form-control-sm"
               placeholder="Filter device code…" value="{{ $deviceCode }}">
        <button class="btn btn-outline-secondary btn-sm" type="submit">Cari</button>
    </div>
</form>

<div class="card">
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-hover mb-0" style="font-size:.84rem;">
                <thead>
                    <tr>
                        <th>#</th>
                        <th>Device Code</th>
                        <th>Nama Preset</th>
                        <th>Min (°C)</th>
                        <th>Max (°C)</th>
                        <th>Bahaya (°C)</th>
                        <th>Durasi (s)</th>
                        <th>Motor Low</th>
                        <th>Motor Medium</th>
                        <th>Motor High</th>
                        <th>Status</th>
                        <th>Aksi</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($presets as $preset)
                        <tr>
                            <td>{{ $preset->id }}</td>
                            <td><code>{{ $preset->device_code }}</code></td>
                            <td class="fw-semibold">{{ $preset->preset_name }}</td>
                            <td>{{ $preset->min_temp }}</td>
                            <td>{{ $preset->max_temp }}</td>
                            <td class="text-danger fw-semibold">{{ $preset->danger_temp }}</td>
                            <td>{{ $preset->duration_seconds }}</td>
                            <td>{{ $preset->motor_low_step }}</td>
                            <td>{{ $preset->motor_medium_step }}</td>
                            <td>{{ $preset->motor_high_step }}</td>
                            <td>
                                @if($preset->is_active)
                                    <span class="badge bg-success">Aktif</span>
                                @else
                                    <span class="badge bg-secondary">Nonaktif</span>
                                @endif
                            </td>
                            <td class="text-nowrap">
                                @if(!$preset->is_active)
                                    <form method="POST"
                                          action="{{ route('fryer.presets.set-active', $preset) }}"
                                          class="d-inline">
                                        @csrf
                                        <button type="submit" class="btn btn-xs btn-outline-success"
                                                title="Set Aktif"
                                                onclick="return confirm('Set preset ini sebagai aktif?')">
                                            <i class="bi bi-check-circle"></i>
                                        </button>
                                    </form>
                                @endif
                                <a href="{{ route('fryer.presets.edit', $preset) }}"
                                   class="btn btn-xs btn-outline-primary" title="Edit">
                                    <i class="bi bi-pencil"></i>
                                </a>
                                <form method="POST"
                                      action="{{ route('fryer.presets.destroy', $preset) }}"
                                      class="d-inline">
                                    @csrf @method('DELETE')
                                    <button type="submit" class="btn btn-xs btn-outline-danger"
                                            title="Hapus"
                                            onclick="return confirm('Hapus preset ini?')">
                                        <i class="bi bi-trash"></i>
                                    </button>
                                </form>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="12" class="text-center py-4 text-muted">
                                Belum ada preset.
                                <a href="{{ route('fryer.presets.create') }}">Tambah sekarang</a>
                            </td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
</div>

@endsection

@push('styles')
<style>
    .btn-xs { padding: .2rem .45rem; font-size: .75rem; line-height: 1.4; }
</style>
@endpush
