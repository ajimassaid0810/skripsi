<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class FryerPreset extends Model
{
    protected $fillable = [
        'device_id',
        'device_code',
        'preset_name',
        'min_temp',
        'max_temp',
        'danger_temp',
        'duration_seconds',
        'motor_open_step',
        'motor_close_step',
        'motor_low_step',
        'motor_medium_step',
        'motor_high_step',
        'is_active',
    ];

    protected $casts = [
        'min_temp'         => 'float',
        'max_temp'         => 'float',
        'danger_temp'      => 'float',
        'duration_seconds' => 'integer',
        'motor_open_step'  => 'integer',
        'motor_close_step' => 'integer',
        'motor_low_step'   => 'integer',
        'motor_medium_step'=> 'integer',
        'motor_high_step'  => 'integer',
        'is_active'        => 'boolean',
    ];

    public function device(): BelongsTo
    {
        return $this->belongsTo(Device::class);
    }

    public function fryerLogs(): HasMany
    {
        return $this->hasMany(FryerLog::class, 'preset_id');
    }

    public function targetTemperature(): float
    {
        return round(($this->min_temp + $this->max_temp) / 2, 1);
    }
}
