@extends('fryer.layouts.app')
@section('title', 'Detail Hasil Penggorengan')
@section('page-title', 'Detail Hasil Penggorengan')

@section('content')

<div class="mb-3">
    <a href="{{ route('fryer.results.index') }}" class="text-decoration-none text-muted" style="font-size:.83rem;">
        <i class="bi bi-arrow-left me-1"></i> Kembali ke Daftar Hasil
    </a>
</div>

<div class="row g-3">

    {{-- Foto --}}
    <div class="col-md-4">
        <div class="card h-100">
            <div class="card-header bg-white py-2">
                <span class="fw-semibold" style="font-size:.85rem;">Foto Hasil</span>
            </div>
            <div class="card-body text-center">
                @if($result->image_url)
                    <img src="{{ $result->image_url }}"
                         class="img-fluid rounded"
                         style="max-height:300px; object-fit:contain;"
                         alt="Foto hasil penggorengan">
                @else
                    <div class="bg-light rounded d-flex align-items-center justify-content-center"
                         style="height:200px;">
                        <span class="text-muted">Tidak ada foto</span>
                    </div>
                @endif
            </div>
        </div>
    </div>

    {{-- Detail --}}
    <div class="col-md-8">
        <div class="card">
            <div class="card-header bg-white py-2 d-flex justify-content-between align-items-center">
                <span class="fw-semibold" style="font-size:.85rem;">Informasi Hasil</span>
                @php
                    $statusLabel = [
                        'baik'       => ['Baik', 'bg-success'],
                        'kurang_baik' => ['Kurang Baik', 'bg-warning text-dark'],
                        'gosong'     => ['Gosong', 'bg-danger'],
                        'gagal'      => ['Gagal', 'bg-dark'],
                    ][$result->result_status] ?? [$result->result_status, 'bg-secondary'];
                @endphp
                <span class="badge {{ $statusLabel[1] }} fs-6">{{ $statusLabel[0] }}</span>
            </div>
            <div class="card-body">
                @php
                    function detailRow($label, $value) {
                        echo "<div class='row py-2 border-bottom'>
                                <div class='col-5 text-muted fw-semibold' style='font-size:.82rem;'>$label</div>
                                <div class='col-7' style='font-size:.85rem;'>$value</div>
                              </div>";
                    }
                @endphp

                @php detailRow('ID Hasil', '#'.$result->id) @endphp
                @php detailRow('Device Code', '<code>'.$result->device_code.'</code>') @endphp
                @php detailRow('Preset', e($result->preset_name ?? '—')) @endphp
                @php detailRow('Suhu Akhir', $result->final_temperature !== null ? number_format($result->final_temperature,1).' °C' : '—') @endphp
                @php detailRow('Durasi', $result->duration_seconds ? $result->duration_seconds.' detik' : '—') @endphp
                @php
                    $note = $result->result_note ?? $result->operator_note ?? '—';
                    detailRow('Catatan', e($note));
                @endphp
                @php
                    $waktu = ($result->finished_at ?? $result->fried_at)?->format('d M Y, H:i:s') ?? '—';
                    detailRow('Waktu Selesai', $waktu);
                @endphp
                @php detailRow('Dicatat', $result->created_at?->format('d M Y, H:i:s') ?? '—') @endphp

                @if($log)
                    <hr class="my-3">
                    <h6 class="fw-semibold mb-2" style="font-size:.85rem;">Data Log Penggorengan</h6>
                    @php detailRow('Log ID', '#'.$log->id) @endphp
                    @php detailRow('Status Log', e($log->status ?? '—')) @endphp
                    @php detailRow('Sensor', e($log->sensor_status ?? '—')) @endphp
                    @php detailRow('Selesai Pada', $log->finished_at?->format('d M Y, H:i:s') ?? '—') @endphp
                @endif
            </div>
        </div>

        <div class="mt-3">
            <a href="{{ route('fryer.monitoring.index') }}" class="btn btn-outline-secondary btn-sm">
                <i class="bi bi-activity me-1"></i> Ke Monitoring
            </a>
        </div>
    </div>

</div>

@endsection
