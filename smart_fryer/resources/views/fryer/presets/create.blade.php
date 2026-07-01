@extends('fryer.layouts.app')
@section('title', isset($preset) ? 'Edit Preset' : 'Tambah Preset')
@section('page-title', isset($preset) ? 'Edit Preset' : 'Tambah Preset Baru')

@section('content')

<div class="row justify-content-center">
    <div class="col-lg-7">

        <div class="mb-3">
            <a href="{{ route('fryer.presets.index') }}" class="text-decoration-none text-muted" style="font-size:.83rem;">
                <i class="bi bi-arrow-left me-1"></i> Kembali ke Daftar Preset
            </a>
        </div>

        <div class="card">
            <div class="card-header bg-white py-3">
                <h6 class="mb-0 fw-bold">
                    {{ isset($preset) ? 'Edit Preset: ' . $preset->preset_name : 'Tambah Preset Baru' }}
                </h6>
            </div>
            <div class="card-body">
                @if(isset($preset))
                    <form method="POST" action="{{ route('fryer.presets.update', $preset) }}">
                        @csrf @method('PUT')
                @else
                    <form method="POST" action="{{ route('fryer.presets.store') }}">
                        @csrf
                @endif

                    <div class="row g-3">
                        <div class="col-12">
                            <label class="form-label fw-semibold">Device Code <span class="text-danger">*</span></label>
                            <input type="text" name="device_code" class="form-control @error('device_code') is-invalid @enderror"
                                   value="{{ old('device_code', $preset->device_code ?? 'FRYER-001') }}"
                                   placeholder="Contoh: FRYER-001" required>
                            <div class="form-text">Kode perangkat ESP32 yang menggunakan preset ini.</div>
                            @error('device_code')<div class="invalid-feedback">{{ $message }}</div>@enderror
                        </div>

                        <div class="col-12">
                            <label class="form-label fw-semibold">Nama Preset <span class="text-danger">*</span></label>
                            <input type="text" name="preset_name" class="form-control @error('preset_name') is-invalid @enderror"
                                   value="{{ old('preset_name', $preset->preset_name ?? '') }}"
                                   placeholder="Contoh: Ayam Crispy" required>
                            @error('preset_name')<div class="invalid-feedback">{{ $message }}</div>@enderror
                        </div>

                        <div class="col-md-4">
                            <label class="form-label fw-semibold">Suhu Minimum (°C) <span class="text-danger">*</span></label>
                            <input type="number" step="0.1" name="min_temp"
                                   class="form-control @error('min_temp') is-invalid @enderror"
                                   value="{{ old('min_temp', $preset->min_temp ?? 160) }}" required>
                            @error('min_temp')<div class="invalid-feedback">{{ $message }}</div>@enderror
                        </div>

                        <div class="col-md-4">
                            <label class="form-label fw-semibold">Suhu Maksimum (°C) <span class="text-danger">*</span></label>
                            <input type="number" step="0.1" name="max_temp"
                                   class="form-control @error('max_temp') is-invalid @enderror"
                                   value="{{ old('max_temp', $preset->max_temp ?? 180) }}" required>
                            <div class="form-text">Harus lebih besar dari suhu minimum.</div>
                            @error('max_temp')<div class="invalid-feedback">{{ $message }}</div>@enderror
                        </div>

                        <div class="col-md-4">
                            <label class="form-label fw-semibold">Suhu Bahaya (°C) <span class="text-danger">*</span></label>
                            <input type="number" step="0.1" name="danger_temp"
                                   class="form-control @error('danger_temp') is-invalid @enderror"
                                   value="{{ old('danger_temp', $preset->danger_temp ?? 200) }}" required>
                            <div class="form-text">Harus lebih besar dari suhu maksimum.</div>
                            @error('danger_temp')<div class="invalid-feedback">{{ $message }}</div>@enderror
                        </div>

                        <div class="col-md-4">
                            <label class="form-label fw-semibold">Durasi (detik) <span class="text-danger">*</span></label>
                            <input type="number" name="duration_seconds"
                                   class="form-control @error('duration_seconds') is-invalid @enderror"
                                   value="{{ old('duration_seconds', $preset->duration_seconds ?? 300) }}"
                                   min="1" required>
                            @error('duration_seconds')<div class="invalid-feedback">{{ $message }}</div>@enderror
                        </div>

                        <div class="col-md-4">
                            <label class="form-label fw-semibold">Motor LOW Step <span class="text-danger">*</span></label>
                            <input type="number" name="motor_low_step"
                                   class="form-control @error('motor_low_step') is-invalid @enderror"
                                   value="{{ old('motor_low_step', $preset->motor_low_step ?? 128) }}"
                                   min="1" required>
                            <div class="form-text">Posisi bukaan kecil.</div>
                            @error('motor_low_step')<div class="invalid-feedback">{{ $message }}</div>@enderror
                        </div>

                        <div class="col-md-4">
                            <label class="form-label fw-semibold">Motor MEDIUM Step <span class="text-danger">*</span></label>
                            <input type="number" name="motor_medium_step"
                                   class="form-control @error('motor_medium_step') is-invalid @enderror"
                                   value="{{ old('motor_medium_step', $preset->motor_medium_step ?? 256) }}"
                                   min="1" required>
                            <div class="form-text">Harus lebih besar dari LOW.</div>
                            @error('motor_medium_step')<div class="invalid-feedback">{{ $message }}</div>@enderror
                        </div>

                        <div class="col-md-4">
                            <label class="form-label fw-semibold">Motor HIGH Step <span class="text-danger">*</span></label>
                            <input type="number" name="motor_high_step"
                                   class="form-control @error('motor_high_step') is-invalid @enderror"
                                   value="{{ old('motor_high_step', $preset->motor_high_step ?? 512) }}"
                                   min="1" required>
                            <div class="form-text">Dipakai untuk posisi penuh. OFF selalu 0.</div>
                            @error('motor_high_step')<div class="invalid-feedback">{{ $message }}</div>@enderror
                        </div>
                    </div>

                    <hr class="my-4">

                    <div class="d-flex gap-2">
                        <button type="submit" class="btn btn-primary btn-sm">
                            <i class="bi bi-save me-1"></i>
                            {{ isset($preset) ? 'Simpan Perubahan' : 'Simpan Preset' }}
                        </button>
                        <a href="{{ route('fryer.presets.index') }}" class="btn btn-outline-secondary btn-sm">Batal</a>
                    </div>

                </form>
            </div>
        </div>

    </div>
</div>

@endsection
