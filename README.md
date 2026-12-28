# workspace

This is a Debian 13 (trixie) workspace.

Preparation:

    brew install qemu

## On the host system

Build the VM (downloads the Debian netinst ISO, creates a 40G qcow2 image and starts the installer):

	make build

In the installer:

* leave the root password empty, so your user gets `sudo`
* in the software selection untick the desktop environment and tick `SSH server`

Run the VM:

	./workspace

SSH into the VM:

    ssh <username>@localhost -p 2222

Or use the login script:

    ./login.sh

It reads `VM_USER` (default `thomas`) and `VM_PORT` (default `2222`) from the environment.

### Terminal problems (kitty)

If backspace does not work and tmux fails with `missing or unsuitable terminal: xterm-kitty`,
the VM has no terminfo entry for kitty. `login.sh` installs it automatically.
To do it by hand, run this once from kitty on the host:

    infocmp -x xterm-kitty | ssh -p 2222 <username>@localhost 'mkdir -p ~/.terminfo && tic -x -o ~/.terminfo /dev/stdin'

Alternatively, connect with a common terminal type:

    TERM=xterm-256color ssh <username>@localhost -p 2222

### Screen resolution

`workspace` starts the VM with a 1920x1080 virtio-gpu display (`xres`/`yres`) and scales the window to fit (`zoom-to-fit=on`).
The guest console needs to use that resolution too. Run this once in the VM:

    sudo sed -i 's/^#\?GRUB_GFXMODE=.*/GRUB_GFXMODE=1920x1080/' /etc/default/grub
    echo 'GRUB_GFXPAYLOAD_LINUX=keep' | sudo tee -a /etc/default/grub
    sudo sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT="\(.*\)"/GRUB_CMDLINE_LINUX_DEFAULT="\1 video=1920x1080"/' /etc/default/grub
    sudo update-grub
    sudo reboot

If the text is too small, run `sudo dpkg-reconfigure console-setup` and choose a larger font.
To use another resolution, change `xres`/`yres` in `workspace` and the values above.

`xres`/`yres` only sets the boot-time size. The desktop session can start at a smaller size that follows the QEMU window (for example 640x360).
If so, pick the resolution in the VM under Settings → Displays (for example 1920x1200). GNOME remembers it.

### Headless mode

`./workspace-headless` starts the VM without a window. Use `./login.sh` to connect.
Press `ctrl+a x` to stop QEMU.

## On the guest system

Add your user to the `sudo` group (not needed if the root password was left empty in the installer).
Log in as root (`su -`) and run:

    usermod -aG sudo <username>

Then log out and in again, so the group change takes effect.

Install ssh server (not needed if `SSH server` was selected in the installer):

    sudo apt install openssh-server

Then install the software and initialize the workspace:

    ./01_install-software.sh
    ./02_initialize-workspace.sh

### Keep the image small

The VM disk is attached with `discard=unmap`. The guest returns free blocks to the host when it runs `fstrim`.
`01_install-software.sh` enables the weekly `fstrim.timer`. To trim by hand:

    sudo fstrim -av

## Clock sync

The guest clock stops while the host sleeps. `02_initialize-workspace.sh` installs chrony with `makestep 1 -1` and adds `maxpoll 6` to the `pool` line in `/etc/chrony/chrony.conf`.
chrony then steps the clock and polls at most every 64 seconds, so the clock catches up about a minute after the host wakes.
`./login.sh` also restarts chrony on connect. This drops stale samples so chrony steps the clock again.
The init script adds a sudoers rule (`/etc/sudoers.d/chrony-resync`) so this works without a password.
To sync by hand:

    sudo systemctl restart chrony

## Hot Keys

* uncapture mouse cursor: `ctrl + alt + g`
* exit full screen: `cmd + f`
