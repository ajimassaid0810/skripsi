<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class FryerTemperatureLog extends Model
{
    protected $fillable = [
        'frying_session_id',
        'device_code',
        'temperature',
        'sensor_status',
        'motor_status',
        'buzzer_status',
        'system_status',
        'process_active',
        'remaining_time',
    ];

    protected $casts = [
        'temperature'    => 'float',
        'process_active' => 'boolean',
        'remaining_time' => 'integer',
    ];

    public function session(): BelongsTo
    {
        return $this->belongsTo(FryingSession::class, 'frying_session_id');
    }
}
