@extends('fryer.layouts.app')
@section('title', 'Upload Hasil Penggorengan')
@section('page-title', 'Upload Hasil Penggorengan')

@section('content')

<div class="row justify-content-center">
    <div class="col-lg-7">

        <div class="mb-3">
            <a href="{{ route('fryer.results.index') }}" class="text-decoration-none text-muted" style="font-size:.83rem;">
                <i class="bi bi-arrow-left me-1"></i> Kembali ke Hasil Penggorengan
            </a>
        </div>

        {{-- Info log yang selesai --}}
        @if($log)
            <div class="alert alert-success d-flex align-items-center mb-3">
                <i class="bi bi-check-circle-fill me-2 fs-5"></i>
                <div>
                    <strong>Proses Selesai!</strong>
                    Preset: <strong>{{ $log->preset_name ?? 'Default' }}</strong> |
                    Suhu terakhir: <strong>{{ $log->temperature !== null ? number_format($log->temperature,1).'°C' : '—' }}</strong> |
                    Waktu selesai: <strong>{{ $log->finished_at?->format('H:i:s, d M Y') ?? '—' }}</strong>
                </div>
            </div>
        @endif

        <div class="card">
            <div class="card-header bg-white py-3">
                <h6 class="mb-0 fw-bold">Form Upload Hasil</h6>
            </div>
            <div class="card-body">
                <form method="POST" action="{{ route('fryer.results.store') }}" enctype="multipart/form-data">
                    @csrf

                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Device Code <span class="text-danger">*</span></label>
                            <input type="text" name="device_code"
                                   class="form-control @error('device_code') is-invalid @enderror"
                                   value="{{ old('device_code', $log->device_code ?? 'FRYER-001') }}"
                                   required>
                            @error('device_code')<div class="invalid-feedback">{{ $message }}</div>@enderror
                        </div>

                        @if($log)
                            <input type="hidden" name="fryer_log_id" value="{{ $log->id }}">
                            <input type="hidden" name="preset_id" value="{{ $log->preset_id }}">
                            <input type="hidden" name="preset_name" value="{{ $log->preset_name }}">
                            <input type="hidden" name="final_temperature" value="{{ $log->temperature }}">
                            <input type="hidden" name="duration_seconds" value="{{ $log->duration_seconds }}">

                            <div class="col-md-6">
                                <label class="form-label fw-semibold">Preset</label>
                                <input type="text" class="form-control" readonly
                                       value="{{ $log->preset_name ?? 'Default' }}">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-semibold">Suhu Akhir (°C)</label>
                                <input type="text" class="form-control" readonly
                                       value="{{ $log->temperature !== null ? number_format($log->temperature,1) : '—' }}">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-semibold">Durasi (detik)</label>
                                <input type="text" class="form-control" readonly
                                       value="{{ $log->duration_seconds ?? '—' }}">
                            </div>
                        @else
                            <div class="col-md-6">
                                <label class="form-label fw-semibold">Preset Name</label>
                                <input type="text" name="preset_name"
                                       class="form-control"
                                       value="{{ old('preset_name') }}"
                                       placeholder="Nama preset (opsional)">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-semibold">Suhu Akhir (°C)</label>
                                <input type="number" step="0.1" name="final_temperature"
                                       class="form-control @error('final_temperature') is-invalid @enderror"
                                       value="{{ old('final_temperature') }}"
                                       placeholder="Contoh: 175.5">
                                @error('final_temperature')<div class="invalid-feedback">{{ $message }}</div>@enderror
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-semibold">Durasi (detik)</label>
                                <input type="number" name="duration_seconds"
                                       class="form-control"
                                       value="{{ old('duration_seconds') }}">
                            </div>
                        @endif

                        <div class="col-12">
                            <label class="form-label fw-semibold">Status Hasil <span class="text-danger">*</span></label>
                            <select name="result_status" class="form-select @error('result_status') is-invalid @enderror" required>
                                <option value="">-- Pilih Status --</option>
                                @foreach($statuses as $s)
                                    <option value="{{ $s }}" {{ old('result_status') == $s ? 'selected' : '' }}>
                                        {{ ucfirst(str_replace('_', ' ', $s)) }}
                                    </option>
                                @endforeach
                            </select>
                            @error('result_status')<div class="invalid-feedback">{{ $message }}</div>@enderror
                        </div>

                        <div class="col-12">
                            <label class="form-label fw-semibold">Catatan Hasil</label>
                            <textarea name="result_note" class="form-control" rows="3"
                                      placeholder="Deskripsi hasil penggorengan (opsional)">{{ old('result_note') }}</textarea>
                        </div>

                        <div class="col-12">
                            <label class="form-label fw-semibold">Foto Hasil <span class="text-danger">*</span></label>
                            <input type="file" name="image" accept=".jpg,.jpeg,.png"
                                   class="form-control @error('image') is-invalid @enderror" required
                                   id="imageInput">
                            <div class="form-text">Format: JPG / JPEG / PNG. Maksimal 5 MB.</div>
                            @error('image')<div class="invalid-feedback">{{ $message }}</div>@enderror

                            <div class="mt-2" id="imagePreviewWrap" style="display:none;">
                                <img id="imagePreview" src="" alt="Preview"
                                     style="max-height:200px; border-radius:8px; border:1px solid #dee2e6;">
                            </div>
                        </div>
                    </div>

                    <hr class="my-4">

                    <div class="d-flex gap-2">
                        <button type="submit" class="btn btn-primary btn-sm">
                            <i class="bi bi-upload me-1"></i> Simpan Hasil
                        </button>
                        <a href="{{ route('fryer.results.index') }}" class="btn btn-outline-secondary btn-sm">Batal</a>
                    </div>
                </form>
            </div>
        </div>

    </div>
</div>

@endsection

@push('scripts')
<script>
    document.getElementById('imageInput').addEventListener('change', function (e) {
        const file = e.target.files[0];
        if (!file) return;
        const wrap = document.getElementById('imagePreviewWrap');
        const img  = document.getElementById('imagePreview');
        img.src = URL.createObjectURL(file);
        wrap.style.display = 'block';
    });
</script>
@endpush
