<?php

namespace App\Services;

use App\Models\FryerCommand;
use App\Models\FryerLog;

class FryerWorkflowGuardService
{
    public function normalizeCommandType(string $commandType): string
    {
        $normalized = strtoupper(trim($commandType));

        return match ($normalized) {
            'FINISH_CONFIRM' => FryerCommand::TYPE_FINISH,
            'INITIALISE' => FryerCommand::TYPE_INITIALIZE,
            default => $normalized,
        };
    }

    public function validate(?FryerLog $latestLog, string $commandType): ?string
    {
        return null;
    }
}
