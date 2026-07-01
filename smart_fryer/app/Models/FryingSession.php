<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

class FryingSession extends Model
{
    public const STATUS_STARTED = 'started';
    public const STATUS_FRYING = 'frying';
    public const STATUS_COMPLETED = 'completed';
    public const STATUS_RESULT_UPLOADED = 'result_uploaded';
    public const STATUS_CANCELLED = 'cancelled';
    public const STATUS_ERROR = 'error';

    protected $fillable = [
        'device_code',
        'preset_id',
        'preset_name',
        'target_min_temp',
        'target_max_temp',
        'duration_seconds',
        'status',
        'started_at',
        'ended_at',
    ];

    protected $casts = [
        'target_min_temp'  => 'float',
        'target_max_temp'  => 'float',
        'duration_seconds' => 'integer',
        'started_at'       => 'datetime',
        'ended_at'         => 'datetime',
    ];

    public function preset(): BelongsTo
    {
        return $this->belongsTo(FryerPreset::class, 'preset_id');
    }

    public function temperatureLogs(): HasMany
    {
        return $this->hasMany(FryerTemperatureLog::class, 'frying_session_id');
    }

    public function result(): HasOne
    {
        return $this->hasOne(FryerResult::class, 'frying_session_id');
    }

    public function isActive(): bool
    {
        return in_array($this->status, [self::STATUS_STARTED, self::STATUS_FRYING]);
    }

    public function canUploadResult(): bool
    {
        return $this->status === self::STATUS_COMPLETED
            && ! $this->result()->exists();
    }

    /**
     * Hitung rata-rata suhu sesi.
     */
    public function avgTemperature(): ?float
    {
        return $this->temperatureLogs()->avg('temperature');
    }

    /**
     * Hitung stabilitas suhu (standar deviasi).
     */
    public function tempStdDev(): ?float
    {
        $logs = $this->temperatureLogs()->pluck('temperature')->filter();
        if ($logs->count() < 2) {
            return null;
        }
        $mean = $logs->avg();
        $variance = $logs->map(fn ($t) => pow($t - $mean, 2))->avg();

        return round(sqrt($variance), 2);
    }
}
