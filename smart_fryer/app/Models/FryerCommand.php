<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class FryerCommand extends Model
{
    public const TYPE_INITIALIZE = 'INITIALIZE';
    public const TYPE_START = 'START';
    public const TYPE_STOP = 'STOP';
    public const TYPE_EMERGENCY_STOP = 'EMERGENCY_STOP';
    public const TYPE_ENTER_STANDBY = 'ENTER_STANDBY';
    public const TYPE_SYNC_PRESET = 'SYNC_PRESET';
    public const TYPE_SEND_LOG = 'SEND_LOG';
    public const TYPE_TEST_BUZZER = 'TEST_BUZZER';
    public const TYPE_SET_MOTOR = 'SET_MOTOR';
    public const TYPE_FINISH = 'FINISH';
    public const TYPE_SET_STANDBY_MODE = 'SET_STANDBY_MODE';

    public const STATUS_PENDING = 'pending';
    public const STATUS_DISPATCHED = 'dispatched';
    public const STATUS_COMPLETED = 'completed';
    public const STATUS_FAILED = 'failed';

    protected $fillable = [
        'device_code',
        'command_type',
        'motor_position',
        'standby_mode',
        'status',
        'result_message',
        'dispatched_at',
        'acknowledged_at',
    ];

    protected $casts = [
        'dispatched_at' => 'datetime',
        'acknowledged_at' => 'datetime',
    ];

    public static function supportedTypes(): array
    {
        return [
            self::TYPE_INITIALIZE,
            self::TYPE_START,
            self::TYPE_STOP,
            self::TYPE_EMERGENCY_STOP,
            self::TYPE_ENTER_STANDBY,
            self::TYPE_SYNC_PRESET,
            self::TYPE_SEND_LOG,
            self::TYPE_TEST_BUZZER,
            self::TYPE_SET_MOTOR,
            self::TYPE_FINISH,
            self::TYPE_SET_STANDBY_MODE,
        ];
    }

    public function toDevicePayload(): array
    {
        return [
            'has_command' => 1,
            'command_id' => $this->id,
            'device_code' => $this->device_code,
            'command_type' => $this->command_type,
            'motor_position' => $this->motor_position ?? '',
            'mode' => $this->standby_mode ?? '',
            'standby_mode' => $this->standby_mode ?? '',
            'status' => $this->status,
            'created_at' => $this->created_at?->format('Y-m-d H:i:s'),
        ];
    }
}
