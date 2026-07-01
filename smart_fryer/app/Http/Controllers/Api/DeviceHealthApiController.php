<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;

class DeviceHealthApiController extends Controller
{
    public function __invoke(): JsonResponse
    {
        return response()->json([
            'status' => 'ok',
            'message' => 'Smart Fryer API reachable.',
            'timestamp' => now()->toIso8601String(),
        ]);
    }
}
