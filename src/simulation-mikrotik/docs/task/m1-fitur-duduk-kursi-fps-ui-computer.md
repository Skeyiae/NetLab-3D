# M1: Fitur Duduk Kursi + FPS + UI Computer

## Tujuan
Membuat fitur interaksi kursi yang mengubah perspektif player ke first-person dan menampilkan UI layar komputer dengan tampilan mirip Windows 11, dilengkapi dengan software MikroTik Terminal dan pengaturan internet.

## Komponen Utama

### 1. Interaksi Kursi
- Player berinteraksi dengan objek berlabel "kursi"
- Trigger animasi duduk
- Player terkunci pada posisi kursi

### 2. Perubahan Kamera
- Kamera beralih ke mode first-person (FPS)
- View menghadap ke monitor komputer di depan kursi
- Smooth transition dari third-person ke first-person

### 3. UI Layar Komputer
**Tampilan Desktop (Referensi Windows 11)**
- Desktop interface yang familiar dan intuitif
- Taskbar di bagian bawah
- Icon aplikasi yang clear dan mudah diakses

**Software Utama:**
1. **MikroTik Terminal**
   - Window terminal dengan command-line interface
   - Input area untuk command
   - Output area untuk response
   
2. **Pengaturan Internet**
   - Window untuk konfigurasi network
   - Interface sederhana untuk setting IP, DNS, Gateway
   - Toggle untuk DHCP/Static

### 4. Buku Petunjuk (Tablet)
**Mekanik:**
- Muncul button untuk membuka buku saat duduk
- Menggunakan model tablet 3D
- Mekanik referensi dari journal Phasmophobia:
  - Toggle open/close dengan tombol
  - Dapat dibaca sambil tetap di kursi
  - Animasi smooth saat membuka/menutup

**Konten:**
- Panduan penggunaan MikroTik
- Instruksi praktikum
- Reference material jaringan

## Flow Interaction

```
Player mendekati kursi
  ↓
Prompt "Duduk" muncul
  ↓
Player menekan tombol interaksi
  ↓
Animasi duduk + Kamera beralih FPS
  ↓
UI Layar Computer muncul (Desktop Windows 11-like)
  ↓
Player dapat:
  - Membuka MikroTik Terminal
  - Membuka Pengaturan Internet
  - Membuka Buku Petunjuk (Tablet)
  - Keluar dari kursi
```

## Requirements untuk Implementor

### Client-Side
- System untuk mengubah CameraType ke first-person saat duduk
- UI framework untuk desktop computer interface
- UI components untuk MikroTik Terminal dan Settings
- Input handling untuk command terminal
- 3D model tablet untuk buku petunjuk
- Animasi open/close untuk tablet

### Server-Side
- Validasi state pemain (duduk/berdiri)
- Logic untuk lock player position di kursi
- State management untuk session pemain di komputer

### Assets Needed
- Animasi duduk
- Model kursi dengan interaction point
- Icon untuk desktop apps
- Model tablet 3D
- UI sprites untuk Windows 11-style interface

## Target Pengguna
- Programmer: Implementasi mudah dimengerti dengan struktur modular
- AI Murah: Instruksi high-level yang jelas tanpa detail implementasi low-level

## Success Criteria
✅ Player dapat duduk di kursi dengan smooth animation  
✅ Kamera beralih ke FPS menghadap monitor  
✅ UI desktop computer muncul dengan tampilan familiar (Windows 11-like)  
✅ MikroTik Terminal dapat dibuka dan menerima input  
✅ Pengaturan Internet dapat dibuka dan digunakan  
✅ Buku petunjuk (tablet) dapat dibuka/ditutup dengan mekanik seperti Phasmophobia  
✅ Player dapat keluar dari kursi dan kembali ke normal view  

## Notes
- Fokus pada UX yang intuitif dan familiar
- Referensi UI Windows 11 untuk kemudahan pengguna
- Mekanik tablet mengikuti best practice dari Phasmophobia journal
- Hindari detail implementasi low-level
- Prioritas pada clarity untuk programmer dan AI
