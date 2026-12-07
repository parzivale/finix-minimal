# finix-minimal

A minimal live ISO for [finix](https://github.com/finix-community/finix), the
NixOS-like OS with finit as pid 1. It boots to a root shell with wired
networking and nix (flakes enabled), in about 70 MiB.

- boots BIOS and UEFI, from a CD or a USB stick (limine)
- root shell on the screen and the serial console, no login
- DHCP on common virtual and physical NICs and USB ethernet (dhcpcd)
- busybox userland: `ip`, `ping`, `wget`, `nslookup`, `vi`, ...
- `nix run`, `nix shell` etc. work: the store is a RAM-backed overlay on top of
  the image, so everything downloaded lives in RAM

## Build

```sh
nix-build
```

The ISO ends up in `result/iso/finix-minimal.iso`. finix (and through it,
nixpkgs) is pinned in `default.nix`; build against a local checkout with
`nix-build --arg finix ~/src/finix`.

## Run

```sh
qemu-system-x86_64 -m 2048 -cdrom result/iso/finix-minimal.iso -nic user,model=virtio-net-pci
```

Or write it to a USB stick: `dd if=result/iso/finix-minimal.iso of=/dev/sdX bs=4M`.

512 MB of RAM is enough to boot and reach the network. Using nix needs more,
since evaluating nixpkgs takes ~1 GB and downloads are kept in RAM.

## How it stays small

- only the finix modules that are needed are imported, not `nixosModules.default`
- the kernel module tree is trimmed to ~30 modules (network, USB keyboard,
  squashfs/loop/overlay, RTC), and no firmware is shipped
- the nix store is an xz squashfs loaded by the bootloader as a second initrd,
  so no storage drivers or device discovery are needed to find it
- nix is the statically linked build, with only its binary kept
- the default package set is replaced with busybox, coreutils, kmod, dhcpcd,
  finit and nix

Limitations: wired ethernet only (no Wi-Fi, no firmware for NICs that need
it), x86_64 only, and the live system can't switch configurations.
