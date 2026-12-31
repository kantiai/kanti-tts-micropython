#include <string.h>
#include "py/runtime.h"
#include "py/objstr.h"
#include "kanti.h"

typedef struct {
    mp_obj_t callback;
    void *exception;
    vstr_t data;
} receiver;

static int emit(const int16_t *pcm, size_t count, void *ctx) {
    receiver *r = ctx;
    nlr_buf_t frame;
    /* Catch Python exceptions before they can bypass the C lock release. */
    if (nlr_push(&frame) == 0) {
        if (r->callback == MP_OBJ_NULL)
            vstr_add_strn(&r->data, (const char *)pcm, 2 * count);
        else
            mp_call_function_1(r->callback, mp_obj_new_bytes((const byte *)pcm, 2 * count));
        nlr_pop();
        return 0;
    }
    r->exception = frame.ret_val;
    return 1;
}

static mp_obj_t render(mp_obj_t text, mp_obj_t callback, uint32_t seed) {
    receiver r = {.callback = callback};
    if (!mp_obj_is_str(text)) mp_raise_TypeError(MP_ERROR_TEXT("expected str"));
    size_t len;
    const char *s = mp_obj_str_get_data(text, &len);
    if (memchr(s, 0, len)) mp_raise_ValueError(MP_ERROR_TEXT("embedded NUL"));
    if (callback == MP_OBJ_NULL) vstr_init(&r.data, 384);
    kanti_result result = kanti_stream(s, seed, emit, &r);
    if (r.exception) nlr_raise(r.exception);
    if (result.status == KANTI_EMPTY) mp_raise_ValueError(MP_ERROR_TEXT("empty text"));
    if (result.status == KANTI_BUSY) mp_raise_msg(&mp_type_RuntimeError, MP_ERROR_TEXT("voice busy"));
    if (result.status != KANTI_OK) mp_raise_ValueError(MP_ERROR_TEXT("no speech"));
    if (callback == MP_OBJ_NULL) return mp_obj_new_bytes_from_vstr(&r.data);
    return mp_obj_new_int_from_uint(result.count);
}
static mp_obj_t say(size_t n, const mp_obj_t *a) {
    return render(a[0], MP_OBJ_NULL, n == 2 ? (uint32_t)mp_obj_get_int_truncated(a[1]) : KANTI_SEED);
}
static mp_obj_t stream(size_t n, const mp_obj_t *a) {
    if (!mp_obj_is_callable(a[1])) mp_raise_TypeError(MP_ERROR_TEXT("expected callback"));
    return render(a[0], a[1], n == 3 ? (uint32_t)mp_obj_get_int_truncated(a[2]) : KANTI_SEED);
}
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(say_obj, 1, 2, say);
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(stream_obj, 2, 3, stream);
static const mp_rom_map_elem_t module_items[] = {
    {MP_ROM_QSTR(MP_QSTR___name__), MP_ROM_QSTR(MP_QSTR_kanti)},
    {MP_ROM_QSTR(MP_QSTR_say), MP_ROM_PTR(&say_obj)},
    {MP_ROM_QSTR(MP_QSTR_stream), MP_ROM_PTR(&stream_obj)},
    {MP_ROM_QSTR(MP_QSTR_sample_rate), MP_ROM_INT(KANTI_SAMPLE_RATE)},
};
static MP_DEFINE_CONST_DICT(module_dict, module_items);
const mp_obj_module_t kanti_module = {
    .base = {&mp_type_module},
    .globals = (mp_obj_dict_t *)&module_dict,
};
MP_REGISTER_MODULE(MP_QSTR_kanti, kanti_module);
