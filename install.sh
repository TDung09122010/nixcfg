#!/usr/bin/env bash
set -euo pipefail

# === CẤU HÌNH ===
FLAKE_HOST="nixos"
DISK="/dev/sda"
CACHIX_NAME="my-nixos-v3"
CACHIX_KEY="N9p8XCfhGHu8xjREuAW8wocs90dy0gmvAutcAmT2Qnc="
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 1. Phải chạy bằng root trên NixOS Live ISO
if [[ "${EUID}" -ne 0 ]]; then
  echo "Lỗi: Hãy chạy bằng sudo: sudo bash install.sh /duong-dan-toi/keys.txt"
  exit 1
fi

# 2. Kiểm tra đã điền placeholder Cachix chưa
if [[ "${CACHIX_NAME}" == "<ten-cachix>" || "${CACHIX_KEY}" == "<PUBLIC_KEY_CACHIX_CUA_BAN>" ]]; then
  echo "Lỗi: Bạn chưa điền CACHIX_NAME và CACHIX_KEY ở đầu file install.sh."
  exit 1
fi

# 3. Tìm và kiểm tra file keys.txt (KHÔNG xóa ổ nếu thiếu khóa!)
KEY_FILE="${1:-}"
if [[ -z "${KEY_FILE}" ]]; then
  read -rp "Nhập đường dẫn tới file keys.txt (vd: /mnt/usb/keys.txt): " KEY_FILE
fi

if [[ ! -s "${KEY_FILE}" ]]; then
  echo "Lỗi: Không tìm thấy hoặc file rỗng: ${KEY_FILE}"
  exit 1
fi

if ! grep -q "AGE-SECRET-KEY-" "${KEY_FILE}"; then
  echo "Lỗi: ${KEY_FILE} không phải khóa riêng age hợp lệ (thiếu dòng AGE-SECRET-KEY-)."
  exit 1
fi

# 4. Kiểm tra kết nối mạng
if ! ping -c 1 -W 3 1.1.1.1 >/dev/null 2>&1; then
  echo "Lỗi: Chưa có mạng. Hãy chạy 'nmtui' để kết nối Wi-Fi trước."
  exit 1
fi

# 5. Kiểm tra ổ đĩa và xác nhận xóa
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

# 6. Phân vùng & format BTRFS bằng disko
echo "==> [1/4] Chạy disko..."
nix --experimental-features "nix-command flakes" run github:nix-community/disko -- \
  --mode disko "${REPO_DIR}/hosts/nixos/disko.nix"

# 7. Chép khóa age vào /persistent (bắt buộc cho agenix)
echo "==> [2/4] Chép keys.txt vào /mnt/persistent/etc/age/keys.txt..."
mkdir -p /mnt/persistent/etc/age
cp "${KEY_FILE}" /mnt/persistent/etc/age/keys.txt
chmod 600 /mnt/persistent/etc/age/keys.txt

# 8. Chép toàn bộ repo vào /persistent/etc/nixos
echo "==> [3/4] Chép repo cấu hình vào /mnt/persistent/etc/nixos..."
mkdir -p /mnt/persistent/etc/nixos
cp -a "${REPO_DIR}/." /mnt/persistent/etc/nixos/
chmod +x /mnt/persistent/etc/nixos/deploy.sh 2>/dev/null || true

# 9. Cài NixOS với thứ tự cache Chaotic-Nyx -> Cachix -> cache.nixos.org
echo "==> [4/4] Chạy nixos-install..."
nixos-install \
  --no-root-passwd \
  --flake "/mnt/persistent/etc/nixos#${FLAKE_HOST}" \
  --option extra-substituters "https://nyx-cache.chaotic.cx/?priority=10 https://${CACHIX_NAME}.cachix.org?priority=20" \
  --option extra-trusted-public-keys "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk= ${CACHIX_NAME}.cachix.org-1:${CACHIX_KEY}"

echo ""
echo "========================================"
echo "CÀI ĐẶT XONG!"
echo "Kiểm tra lại khóa age: $(ls -l /mnt/persistent/etc/age/keys.txt)"
echo "Rút USB cài đặt và chạy: sudo reboot"
echo "========================================"