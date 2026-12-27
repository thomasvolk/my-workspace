DEBIAN_CD_URL=https://cdimage.debian.org/debian-cd/current/arm64/iso-cd
ISO_IMAGE=debian-netinst-arm64.iso
EDK2_CODE=/opt/homebrew/share/qemu/edk2-aarch64-code.fd
IMAGE=debian.img
IMAGE_SIZE=40G
EDK2_VARS=edk2-aarch64-vars.fd
VM_USER?=thomas
VM_PORT?=2222
SETUP_FILES=01_install-software.sh 02_initialize-workspace.sh

# Boots the installer ISO. After the installation, start the VM with ./workspace.
build: $(ISO_IMAGE) $(IMAGE) $(EDK2_VARS)
	./workspace -drive file=$(ISO_IMAGE),readonly=on,media=cdrom

# Downloads the current Debian netinst ISO and verifies its checksum.
$(ISO_IMAGE):
	set -e; \
	sums=$$(curl -fsSL $(DEBIAN_CD_URL)/SHA256SUMS); \
	name=$$(echo "$$sums" | awk '/-netinst\.iso$$/ {print $$2}'); \
	sum=$$(echo "$$sums" | awk '/-netinst\.iso$$/ {print $$1}'); \
	test -n "$$name"; \
	curl -fL -o $(ISO_IMAGE).part $(DEBIAN_CD_URL)/$$name; \
	echo "$$sum  $(ISO_IMAGE).part" | shasum -a 256 -c -; \
	mv $(ISO_IMAGE).part $(ISO_IMAGE); \
	xattr -c $(ISO_IMAGE)

$(IMAGE):
	qemu-img create -f qcow2 $(IMAGE) $(IMAGE_SIZE)

$(EDK2_VARS):
	dd if=/dev/zero conv=sync bs=1m count=64 of=$(EDK2_VARS)

# Copies the setup scripts to the home directory of the VM (client).
copy-setup:
	scp -P $(VM_PORT) $(SETUP_FILES) $(VM_USER)@localhost:

clean:
	rm -f $(IMAGE) $(EDK2_VARS)
