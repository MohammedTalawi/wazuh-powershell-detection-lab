#!/usr/bin/env bash
# Linux host, VirtualBox 7.2; creates a new VM, never modifies existing VMs.
set -Eeuo pipefail

VM_NAME="${1:-Windows-Lab}"
OS_TYPE="${2:-Windows11_64}"
ISO="${3:-$HOME/Downloads/Windows11_Client_x64_de-de_26300_9457.iso}"
RAM="${RAM:-6144}"
CPU="${CPU:-2}"
DISK_SIZE="${DISK_SIZE:-81920}"
HOST_ONLY="${HOST_ONLY:-vboxnet0}"
BASE_DIR="${BASE_DIR:-$HOME/VirtualBox VMs}"
VM_DIR="$BASE_DIR/$VM_NAME"
DISK="$VM_DIR/$VM_NAME.vdi"
EXPECTED_SHA256="${EXPECTED_SHA256:-}"

fail() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
for cmd in VBoxManage sha256sum awk nproc ip df realpath; do
    command -v "$cmd" >/dev/null || fail "$cmd fehlt."
done
[[ "$VM_NAME" =~ ^[A-Za-z0-9][A-Za-z0-9_-]*$ ]] || fail 'Ungültiger VM-Name.'
for value in "$RAM" "$CPU" "$DISK_SIZE"; do
    [[ "$value" =~ ^[1-9][0-9]{0,8}$ ]] || fail 'Ressourcen müssen positive Ganzzahlen sein.'
done
[[ -f "$ISO" && -r "$ISO" ]] || fail "ISO nicht lesbar: $ISO"
ISO=$(realpath -- "$ISO")
if VBoxManage showvminfo "$VM_NAME" >/dev/null 2>&1; then
    fail "VM existiert bereits: $VM_NAME"
fi
[[ ! -e "$VM_DIR" && ! -L "$VM_DIR" ]] || fail "VM-Ordner existiert: $VM_DIR"
ip link show "$HOST_ONLY" >/dev/null 2>&1 || fail "Host-only fehlt: $HOST_ONLY"
[[ "$CPU" -le "$(nproc)" ]] || fail 'Zu viele vCPUs.'
AVAILABLE_MB=$(awk '/^MemAvailable:/ {print int($2/1024)}' /proc/meminfo)
[[ "$AVAILABLE_MB" -ge $((RAM + 2048)) ]] || fail "Zu wenig verfügbarer RAM: ${AVAILABLE_MB} MiB."
mkdir -p -- "$BASE_DIR"
FREE_MB=$(df -Pm "$BASE_DIR" | awk 'NR==2 {print $4}')
[[ "$FREE_MB" -ge 40000 ]] || fail "Weniger als 40 GB freier Speicher: ${FREE_MB} MiB."
if [[ "$FREE_MB" -lt "$DISK_SIZE" ]]; then
    printf 'WARNUNG: Dynamische VDI kann größer werden als aktuell freier Speicher.\n' >&2
fi

printf 'VirtualBox: '; VBoxManage --version
printf 'ISO SHA256 wird berechnet...\n'
ACTUAL_SHA256=$(sha256sum -- "$ISO")
ACTUAL_SHA256=${ACTUAL_SHA256%% *}
printf 'SHA256: %s\n' "$ACTUAL_SHA256"
if [[ -n "$EXPECTED_SHA256" ]]; then
    [[ "${EXPECTED_SHA256,,}" == "$ACTUAL_SHA256" ]] || fail 'ISO-Prüfsumme stimmt nicht überein.'
else
    printf 'WARNUNG: Kein Referenzhash angegeben. ISO nicht gegen Hersteller verifiziert.\n' >&2
    read -r -p 'Trotzdem fortfahren? [j/N] ' answer
    [[ "$answer" == j || "$answer" == J ]] || exit 1
fi

# Generate a unique identifier before creation; cleanup targets only this UUID.
VM_UUID=$(cat /proc/sys/kernel/random/uuid)
cleanup() {
    local rc=$?
    trap - EXIT INT TERM
    if (( rc != 0 )); then
        printf 'Erstellung fehlgeschlagen (Status %s). Bereinige nur neue VM %s.\n' "$rc" "$VM_UUID" >&2
        if VBoxManage showvminfo "$VM_UUID" >/dev/null 2>&1; then
            VBoxManage unregistervm "$VM_UUID" --delete || printf 'WARNUNG: VM manuell prüfen: %s\n' "$VM_UUID" >&2
        fi
        if [[ -f "$DISK" ]]; then
            VBoxManage closemedium disk "$DISK" --delete || printf 'WARNUNG: Datenträger manuell prüfen: %s\n' "$DISK" >&2
        fi
    fi
    exit "$rc"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

printf '[1/5] VM erstellen\n'
VBoxManage createvm --name "$VM_NAME" --uuid "$VM_UUID" \
    --platform-architecture x86 --ostype "$OS_TYPE" --basefolder "$BASE_DIR" --register
printf '[2/5] Hardware konfigurieren\n'
VBoxManage modifyvm "$VM_UUID" --memory "$RAM" --cpus "$CPU" --vram 128 \
    --ioapic on --boot1 dvd --boot2 disk --boot3 none --boot4 none
if [[ "$OS_TYPE" == Windows11* ]]; then
    VBoxManage modifyvm "$VM_UUID" --firmware efi --tpm-type 2.0 --graphicscontroller vboxsvga
    VBoxManage modifynvram "$VM_UUID" inituefivarstore
    VBoxManage modifynvram "$VM_UUID" enrollmssignatures
    VBoxManage modifynvram "$VM_UUID" enrollorclpk
    VBoxManage modifynvram "$VM_UUID" secureboot --enable
elif [[ "$OS_TYPE" == Windows* ]]; then
    VBoxManage modifyvm "$VM_UUID" --graphicscontroller vboxsvga
else
    VBoxManage modifyvm "$VM_UUID" --graphicscontroller vmsvga
fi
printf '[3/5] Netzwerk konfigurieren\n'
VBoxManage modifyvm "$VM_UUID" --nic1 nat --nic2 hostonly \
    --host-only-adapter2 "$HOST_ONLY" --cable-connected1 on --cable-connected2 on
printf '[4/5] Dynamischen Datenträger und ISO einbinden\n'
VBoxManage createmedium disk --filename "$DISK" --size "$DISK_SIZE" --format VDI --variant Standard
VBoxManage storagectl "$VM_UUID" --name SATA --add sata --controller IntelAhci
VBoxManage storageattach "$VM_UUID" --storagectl SATA --port 0 --device 0 --type hdd --medium "$DISK"
VBoxManage storageattach "$VM_UUID" --storagectl SATA --port 1 --device 0 --type dvddrive --medium "$ISO"

# Creation is complete. A failed boot must not trigger deletion.
trap - EXIT INT TERM
printf '[5/5] VM starten\n'
VBoxManage startvm "$VM_UUID" --type gui
printf 'VM gestartet – Betriebssysteminstallation im GUI-Fenster fortsetzen.\n'
