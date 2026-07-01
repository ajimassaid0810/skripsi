<?php

namespace App\Enums;

enum DeviceWorkflowState: string
{
    case IDLE = 'IDLE';
    case INITIALIZING = 'INITIALIZING';
    case PREHEATING = 'PREHEATING';
    case READY = 'READY';
    case COOKING = 'COOKING';
    case WAITING_CONFIRMATION = 'WAITING_CONFIRMATION';
    case FINISHED = 'FINISHED';
    case STANDBY = 'STANDBY';
    case ERROR = 'ERROR';

    public static function fromSignals(
        ?string $systemStatus,
        bool $processActive = false,
        bool $waitingConfirmation = false,
        bool $processFinished = false,
    ): self {
        if ($waitingConfirmation) {
            return self::WAITING_CONFIRMATION;
        }

        if ($processActive) {
            return self::COOKING;
        }

        if ($processFinished) {
            return self::FINISHED;
        }

        $status = strtoupper(trim((string) $systemStatus));

        return match ($status) {
            'INITIALIZING', 'INIT' => self::INITIALIZING,
            'PREHEATING', 'BELUM READY', 'BELUM SESUAI' => self::PREHEATING,
            'READY' => self::READY,
            'COOKING', 'MENGGORENG' => self::COOKING,
            'WAITING_CONFIRMATION', 'MENUNGGU KONFIRMASI' => self::WAITING_CONFIRMATION,
            'FINISHED', 'SELESAI', 'SELESAI DIKONFIRMASI' => self::FINISHED,
            'STANDBY', 'STOP MANUAL' => self::STANDBY,
            'ERROR', 'SENSOR ERROR', 'GAGAL SENSOR', 'BAHAYA PANAS', 'TERLALU PANAS', 'EMERGENCY STOP' => self::ERROR,
            default => self::IDLE,
        };
    }

    public function allowsManualOverride(): bool
    {
        return in_array($this, [self::IDLE, self::STANDBY, self::ERROR], true);
    }

    public function allowsEmergencyStop(): bool
    {
        return $this !== self::IDLE;
    }
}
