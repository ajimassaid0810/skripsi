<script setup lang="ts">
import { Head, Link, router } from '@inertiajs/vue3';
import { Pencil, Trash2 } from 'lucide-vue-next';

type FryerResult = {
    id: number;
    device_code: string;
    log_id: number | null;
    preset_name: string | null;
    result_photo_url: string | null;
    result_status: string | null;
    color_result: string | null;
    texture_result: string | null;
    taste_note: string | null;
    operator_note: string | null;
    fried_at: string | null;
};

type LastLog = {
    id: number | null;
    temperature: number | string | null;
    logged_at: string | null;
} | null;

const props = defineProps<{
    result: FryerResult;
    lastLog: LastLog;
}>();

const destroyResult = () => {
    if (confirm('Hapus hasil penggorengan ini?')) {
        router.delete(`/fryer-results/${props.result.id}`);
    }
};
</script>

<template>
    <Head title="Detail Hasil Penggorengan" />

    <div class="flex flex-1 flex-col gap-4 p-4">
        <div class="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
            <div>
                <h1 class="text-2xl font-semibold tracking-tight">Detail Hasil Penggorengan</h1>
                <p class="text-sm text-muted-foreground">{{ result.device_code }}</p>
            </div>

            <div class="flex gap-2">
                <Link
                    :href="`/fryer-results/${result.id}/edit`"
                    class="inline-flex h-9 items-center justify-center gap-2 rounded-md border px-4 text-sm font-medium hover:bg-accent"
                >
                    <Pencil class="size-4" />
                    Edit
                </Link>
                <button
                    class="inline-flex h-9 items-center justify-center gap-2 rounded-md border px-4 text-sm font-medium text-destructive hover:bg-destructive/10"
                    type="button"
                    @click="destroyResult"
                >
                    <Trash2 class="size-4" />
                    Hapus
                </button>
            </div>
        </div>

        <div class="grid gap-4 lg:grid-cols-[360px_1fr]">
            <div class="rounded-lg border bg-card p-4">
                <img
                    v-if="result.result_photo_url"
                    :src="result.result_photo_url"
                    alt="Foto hasil penggorengan"
                    class="aspect-square w-full rounded-md object-cover"
                />
                <div
                    v-else
                    class="flex aspect-square w-full items-center justify-center rounded-md border bg-muted text-sm text-muted-foreground"
                >
                    Foto belum tersedia
                </div>
            </div>

            <div class="rounded-lg border bg-card p-4">
                <dl class="grid gap-4 md:grid-cols-2">
                    <div>
                        <dt class="text-sm text-muted-foreground">Status hasil</dt>
                        <dd class="mt-1 text-base font-medium capitalize">{{ result.result_status ?? '-' }}</dd>
                    </div>
                    <div>
                        <dt class="text-sm text-muted-foreground">Device code</dt>
                        <dd class="mt-1 text-base font-medium">{{ result.device_code }}</dd>
                    </div>
                    <div>
                        <dt class="text-sm text-muted-foreground">Preset</dt>
                        <dd class="mt-1 text-base font-medium">{{ result.preset_name ?? '-' }}</dd>
                    </div>
                    <div>
                        <dt class="text-sm text-muted-foreground">Waktu penggorengan</dt>
                        <dd class="mt-1 text-base font-medium">{{ result.fried_at ?? '-' }}</dd>
                    </div>
                    <div>
                        <dt class="text-sm text-muted-foreground">Warna</dt>
                        <dd class="mt-1 text-base font-medium">{{ result.color_result ?? '-' }}</dd>
                    </div>
                    <div>
                        <dt class="text-sm text-muted-foreground">Tekstur</dt>
                        <dd class="mt-1 text-base font-medium">{{ result.texture_result ?? '-' }}</dd>
                    </div>
                    <div>
                        <dt class="text-sm text-muted-foreground">Log terkait</dt>
                        <dd class="mt-1 text-base font-medium">{{ result.log_id ?? lastLog?.id ?? '-' }}</dd>
                    </div>
                    <div>
                        <dt class="text-sm text-muted-foreground">Suhu terakhir</dt>
                        <dd class="mt-1 text-base font-medium">
                            {{ lastLog?.temperature !== null && lastLog?.temperature !== undefined ? `${lastLog.temperature} °C` : '-' }}
                        </dd>
                    </div>
                    <div class="md:col-span-2">
                        <dt class="text-sm text-muted-foreground">Catatan rasa</dt>
                        <dd class="mt-1 whitespace-pre-line text-base">{{ result.taste_note ?? '-' }}</dd>
                    </div>
                    <div class="md:col-span-2">
                        <dt class="text-sm text-muted-foreground">Catatan operator</dt>
                        <dd class="mt-1 whitespace-pre-line text-base">{{ result.operator_note ?? '-' }}</dd>
                    </div>
                </dl>
            </div>
        </div>

        <Link href="/fryer-results" class="w-fit text-sm text-primary hover:underline">
            Kembali ke daftar
        </Link>
    </div>
</template>
