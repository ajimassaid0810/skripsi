<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Device extends Model
{
    protected $fillable = [
        'device_code',
        'device_name',
        'location',
        'is_active',
    ];

    protected $casts = [
        'is_active' => 'boolean',
    ];

    public function fryerPresets(): HasMany
    {
        return $this->hasMany(FryerPreset::class, 'device_id');
    }

    public function fryerLogs(): HasMany
    {
        return $this->hasMany(FryerLog::class, 'device_code', 'device_code');
    }

    public function fryerCommands(): HasMany
    {
        return $this->hasMany(FryerCommand::class, 'device_code', 'device_code');
    }
}
