<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Facades\Storage;

class FryerResult extends Model
{
    protected $fillable = [
        'device_code',
        'frying_session_id',
        'fryer_log_id',
        'log_id',
        'preset_id',
        'preset_name',
        'final_temperature',
        'duration_seconds',
        'result_status',
        'result_note',
        'image_path',
        'result_photo',
        'color_result',
        'texture_result',
        'taste_note',
        'operator_note',
        'finished_at',
        'fried_at',
    ];

    protected $casts = [
        'final_temperature' => 'float',
        'duration_seconds'  => 'integer',
        'finished_at'       => 'datetime',
        'fried_at'          => 'datetime',
    ];

    protected $appends = [
        'result_photo_url',
        'image_url',
    ];

    public function fryingSession(): BelongsTo
    {
        return $this->belongsTo(FryingSession::class, 'frying_session_id');
    }

    public function fryerLog(): BelongsTo
    {
        return $this->belongsTo(FryerLog::class, 'fryer_log_id');
    }

    /**
     * URL foto hasil (kompatibel dengan field lama result_photo maupun baru image_path).
     */
    protected function resultPhotoUrl(): Attribute
    {
        return Attribute::get(function (): ?string {
            $path = $this->image_path ?? $this->result_photo;

            return $path ? url(Storage::disk('public')->url($path)) : null;
        });
    }

    protected function imageUrl(): Attribute
    {
        return Attribute::get(function (): ?string {
            $path = $this->image_path ?? $this->result_photo;

            return $path ? url(Storage::disk('public')->url($path)) : null;
        });
    }
}
