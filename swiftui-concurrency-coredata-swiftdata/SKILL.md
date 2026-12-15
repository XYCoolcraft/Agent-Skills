---
name: swiftui-concurrency-coredata-swiftdata
title: SwiftUI Structured Concurrency, SwiftData & CoreData
category: code
weight: 3
summary: Arsitektur iOS modern dengan Swift 6 Concurrency (@MainActor, @Observable, .task), persistensi SwiftData (@Model, @ModelActor), dan migrasi CoreData.
triggers: swiftui concurrency, swiftdata, @ModelActor, @Observable swiftui, swift 6 strict concurrency, coredata swiftui, TaskGroup swift, swiftui task modifier
---
# SwiftUI Structured Concurrency, SwiftData & CoreData

Bangun aplikasi iOS/macOS modern yang bebas *data race* di Swift 6 Strict Concurrency, responsif 120Hz ProMotion tanpa memblokir `@MainActor`, dan memiliki lapisan persistensi lokal yang aman saat migrasi skema.

## 1. `@Observable` & Structured Concurrency di SwiftUI
- Gunakan macro `@Observable` (iOS 17+) alih-alih `ObservableObject` + `@Published` agar SwiftUI melacak pembacaan properti secara *fine-grained* (hanya view yang membaca properti berubah yang di-re-evaluate).
- Tandai ViewModel UI dengan `@MainActor` dan gunakan modifier `.task(id: query)` pada View untuk pekerjaan asinkron — SwiftUI otomatis membatalkan `Task` saat view menghilang atau `id` berubah:
```swift
@Observable
@MainActor
final class SearchViewModel {
    var query = ""
    var results: [Article] = []
    var isLoading = false

    func runSearch() async {
        let q = query.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { results = []; return }
        isLoading = true
        defer { isLoading = false }
        do {
            try await Task.sleep(for: .milliseconds(300)) // debounce otomatis batal via .task(id:)
            results = try await apiClient.search(q)
        } catch is CancellationError {
            // diabaikan secara normal saat user mengetik ulang
        } catch { /* tampilkan error state */ }
    }
}
```
- **Paralelisme Terstruktur**: gunakan `async let` (jumlah tugas tetap) atau `withThrowingTaskGroup` (jumlah dinamis) ketimbang `Task.detached` yang memutus *cooperative cancellation* dan prioritas task.

## 2. SwiftData Background Work (`@ModelActor`) & CoreData Interop
- **JANGAN Lakukan Bulk Insert/Sync di `mainContext`**: memproses ribuan record JSON di main thread membekukan animasi SwiftUI. Buat background actor dengan `@ModelActor`:
```swift
@ModelActor
actor SyncPersistenceActor {
    func upsertItems(_ payloads: [ItemDTO]) throws {
        for dto in payloads {
            let model = Item(id: dto.id, title: dto.title)
            modelContext.insert(model)
        }
        try modelContext.save()
    }
}
```
- **Aturan `Sendable` Lintas Actor**: `ModelContext` dan `@Model` (maupun `NSManagedObject` CoreData) **TIDAK `Sendable`**! Jangan pernah mengoper objek `@Model` antar actor/thread — oper `PersistentIdentifier` (atau `NSManagedObjectID` di CoreData) lalu fetch ulang di konteks tujuan.
- **Optimasi `@Query`**: batasi jumlah data dengan `FetchDescriptor` (`fetchLimit`, `#Predicate`, `sortBy`), dan pertimbangkan CoreData langsung jika aplikasi membutuhkan dukungan iOS < 17, custom `NSFetchedResultsController` sectioning kompleks, atau *compound unique constraints* tingkat lanjut.

## 3. Migrasi Skema & Edge Cases
- **VersionedSchema + SchemaMigrationPlan**: untuk aplikasi produksi SwiftData, wajib bungkus model dalam `VersionedSchema` sejak rilis v1 agar penambahan relasi/transformasi kolom di v2 tidak menyebabkan crash startup pada pengguna lama.
- **Hindari `Task { ... }` Tak Terkontrol di `onAppear`**: gunakan `.task` agar lifecycle terikat otomatis; jika memakai `Task` di tombol aksi, simpan handle dan batalkan saat tidak relevan.
- **Batch Faulting**: pada CoreData, set `fetchBatchSize = 25` agar memori tidak meledak saat menampilkan daftar besar.

## 4. Standar Output
- Sertakan kode Swift 6 strict-concurrency compliant (`@MainActor`, `Sendable` DTO, `@ModelActor` untuk background sync, penanganan `CancellationError`), serta skema migrasi `VersionedSchema` bila ada perubahan model.
