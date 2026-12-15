---
name: game-godot-unity
title: Pengembangan Game Godot (GDScript) & Unity (C#)
category: code
weight: 3
summary: Arsitektur scene/node, state machine karakter, fisika FixedUpdate, object pooling, save system.
triggers: godot, gdscript, unity, unity3d, game engine, c# unity, rigidbody, characterbody, state machine game, game dev
---
# Arsitektur Pengembangan Game (Godot 4 & Unity)

Rancang sistem gameplay yang modular, bebas stutter (*zero-GC spikes*), mudah dikembangkan, dan terasa mantap dimainkan.

## 1. Arsitektur Komponen & Komunikasi Longgar
- **Godot 4**: komposisi lewat Scene & Node, gunakan **Signals** (*call down, signal up*) agar anak node tidak bergantung keras pada struktur parent. Pakai tipe statis GDScript (`var speed: float = 200.0`) untuk performa & keamanan.
- **Unity (C#)**: pisahkan data ke `ScriptableObject`, komunikasi lintas sistem via C# `event`/EventChannel, dan hindari `GameObject.Find` / `GetComponent` di dalam `Update()`.

## 2. Fisika, State Machine & Performa
- Selalu jalankan logika fisika di `_physics_process(delta)` (Godot) atau `FixedUpdate()` (Unity), sementara pembacaan input sekali-tekan (`JustPressed` / `GetKeyDown`) di `_process` / `Update`.
- Gunakan **Finite State Machine (FSM)** eksplisit (`Idle`, `Run`, `Jump`, `Fall`, `Attack`, `Hurt`) ketimbang 15 variabel boolean `isJumping && !isAttacking && ...`.
- Terapkan **Object Pooling** untuk peluru, partikel, dan musuh agar tidak memicu *Garbage Collection stutter*.
- **Save System aman**: simpan JSON/binary berversi (`version: 1`) ke direktori user (`user://` / `Application.persistentDataPath`) dengan penulisan atomik (tulis `.tmp` → rename).
