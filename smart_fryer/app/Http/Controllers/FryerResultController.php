<?php

namespace App\Http\Controllers;

use App\Models\FryerResult;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\Rule;
use Inertia\Inertia;
use Inertia\Response;

class FryerResultController extends Controller
{
    private const STATUSES = ['baik', 'kurang matang', 'terlalu matang', 'gosong'];

    public function index(Request $request): Response
    {
        $filters = $request->only(['device_code', 'preset_id', 'result_status', 'date_from', 'date_to']);

        $results = FryerResult::query()
            ->when($filters['device_code'] ?? null, fn ($query, $value) => $query->where('device_code', 'like', "%{$value}%"))
            ->when($filters['preset_id'] ?? null, fn ($query, $value) => $query->where('preset_id', $value))
            ->when($filters['result_status'] ?? null, fn ($query, $value) => $query->where('result_status', $value))
            ->when($filters['date_from'] ?? null, fn ($query, $value) => $query->whereDate('fried_at', '>=', $value))
            ->when($filters['date_to'] ?? null, fn ($query, $value) => $query->whereDate('fried_at', '<=', $value))
            ->latest('fried_at')
            ->latest()
            ->paginate(12)
            ->withQueryString()
            ->through(fn (FryerResult $result): array => $this->serializeResult($result));

        return Inertia::render('fryer-results/Index', [
            'filters' => $filters,
            'results' => $results,
            'presets' => $this->presetOptions(),
            'statuses' => self::STATUSES,
        ]);
    }

    public function create(): Response
    {
        return Inertia::render('fryer-results/Form', [
            'mode' => 'create',
            'result' => null,
            'presets' => $this->presetOptions(),
            'statuses' => self::STATUSES,
        ]);
    }

    public function store(Request $request): RedirectResponse
    {
        $data = $this->validatedData($request);
        $data['preset_name'] = $this->resolvePresetName($data['preset_id'] ?? null, $request->string('preset_name')->toString() ?: null);
        $data['log_id'] = $data['log_id'] ?? $this->findLatestLogId($data['device_code']);

        if ($request->hasFile('result_photo')) {
            $data['result_photo'] = $request->file('result_photo')->store('fryer-results', 'public');
        }

        $result = FryerResult::create($data);

        return redirect()
            ->route('fryer-results.show', $result)
            ->with('success', 'Hasil penggorengan berhasil disimpan.');
    }

    public function show(FryerResult $fryerResult): Response
    {
        return Inertia::render('fryer-results/Show', [
            'result' => $this->serializeResult($fryerResult),
            'lastLog' => $this->logSummary($fryerResult),
        ]);
    }

    public function edit(FryerResult $fryerResult): Response
    {
        return Inertia::render('fryer-results/Form', [
            'mode' => 'edit',
            'result' => $this->serializeResult($fryerResult),
            'presets' => $this->presetOptions(),
            'statuses' => self::STATUSES,
        ]);
    }

    public function update(Request $request, FryerResult $fryerResult): RedirectResponse
    {
        $data = $this->validatedData($request);
        $data['preset_name'] = $this->resolvePresetName($data['preset_id'] ?? null, $request->string('preset_name')->toString() ?: $fryerResult->preset_name);
        $data['log_id'] = $data['log_id'] ?? $fryerResult->log_id ?? $this->findLatestLogId($data['device_code']);

        if ($request->hasFile('result_photo')) {
            if ($fryerResult->result_photo) {
                Storage::disk('public')->delete($fryerResult->result_photo);
            }

            $data['result_photo'] = $request->file('result_photo')->store('fryer-results', 'public');
        }

        $fryerResult->update($data);

        return redirect()
            ->route('fryer-results.show', $fryerResult)
            ->with('success', 'Hasil penggorengan berhasil diperbarui.');
    }

    public function destroy(FryerResult $fryerResult): RedirectResponse
    {
        if ($fryerResult->result_photo) {
            Storage::disk('public')->delete($fryerResult->result_photo);
        }

        $fryerResult->delete();

        return redirect()
            ->route('fryer-results.index')
            ->with('success', 'Hasil penggorengan berhasil dihapus.');
    }

    protected function validatedData(Request $request): array
    {
        return $request->validate([
            'device_code' => ['required', 'string', 'max:255'],
            'log_id' => ['nullable', 'integer'],
            'preset_id' => ['nullable', 'integer'],
            'result_photo' => ['nullable', 'image', 'max:5120'],
            'result_status' => ['nullable', 'string', Rule::in(self::STATUSES)],
            'color_result' => ['nullable', 'string', 'max:255'],
            'texture_result' => ['nullable', 'string', 'max:255'],
            'taste_note' => ['nullable', 'string'],
            'operator_note' => ['nullable', 'string'],
            'fried_at' => ['nullable', 'date'],
        ]);
    }

    protected function serializeResult(FryerResult $result): array
    {
        return [
            'id' => $result->id,
            'device_code' => $result->device_code,
            'log_id' => $result->log_id,
            'preset_id' => $result->preset_id,
            'preset_name' => $result->preset_name,
            'result_photo' => $result->result_photo,
            'result_photo_url' => $result->result_photo_url,
            'result_status' => $result->result_status,
            'color_result' => $result->color_result,
            'texture_result' => $result->texture_result,
            'taste_note' => $result->taste_note,
            'operator_note' => $result->operator_note,
            'fried_at' => $result->fried_at?->format('Y-m-d H:i:s'),
            'fried_at_input' => $result->fried_at?->format('Y-m-d\TH:i'),
            'created_at' => $result->created_at?->format('Y-m-d H:i:s'),
            'updated_at' => $result->updated_at?->format('Y-m-d H:i:s'),
        ];
    }

    protected function presetOptions(): array
    {
        $table = $this->firstExistingTable(['fryer_presets', 'presets']);

        if (! $table) {
            return [];
        }

        $nameColumn = Schema::hasColumn($table, 'name') ? 'name' : (Schema::hasColumn($table, 'preset_name') ? 'preset_name' : null);

        if (! $nameColumn) {
            return [];
        }

        return DB::table($table)
            ->select(['id', DB::raw("{$nameColumn} as name")])
            ->orderBy($nameColumn)
            ->get()
            ->map(fn ($preset): array => ['id' => $preset->id, 'name' => $preset->name])
            ->all();
    }

    protected function resolvePresetName(?int $presetId, ?string $fallback = null): ?string
    {
        if (! $presetId) {
            return $fallback;
        }

        $table = $this->firstExistingTable(['fryer_presets', 'presets']);

        if (! $table) {
            return $fallback;
        }

        $nameColumn = Schema::hasColumn($table, 'name') ? 'name' : (Schema::hasColumn($table, 'preset_name') ? 'preset_name' : null);

        if (! $nameColumn) {
            return $fallback;
        }

        return DB::table($table)->where('id', $presetId)->value($nameColumn) ?: $fallback;
    }

    protected function findLatestLogId(string $deviceCode): ?int
    {
        $table = $this->firstExistingTable(['fryer_logs', 'temperature_logs', 'device_logs']);

        if (! $table || ! Schema::hasColumn($table, 'device_code')) {
            return null;
        }

        return DB::table($table)
            ->where('device_code', $deviceCode)
            ->when(Schema::hasColumn($table, 'created_at'), fn ($query) => $query->orderByDesc('created_at'))
            ->when(Schema::hasColumn($table, 'id'), fn ($query) => $query->orderByDesc('id'))
            ->value('id');
    }

    protected function logSummary(FryerResult $result): ?array
    {
        $table = $this->firstExistingTable(['fryer_logs', 'temperature_logs', 'device_logs']);

        if (! $table) {
            return null;
        }

        $query = DB::table($table);

        if ($result->log_id && Schema::hasColumn($table, 'id')) {
            $query->where('id', $result->log_id);
        } elseif (Schema::hasColumn($table, 'device_code')) {
            $query->where('device_code', $result->device_code)
                ->when(Schema::hasColumn($table, 'created_at'), fn ($query) => $query->orderByDesc('created_at'))
                ->when(Schema::hasColumn($table, 'id'), fn ($query) => $query->orderByDesc('id'));
        } else {
            return null;
        }

        $log = $query->first();

        if (! $log) {
            return null;
        }

        $temperatureColumn = collect(['temperature', 'temperature_celsius', 'current_temperature', 'last_temperature', 'suhu'])
            ->first(fn ($column) => Schema::hasColumn($table, $column));

        return [
            'id' => $log->id ?? null,
            'temperature' => $temperatureColumn ? $log->{$temperatureColumn} : null,
            'logged_at' => $log->logged_at ?? $log->created_at ?? null,
        ];
    }

    protected function firstExistingTable(array $tables): ?string
    {
        return collect($tables)->first(fn (string $table): bool => Schema::hasTable($table));
    }
}
