// mem.h - arenas and simple generic containers.
//
// Usage:
//   Arena perm = arena_make(MB(64));
//   Foo* foo = push_struct<Foo>(&perm);
//   Array<int> xs = array_make<int>(&perm, 16);
//   array_push(&xs, 42);
//   arena_reset(&scratch);      // free everything in one go
//
// All allocations are zeroed. Nothing is freed individually.
#pragma once

#include <assert.h>
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

typedef int8_t   i8;
typedef int16_t  i16;
typedef int32_t  i32;
typedef int64_t  i64;
typedef uint8_t  u8;
typedef uint16_t u16;
typedef uint32_t u32;
typedef uint64_t u64;
typedef float    f32;
typedef double   f64;

#define KB(x) ((size_t)(x) << 10)
#define MB(x) ((size_t)(x) << 20)

// ---------------------------------------------------------------------------
// Arena: a fixed block of memory with a bump pointer.

struct Arena {
    u8*    base;
    size_t cap;
    size_t used;
};

static Arena arena_make(size_t cap) {
    Arena a = {};
    a.base = (u8*)malloc(cap);
    assert(a.base && "arena_make: out of memory");
    a.cap = cap;
    return a;
}

static void arena_release(Arena* a) {
    free(a->base);
    *a = {};
}

static void arena_reset(Arena* a) {
    a->used = 0;
}

static size_t align_up(size_t x, size_t align) {
    return (x + (align - 1)) & ~(align - 1);
}

static void* arena_push(Arena* a, size_t size, size_t align = 16) {
    size_t start = align_up(a->used, align);
    assert(start + size <= a->cap && "arena_push: arena full");
    a->used = start + size;
    void* p = a->base + start;
    memset(p, 0, size);
    return p;
}

template <typename T>
static T* push_struct(Arena* a) {
    return (T*)arena_push(a, sizeof(T), alignof(T) > 16 ? alignof(T) : 16);
}

template <typename T>
static T* push_array(Arena* a, size_t count) {
    return (T*)arena_push(a, sizeof(T) * count, alignof(T) > 16 ? alignof(T) : 16);
}

// Temporary allocations: take a mark, allocate, rewind back to the mark.
struct ArenaMark {
    Arena* arena;
    size_t used;
};

static ArenaMark arena_mark(Arena* a) {
    return ArenaMark{a, a->used};
}

static void arena_rewind(ArenaMark m) {
    m.arena->used = m.used;
}

// ---------------------------------------------------------------------------
// Slice: a pointer and a count. Does not own memory.

template <typename T>
struct Slice {
    T*  data;
    i32 count;
};

// ---------------------------------------------------------------------------
// Array: a growable array that lives in an arena.
// Growing allocates a new block in the arena (or extends in place when the
// array is the last thing allocated). The old block is simply abandoned.

template <typename T>
struct Array {
    T*     data;
    i32    count;
    i32    cap;
    Arena* arena;
};

template <typename T>
static Array<T> array_make(Arena* a, i32 cap) {
    Array<T> arr = {};
    arr.arena = a;
    arr.cap = cap > 0 ? cap : 8;
    arr.data = push_array<T>(a, arr.cap);
    return arr;
}

template <typename T>
static void array_reserve(Array<T>* arr, i32 cap) {
    if (cap <= arr->cap) return;
    Arena* a = arr->arena;
    u8* end = (u8*)(arr->data + arr->cap);
    size_t extra = sizeof(T) * (size_t)(cap - arr->cap);
    if (end == a->base + a->used && a->used + extra <= a->cap) {
        // Last allocation in the arena: grow in place.
        memset(end, 0, extra);
        a->used += extra;
    } else {
        T* data = push_array<T>(a, cap);
        memcpy(data, arr->data, sizeof(T) * arr->count);
        arr->data = data;
    }
    arr->cap = cap;
}

template <typename T>
static T* array_push(Array<T>* arr, T v) {
    if (arr->count == arr->cap) array_reserve(arr, arr->cap * 2);
    T* slot = &arr->data[arr->count++];
    *slot = v;
    return slot;
}

template <typename T>
static T array_pop(Array<T>* arr) {
    assert(arr->count > 0);
    return arr->data[--arr->count];
}

template <typename T>
static void array_clear(Array<T>* arr) {
    arr->count = 0;
}

template <typename T>
static Slice<T> array_slice(Array<T> arr) {
    return Slice<T>{arr.data, arr.count};
}
