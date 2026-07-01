@extends('fryer.layouts.app')
@section('title', 'Hasil Penggorengan')
@section('page-title', 'Hasil Penggorengan')

@section('content')

<div class="d-flex justify-content-between align-items-center mb-3">
    <div>
        <h5 class="mb-0 fw-bold">Riwayat Hasil Penggorengan</h5>
        <small class="text-muted">Data hasil proses penggorengan yang telah selesai</small>
    </div>
</div>

@if($results->isEmpty())
    <div class="card">
        <div class="card-body text-center py-5 text-muted">
            <i class="bi bi-inbox fs-1 d-block mb-2"></i>
            Belum ada data hasil penggorengan.
        </div>
    </div>
@else
    <div class="row g-3">
        @foreach($results as $result)
            <div class="col-md-6 col-lg-4">
                <div class="card h-100">
                    {{-- Foto --}}
                    @if($result->image_url)
                        <img src="{{ $result->image_url }}"
                             class="card-img-top"
                             style="height:180px; object-fit:cover;"
                             alt="Foto hasil penggorengan">
                    @else
                        <div class="bg-light d-flex align-items-center justify-content-center"
                             style="height:180px; border-radius:10px 10px 0 0;">
                            <i class="bi bi-image fs-2 text-muted"></i>
                        </div>
                    @endif

                    <div class="card-body">
                        <div class="d-flex justify-content-between align-items-start mb-2">
                            <code class="text-primary">{{ $result->device_code }}</code>
                            @php
                                $statusLabel = [
                                    'baik'       => ['Baik', 'bg-success'],
                                    'kurang_baik' => ['Kurang Baik', 'bg-warning text-dark'],
                                    'gosong'     => ['Gosong', 'bg-danger'],
                                    'gagal'      => ['Gagal', 'bg-dark'],
                                ][$result->result_status] ?? [$result->result_status, 'bg-secondary'];
                            @endphp
                            <span class="badge {{ $statusLabel[1] }}">{{ $statusLabel[0] }}</span>
                        </div>

                        @if($result->preset_name)
                            <div class="text-muted mb-1" style="font-size:.8rem;">
                                <i class="bi bi-sliders me-1"></i>{{ $result->preset_name }}
                            </div>
                        @endif
                        @if($result->final_temperature !== null)
                            <div class="text-muted mb-1" style="font-size:.8rem;">
                                <i class="bi bi-thermometer me-1"></i>Suhu akhir: {{ number_format($result->final_temperature, 1) }}°C
                            </div>
                        @endif
                        @if($result->duration_seconds)
                            <div class="text-muted mb-1" style="font-size:.8rem;">
                                <i class="bi bi-clock me-1"></i>Durasi: {{ $result->duration_seconds }} detik
                            </div>
                        @endif
                        @if($result->result_note ?? $result->operator_note)
                            <p class="text-muted mb-2" style="font-size:.8rem;">
                                "{{ $result->result_note ?? $result->operator_note }}"
                            </p>
                        @endif
                        <div class="text-muted mb-2" style="font-size:.78rem;">
                            <i class="bi bi-calendar me-1"></i>
                            {{ ($result->finished_at ?? $result->fried_at)?->format('d M Y, H:i') ?? '—' }}
                        </div>

                        <a href="{{ route('fryer.results.show', $result) }}"
                           class="btn btn-outline-primary btn-sm w-100">
                            <i class="bi bi-eye me-1"></i> Detail
                        </a>
                    </div>
                </div>
            </div>
        @endforeach
    </div>

    <div class="mt-3">
        {{ $results->links() }}
    </div>
@endif

@endsection
