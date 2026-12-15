---
name: qt-qml-cross-platform-desktop
title: Qt 6 & QML Cross-Platform Native Desktop Engineering
category: code
weight: 3
summary: Arsitektur aplikasi desktop native Qt 6 & QML: pemisahan C++/QML via QML_ELEMENT, QAbstractListModel performa tinggi, CMake qt_add_qml_module, dan threading.
triggers: qt qml, qt6, QML_ELEMENT, QAbstractListModel, qt_add_qml_module, qt quick, q_property, pyside6 qml
---
# Qt 6 & QML Cross-Platform Native Desktop Engineering

Bangun aplikasi desktop native lintas platform (Windows, macOS, Linux, embedded) berperforma tinggi menggunakan **Qt 6**, **Qt Quick (QML)** berakselerasi GPU (RHI: Direct3D/Metal/Vulkan), dan backend C++20/PySide6 yang bersih.

## 1. Pemisahan Tegas C++ Logic vs QML Presentation
- **Aturan Emas**: QML hanya untuk tampilan, animasi, layout, dan binding deklaratif. Seluruh logika bisnis, I/O file, networking, dan komputasi berat wajib berada di C++ (atau Python PySide6).
- **Registrasi Modern Qt 6 (`QML_ELEMENT` & `QML_SINGLETON`)**: tinggalkan `qmlRegisterType` manual dan `setContextProperty` (yang merusak *qmllint*, *qmlcachegen*, dan kompilasi QML ke C++). Gunakan macro deklaratif + `qt_add_qml_module` di `CMakeLists.txt`:
```cpp
class DocumentController : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString title READ title WRITE setTitle NOTIFY titleChanged FINAL)
public:
    explicit DocumentController(QObject *parent = nullptr);
    QString title() const { return m_title; }
    void setTitle(const QString &t);
signals:
    void titleChanged();
private:
    QString m_title;
};
```
- Gunakan **`REQUIRED` properties** di QML (`required property string label`) agar ketergantungan komponen eksplisit dan diverifikasi secara statis oleh `qmllint`.

## 2. High-Performance Data Models (`QAbstractListModel`)
- Jangan pernah mengoper `QVariantList` berisi ribuan objek ke `ListView` QML — setiap perubahan memaksa seluruh delegate dihancurkan dan dibuat ulang.
- Implementasikan subclass **`QAbstractListModel`** dengan:
  - `roleNames()` bertipe enum (`Qt::UserRole + 1`).
  - Mutasi granular menggunakan `beginInsertRows`/`endInsertRows`, `beginRemoveRows`/`endRemoveRows`, dan `dataChanged(idx, idx, {StatusRole})` (hindari `beginResetModel()` yang melompatkan posisi scroll!).
  - Bungkus dengan `QSortFilterProxyModel` untuk pencarian/filtering real-time tanpa mengubah data sumber.

## 3. Threading Aman, Event Loop & GPU Scene Graph
- **Jangan Pernah Memblokir GUI Thread**: jalankan operasi berat di `QThreadPool` / `QtConcurrent::run` dan komunikasikan hasil kembali ke objek GUI melalui **Queued Signal-Slot** (atau `QMetaObject::invokeMethod(this, [...], Qt::QueuedConnection)`).
- **Object Ownership Trap**: saat C++ mengembalikan pointer `QObject*` ke QML lewat `Q_INVOKABLE`, QML bisa mengambil alih kepemilikan dan men-delete-nya saat GC jika `parent == nullptr`! Selalu tetapkan `parent` atau panggil `QJSEngine::setObjectOwnership(obj, QJSEngine::CppOwnership)`.
- **Qt Quick Controls Styling**: pilih style eksplisit di `main.cpp` (`QQuickStyle::setStyle("Basic")` atau `"Fusion"` / `"FluentWinUI3"` / `"macOS"`) sebelum memuat `QQmlApplicationEngine`, dan pastikan DPI scaling ditangani otomatis oleh Qt 6 (tidak perlu flag legacy Qt 5).

## 4. Build, Tooling & Deployment
- Aktifkan **`qmllint`** di CI untuk menangkap binding loop, properti tak terdefinisi, dan akses context property yang tidak efisien.
- Paketkan rilis produksi dengan `windeployqt` (Windows), `macdeployqt` (macOS + signing), dan `linuxdeploy` / AppImage (Linux).

## 5. Standar Output
- Sertakan `CMakeLists.txt` dengan `qt_add_qml_module`, kelas C++ (`QML_ELEMENT` + `Q_PROPERTY` + `FINAL`), model `QAbstractListModel` bila ada daftar data, serta file `.qml` yang lolos `qmllint`.
