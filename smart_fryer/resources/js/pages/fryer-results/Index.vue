<script setup lang="ts">
import { Head, Link, router } from '@inertiajs/vue3';
import { Plus, Search } from 'lucide-vue-next';
import { reactive } from 'vue';

type Preset = {
    id: number;
    name: string;
};

type FryerResult = {
    id: number;
    device_code: string;
    preset_name: string | null;
    result_status: string | null;
    color_result: string | null;
    texture_result: string | null;
    result_photo_url: string | null;
    fried_at: string | null;
};

type PaginationLink = {
    url: string | null;
    label: string;
    active: boolean;
};

const props = defineProps<{
    filters: Record<string, string | null>;
    results: {
        data: FryerResult[];
        links: PaginationLink[];
    };
    presets: Preset[];
    statuses: string[];
}>();

const filterForm = reactive({
    device_code: props.filters.device_code ?? '',
    preset_id: props.filters.preset_id ?? '',
    result_status: props.filters.result_status ?? '',
    date_from: props.filters.date_from ?? '',
    date_to: props.filters.date_to ?? '',
});

const applyFilters = () => {
    router.get('/fryer-results', filterForm, {
        preserveState: true,
        replace: true,
    });
};

const resetFilters = () => {
    router.get('/fryer-results');
};
</script>

<template>
    <Head title="Hasil Penggorengan" />

    <div class="flex flex-1 flex-col gap-4 p-4">
        <div class="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
            <div>
                <h1 class="text-2xl font-semibold tracking-tight">Hasil Penggorengan</h1>
                <p class="text-sm text-muted-foreground">
                    Dokumentasi foto, catatan, preset, dan status kualitas hasil gorengan.
                </p>
            </div>

            <Link
                href="/fryer-results/create"
                class="inline-flex h-9 items-center justify-center gap-2 rounded-md bg-primary px-4 text-sm font-medium text-primary-foreground shadow-sm hover:bg-primary/90"
            >
                <Plus class="size-4" />
                Tambah Hasil
            </Link>
        </div>

        <form
            class="grid gap-3 rounded-lg border bg-card p-4 md:grid-cols-6"
            @submit.prevent="applyFilters"
        >
            <input
                v-model="filterForm.device_code"
                class="h-9 rounded-md border bg-background px-3 text-sm md:col-span-2"
                placeholder="Device code"
            />

            <select v-model="filterForm.preset_id" class="h-9 rounded-md border bg-background px-3 text-sm">
                <option value="">Semua preset</option>
                <option v-for="preset in presets" :key="preset.id" :value="String(preset.id)">
                    {{ preset.name }}
                </option>
            </select>

            <select v-model="filterForm.result_status" class="h-9 rounded-md border bg-background px-3 text-sm">
                <option value="">Semua status</option>
                <option v-for="status in statuses" :key="status" :value="status">
                    {{ status }}
                </option>
            </select>

            <input
                v-model="filterForm.date_from"
                class="h-9 rounded-md border bg-background px-3 text-sm"
                type="date"
            />

            <input
                v-model="filterForm.date_to"
                class="h-9 rounded-md border bg-background px-3 text-sm"
                type="date"
            />

            <div class="flex gap-2 md:col-span-6">
                <button
                    type="submit"
                    class="inline-flex h-9 items-center justify-center gap-2 rounded-md bg-primary px-4 text-sm font-medium text-primary-foreground shadow-sm hover:bg-primary/90"
                >
                    <Search class="size-4" />
                    Filter
                </button>
                <button
                    type="button"
                    class="h-9 rounded-md border px-4 text-sm font-medium hover:bg-accent"
                    @click="resetFilters"
                >
                    Reset
                </button>
            </div>
        </form>

        <div class="overflow-hidden rounded-lg border bg-card">
            <div class="overflow-x-auto">
                <table class="w-full text-sm">
                    <thead class="border-b bg-muted/50 text-left">
                        <tr>
                            <th class="px-4 py-3 font-medium">Foto</th>
                            <th class="px-4 py-3 font-medium">Device</th>
                            <th class="px-4 py-3 font-medium">Preset</th>
                            <th class="px-4 py-3 font-medium">Status</th>
                            <th class="px-4 py-3 font-medium">Warna</th>
                            <th class="px-4 py-3 font-medium">Tekstur</th>
                            <th class="px-4 py-3 font-medium">Waktu</th>
                            <th class="px-4 py-3 font-medium"></th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr v-for="result in results.data" :key="result.id" class="border-b last:border-0">
                            <td class="px-4 py-3">
                                <img
                                    v-if="result.result_photo_url"
                                    :src="result.result_photo_url"
                                    alt="Foto hasil penggorengan"
                                    class="h-14 w-20 rounded-md object-cover"
                                />
                                <span v-else class="text-muted-foreground">-</span>
                            </td>
                            <td class="px-4 py-3 font-medium">{{ result.device_code }}</td>
                            <td class="px-4 py-3">{{ result.preset_name ?? '-' }}</td>
                            <td class="px-4 py-3 capitalize">{{ result.result_status ?? '-' }}</td>
                            <td class="px-4 py-3">{{ result.color_result ?? '-' }}</td>
                            <td class="px-4 py-3">{{ result.texture_result ?? '-' }}</td>
                            <td class="px-4 py-3">{{ result.fried_at ?? '-' }}</td>
                            <td class="px-4 py-3 text-right">
                                <Link :href="`/fryer-results/${result.id}`" class="text-primary hover:underline">
                                    Detail
                                </Link>
                            </td>
                        </tr>
                        <tr v-if="results.data.length === 0">
                            <td colspan="8" class="px-4 py-8 text-center text-muted-foreground">
                                Belum ada hasil penggorengan.
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>

        <div v-if="results.links.length > 3" class="flex flex-wrap gap-2">
            <Link
                v-for="link in results.links"
                :key="link.label"
                :href="link.url ?? '#'"
                class="rounded-md border px-3 py-1.5 text-sm"
                :class="[
                    link.active ? 'bg-primary text-primary-foreground' : 'hover:bg-accent',
                    !link.url ? 'pointer-events-none opacity-50' : '',
                ]"
                v-html="link.label"
            />
        </div>
    </div>
</template>
