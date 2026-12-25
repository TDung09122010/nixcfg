#!/usr/bin/env bash
set -euo pipefail

# === CẤU HÌNH ===
FLAKE_HOST="nixos"
DISK="/dev/sda"
USB_PART="/dev/sdb1" # Phân vùng Ventoy/USB chứa keys.txt
CACHIX_NAME="my-nixos-v3"
CACHIX_KEY="N9p8XCfhGHu8xjREuAW8wocs90dy0gmvAutcAmT2Qnc="
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 1. Phải chạy bằng root
if [[ "${EUID}" -ne 0 ]]; then
  echo "Lỗi: Hãy chạy bằng sudo: sudo bash install.sh"
  exit 1
fi

# 2. Kiểm tra placeholder Cachix
if [[ "${CACHIX_KEY}" == "<PUBLIC_KEY_CACHIX_CUA_BAN>" ]]; then
  echo "Lỗi: Bạn chưa điền CACHIX_KEY ở đầu file install.sh."
  exit 1
fi

# 3. Kiểm tra mạng
if ! ping -c 1 -W 3 1.1.1.1 >/dev/null 2>&1; then
  echo "Lỗi: Chưa có mạng. Hãy chạy 'nmtui' để kết nối Wi-Fi trước."
  exit 1
fi

# 4. Tự động tìm và lấy keys.txt
validate_key() {
  local f="$1"
  [[ -s "${f}" ]] && grep -qE '^AGE-SECRET-KEY-1[A-Z0-9]{50,}$' "${f}"
}

KEY_FILE=""
if [[ -n "${1:-}" ]] && validate_key "$1"; then
  KEY_FILE="$1"
elif validate_key "/tmp/keys.txt"; then
  KEY_FILE="/tmp/keys.txt"
elif validate_key "/mnt/usb/keys.txt"; then
  KEY_FILE="/mnt/usb/keys.txt"
else
  echo "==> Đang tự tìm keys.txt trên USB..."
  modprobe exfat 2>/dev/null || true
  mkdir -p /mnt/usb
  for dev in /dev/disk/by-label/Ventoy /dev/disk/by-label/VENTOY "${USB_PART}"; do
    if [[ -b "${dev}" ]] && mount -o ro "${dev}" /mnt/usb 2>/dev/null; then
      if validate_key "/mnt/usb/keys.txt"; then
        cp /mnt/usb/keys.txt /tmp/keys.txt
        chmod 600 /tmp/keys.txt
        KEY_FILE="/tmp/keys.txt"
        echo "    Đã lấy keys.txt từ ${dev}"
      fi
      umount /mnt/usb 2>/dev/null || true
      [[ -n "${KEY_FILE}" ]] && break
    fi
  done

  # Fallback: quét thô chỉ-đọc trên phân vùng USB nếu Ventoy không cho mount
  if [[ -z "${KEY_FILE}" && -b "${USB_PART}" ]]; then
    echo "    Không mount được ${USB_PART}, thử quét trực tiếp chuỗi khóa (chỉ đọc)..."
    if grep -a -o -m1 'AGE-SECRET-KEY-1[A-Z0-9]*' "${USB_PART}" > /tmp/keys.txt 2>/dev/null \
       && validate_key "/tmp/keys.txt"; then
      chmod 600 /tmp/keys.txt
      KEY_FILE="/tmp/keys.txt"
      echo "    Đã cứu được keys.txt từ ${USB_PART}!"
    else
      rm -f /tmp/keys.txt
    fi
  fi
fi

if [[ -z "${KEY_FILE}" ]]; then
  read -rp "Không tự tìm thấy keys.txt. Nhập đường dẫn file keys.txt: " KEY_FILE
  if ! validate_key "${KEY_FILE}"; then
    echo "Lỗi: File khóa không hợp lệ hoặc không tồn tại: ${KEY_FILE}"
    exit 1
  fi
fi

# 5. Xác nhận trước khi xóa ổ
if [[ ! -b "${DISK}" ]]; then
  echo "Lỗi: Không tìm thấy ổ ${DISK}. Kiểm tra bằng 'lsblk'."
  exit 1
fi

lsblk -d -o NAME,SIZE,MODEL "${DISK}"
echo ""
echo "CẢNH BÁO: Thao tác tiếp theo sẽ XÓA SẠCH ổ ${DISK}!"
read -rp "Gõ đúng chữ YES để tiếp tục: " CONFIRM
if [[ "${CONFIRM}" != "YES" ]]; then
  echo "Đã hủy, không đụng tới ổ đĩa."
  exit 0
fi

# 6. Phân vùng & format bằng disko
echo "==> [1/4] Chạy disko..."
nix --experimental-features "nix-command flakes" run github:nix-community/disko -- \
  --mode disko "${REPO_DIR}/hosts/nixos/disko.nix"

# Bật ngay phân vùng swap 16GB trên SSD để chống tràn RAM khi cài
SWAP_DEV="$(lsblk -ln -o PATH,FSTYPE "${DISK}" | awk '$2=="swap"{print $1; exit}')"
if [[ -n "${SWAP_DEV}" ]]; then
  swapon "${SWAP_DEV}" 2>/dev/null || true
  echo "    Đã bật swap: ${SWAP_DEV}"
fi

# Bật thêm ZRAM 4GB (zstd, priority=100) trên Live ISO nếu chưa có
if ! swapon --show | grep -q zram; then
  modprobe zram 2>/dev/null || true
  if [[ -b /dev/zram0 ]]; then
    echo zstd > /sys/block/zram0/comp_algorithm 2>/dev/null || true
    echo 4G > /sys/block/zram0/disksize
    mkswap /dev/zram0 >/dev/null
    swapon -p 100 /dev/zram0
    echo "    Đã bật ZRAM 4GB (zstd, priority=100)"
  fi
fi

# 7. Chép khóa age vào /persistent
echo "==> [2/4] Chép keys.txt vào /mnt/persistent/etc/age/keys.txt..."
mkdir -p /mnt/persistent/etc/age
cp "${KEY_FILE}" /mnt/persistent/etc/age/keys.txt
chmod 600 /mnt/persistent/etc/age/keys.txt

# 8. Chép repo cấu hình vào /persistent/etc/nixos
echo "==> [3/4] Chép repo cấu hình vào /mnt/persistent/etc/nixos..."
mkdir -p /mnt/persistent/etc/nixos
cp -a "${REPO_DIR}/." /mnt/persistent/etc/nixos/
chmod +x /mnt/persistent/etc/nixos/deploy.sh 2>/dev/null || true

# 9. Cài NixOS (TMPDIR trên SSD, max-jobs=1, cores=0, ưu tiên binary cache)
echo "==> [4/4] Chạy nixos-install..."
free -h
mkdir -p /mnt/persistent/tmp
chmod 1777 /mnt/persistent/tmp

TMPDIR="/mnt/persistent/tmp" nixos-install \
  --no-root-passwd \
  --flake "/mnt/persistent/etc/nixos#${FLAKE_HOST}" \
  --option max-jobs 2 \
  --option cores 2 \
  --option eval-cache true \
  --option download-buffer-size 67108864 \
  --option extra-substituters "https://nyx-cache.chaotic.cx/?priority=10 https://${CACHIX_NAME}.cachix.org?priority=20" \
  --option extra-trusted-public-keys "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk= ${CACHIX_NAME}.cachix.org-1:${CACHIX_KEY}"

# Dọn thư mục tạm trên SSD sau khi cài xong
rm -rf /mnt/persistent/tmp

echo ""
echo "========================================"
echo "CÀI ĐẶT XONG!"
echo "Khóa age: $(ls -l /mnt/persistent/etc/age/keys.txt)"
echo "Rút USB và chạy: sudo reboot"
echo "========================================"