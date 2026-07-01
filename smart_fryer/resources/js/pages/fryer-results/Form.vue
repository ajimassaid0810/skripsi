<script setup lang="ts">
import InputError from '@/components/InputError.vue';
import { Head, Link, useForm } from '@inertiajs/vue3';

type Preset = {
    id: number;
    name: string;
};

type FryerResult = {
    id: number;
    device_code: string;
    preset_id: number | null;
    result_photo_url: string | null;
    result_status: string | null;
    color_result: string | null;
    texture_result: string | null;
    taste_note: string | null;
    operator_note: string | null;
    fried_at_input: string | null;
};

const props = defineProps<{
    mode: 'create' | 'edit';
    result: FryerResult | null;
    presets: Preset[];
    statuses: string[];
}>();

const form = useForm({
    device_code: props.result?.device_code ?? '',
    preset_id: props.result?.preset_id ? String(props.result.preset_id) : '',
    result_photo: null as File | null,
    result_status: props.result?.result_status ?? '',
    color_result: props.result?.color_result ?? '',
    texture_result: props.result?.texture_result ?? '',
    taste_note: props.result?.taste_note ?? '',
    operator_note: props.result?.operator_note ?? '',
    fried_at: props.result?.fried_at_input ?? '',
});

const submit = () => {
    if (props.mode === 'edit' && props.result) {
        form.transform((data) => ({ ...data, _method: 'put' })).post(`/fryer-results/${props.result.id}`, {
            forceFormData: true,
        });

        return;
    }

    form.post('/fryer-results', {
        forceFormData: true,
    });
};
</script>

<template>
    <Head :title="mode === 'create' ? 'Tambah Hasil Penggorengan' : 'Edit Hasil Penggorengan'" />

    <div class="flex flex-1 flex-col gap-4 p-4">
        <div>
            <h1 class="text-2xl font-semibold tracking-tight">
                {{ mode === 'create' ? 'Tambah Hasil Penggorengan' : 'Edit Hasil Penggorengan' }}
            </h1>
            <p class="text-sm text-muted-foreground">
                Simpan dokumentasi foto, status, warna, tekstur, rasa, dan catatan operator.
            </p>
        </div>

        <form class="max-w-3xl rounded-lg border bg-card p-4" @submit.prevent="submit">
            <div class="grid gap-4 md:grid-cols-2">
                <div class="space-y-2">
                    <label class="text-sm font-medium" for="device_code">Device code</label>
                    <input
                        id="device_code"
                        v-model="form.device_code"
                        class="h-10 w-full rounded-md border bg-background px-3 text-sm"
                        placeholder="FRYER-001"
                    />
                    <InputError :message="form.errors.device_code" />
                </div>

                <div class="space-y-2">
                    <label class="text-sm font-medium" for="preset_id">Preset</label>
                    <select
                        id="preset_id"
                        v-model="form.preset_id"
                        class="h-10 w-full rounded-md border bg-background px-3 text-sm"
                    >
                        <option value="">Tanpa preset</option>
                        <option v-for="preset in presets" :key="preset.id" :value="String(preset.id)">
                            {{ preset.name }}
                        </option>
                    </select>
                    <InputError :message="form.errors.preset_id" />
                </div>

                <div class="space-y-2">
                    <label class="text-sm font-medium" for="result_status">Status hasil</label>
                    <select
                        id="result_status"
                        v-model="form.result_status"
                        class="h-10 w-full rounded-md border bg-background px-3 text-sm capitalize"
                    >
                        <option value="">Pilih status</option>
                        <option v-for="status in statuses" :key="status" :value="status">
                            {{ status }}
                        </option>
                    </select>
                    <InputError :message="form.errors.result_status" />
                </div>

                <div class="space-y-2">
                    <label class="text-sm font-medium" for="fried_at">Waktu penggorengan</label>
                    <input
                        id="fried_at"
                        v-model="form.fried_at"
                        class="h-10 w-full rounded-md border bg-background px-3 text-sm"
                        type="datetime-local"
                    />
                    <InputError :message="form.errors.fried_at" />
                </div>

                <div class="space-y-2">
                    <label class="text-sm font-medium" for="color_result">Warna</label>
                    <input
                        id="color_result"
                        v-model="form.color_result"
                        class="h-10 w-full rounded-md border bg-background px-3 text-sm"
                        placeholder="kuning keemasan"
                    />
                    <InputError :message="form.errors.color_result" />
                </div>

                <div class="space-y-2">
                    <label class="text-sm font-medium" for="texture_result">Tekstur</label>
                    <input
                        id="texture_result"
                        v-model="form.texture_result"
                        class="h-10 w-full rounded-md border bg-background px-3 text-sm"
                        placeholder="renyah"
                    />
                    <InputError :message="form.errors.texture_result" />
                </div>

                <div class="space-y-2 md:col-span-2">
                    <label class="text-sm font-medium" for="result_photo">Foto hasil</label>
                    <input
                        id="result_photo"
                        class="w-full rounded-md border bg-background px-3 py-2 text-sm"
                        type="file"
                        accept="image/*"
                        @input="form.result_photo = ($event.target as HTMLInputElement).files?.[0] ?? null"
                    />
                    <InputError :message="form.errors.result_photo" />
                    <img
                        v-if="result?.result_photo_url"
                        :src="result.result_photo_url"
                        alt="Foto hasil penggorengan saat ini"
                        class="mt-2 h-32 w-48 rounded-md object-cover"
                    />
                </div>

                <div class="space-y-2 md:col-span-2">
                    <label class="text-sm font-medium" for="taste_note">Catatan rasa</label>
                    <textarea
                        id="taste_note"
                        v-model="form.taste_note"
                        class="min-h-24 w-full rounded-md border bg-background px-3 py-2 text-sm"
                    />
                    <InputError :message="form.errors.taste_note" />
                </div>

                <div class="space-y-2 md:col-span-2">
                    <label class="text-sm font-medium" for="operator_note">Catatan operator</label>
                    <textarea
                        id="operator_note"
                        v-model="form.operator_note"
                        class="min-h-24 w-full rounded-md border bg-background px-3 py-2 text-sm"
                    />
                    <InputError :message="form.errors.operator_note" />
                </div>
            </div>

            <div class="mt-5 flex gap-2">
                <button
                    type="submit"
                    class="h-9 rounded-md bg-primary px-4 text-sm font-medium text-primary-foreground shadow-sm hover:bg-primary/90 disabled:opacity-50"
                    :disabled="form.processing"
                >
                    Simpan
                </button>
                <Link href="/fryer-results" class="h-9 rounded-md border px-4 py-2 text-sm font-medium hover:bg-accent">
                    Batal
                </Link>
            </div>
        </form>
    </div>
</template>
