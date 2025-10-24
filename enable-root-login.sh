#!/bin/bash

# Script untuk mengaktifkan root login dengan password di Ubuntu
# PERINGATAN: Ini mengurangi keamanan server Anda!

echo "==================================="
echo "Enable Root Login SSH Configuration"
echo "==================================="
echo ""

# Cek apakah dijalankan sebagai root
if [ "$EUID" -ne 0 ]; then 
    echo "ERROR: Script ini harus dijalankan sebagai root atau dengan sudo"
    echo "Gunakan: sudo bash enable-root-login.sh"
    exit 1
fi

# Backup file konfigurasi SSH
echo "[1/5] Backup konfigurasi SSH..."
cp /etc/ssh/sshd_config /etc/ssh/sshd_config.backup.$(date +%Y%m%d_%H%M%S)
echo "✓ Backup tersimpan"

# Set password untuk root jika belum ada
echo ""
echo "[2/5] Set password untuk user root..."
echo "Silakan masukkan password baru untuk root:"
passwd root

# Modifikasi konfigurasi SSH
echo ""
echo "[3/5] Mengubah konfigurasi SSH..."

# Aktifkan PermitRootLogin
sed -i 's/^#*PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config
if ! grep -q "^PermitRootLogin" /etc/ssh/sshd_config; then
    echo "PermitRootLogin yes" >> /etc/ssh/sshd_config
fi

# Aktifkan PasswordAuthentication
sed -i 's/^#*PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config
if ! grep -q "^PasswordAuthentication" /etc/ssh/sshd_config; then
    echo "PasswordAuthentication yes" >> /etc/ssh/sshd_config
fi

# Nonaktifkan PubkeyAuthentication (opsional)
sed -i 's/^#*PubkeyAuthentication.*/PubkeyAuthentication no/' /etc/ssh/sshd_config
if ! grep -q "^PubkeyAuthentication" /etc/ssh/sshd_config; then
    echo "PubkeyAuthentication no" >> /etc/ssh/sshd_config
fi

echo "✓ Konfigurasi SSH diubah"

# Test konfigurasi SSH
echo ""
echo "[4/5] Test konfigurasi SSH..."
sshd -t
if [ $? -eq 0 ]; then
    echo "✓ Konfigurasi SSH valid"
else
    echo "✗ ERROR: Konfigurasi SSH tidak valid!"
    echo "Mengembalikan backup..."
    cp /etc/ssh/sshd_config.backup.* /etc/ssh/sshd_config
    exit 1
fi

# Restart SSH service
echo ""
echo "[5/5] Restart SSH service..."
systemctl restart sshd || systemctl restart ssh
echo "✓ SSH service direstart"

echo ""
echo "==================================="
echo "✓ SELESAI!"
echo "==================================="
echo ""
echo "Root login dengan password sudah diaktifkan."
echo "Anda sekarang bisa login dengan:"
echo "  ssh root@your-server-ip"
echo ""
echo "CATATAN KEAMANAN:"
echo "- Gunakan password yang kuat untuk root"
echo "- Pertimbangkan untuk menggunakan port SSH non-standar"
echo "- Install fail2ban untuk proteksi brute force"
echo "- Backup file tersimpan di: /etc/ssh/sshd_config.backup.*"
echo ""
