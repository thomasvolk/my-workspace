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

## On the guest system

Install ssh server (not needed if `SSH server` was selected in the installer):

    sudo apt install openssh-server

Then install the software and initialize the workspace:

    ./01_install-software.sh
    ./02_initialize-workspace.sh

### Keep the image small

The VM disk is attached with `discard=unmap`. The guest returns free blocks to the host when it runs `fstrim`.
`01_install-software.sh` enables the weekly `fstrim.timer`. To trim by hand:

    sudo fstrim -av

## Hot Keys

* uncapture mouse cursor: `ctrl + alt + g`
* exit full screen: `cmd + f`
