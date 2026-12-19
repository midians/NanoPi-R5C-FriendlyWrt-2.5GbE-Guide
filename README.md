# NanoPi R5C + FriendlyWrt: do both 2.5G Ethernet ports really run at 2.5G?

**Yes.** On the unit tested here, both ports linked at 2,500 Mb/s and moved about 2.3 Gb/s in each direction using a stock FriendlyWrt driver. No custom build, driver swap or tweak was needed.

**[Open the command reference in your browser](https://midians.github.io/NanoPi-R5C-FriendlyWrt-2.5GbE-Guide/docs/Network-Port-Speed-Command-Reference.html)**, with a copy button on every command.

This repo explains how that was checked, so you can test your own NanoPi R5C (or a similar router) and see what your ports are really doing.

## Why this exists

The NanoPi R5C has two Ethernet ports, one labeled **2.5G LAN** and the other **2.5G WAN**. It isn't obvious from using it whether both really work at 2.5G. The questions behind this guide were:

1. Can FriendlyWrt recognize and use **both** ports at 2.5 Gigabit, or is it a limit of the image?
2. Which terminal commands show what speed a port supports and what it is running at now?
3. How do you measure a port's real speed, and watch traffic live in something like `htop` or `bpytop`?
4. Can you test all this with only **one** 2.5G computer, without breaking a router that already works?

## Results

| Check | LAN port (`eth1`) | WAN port (`eth0`) |
|---|---|---|
| Link speed | 2,500 Mb/s, full duplex | 2,500 Mb/s, full duplex |
| Router to PC | 2.35 Gb/s | 2.32 Gb/s |
| PC to router | 2.35 Gb/s | 2.32 Gb/s |
| Both directions at once | 2.35 from router / 1.68 to router | 2.12 from router / 2.26 to router |
| Port errors / TCP retransmits | 0 / 0 | 0 / 0 |
| Chip and driver | Realtek RTL8125, `r8125` 9.016.01 | Same |
| Internal connection | Own PCIe Gen 2 x1 lane | Same |

About 2.35 Gb/s is the practical maximum for 2.5G Ethernet, because part of every packet is addressing overhead.

**Tested with:** NanoPi R5C, FriendlyWrt 25.12.5 (kernel 6.1.141), a 2.5G switch, and a Linux PC with a USB 2.5G adapter (Realtek RTL8156). Measured with `iperf3` over TCP in December 2026.

## If yours doesn't look like 2.5G

- **Check how the router gets its internet.** If it connects upstream by Wi-Fi, or your internet plan is under 1 Gb/s, an internet speed test can't show 2.5G. Test between two devices on your own network instead.
- **Check both ends of the cable.** The switch or PC must support 2.5G too. `ethtool` shows what the other end offers.
- **Check the USB connection** if your PC uses a USB adapter. A USB 2.0 connection is too slow.

## Quick check

On the router:

```sh
ethtool eth0     # WAN port
ethtool eth1     # LAN port
```

Look for `2500baseT/Full` under *Supported link modes* (the hardware can do it) and `Speed: 2500Mb/s` (it is doing it now). `Speed: Unknown!` just means no cable is connected.

Then measure it:

```sh
iperf3 -s                    # on the router
iperf3 -c ROUTER-IP          # on the PC: PC to router
iperf3 -c ROUTER-IP -R       # on the PC: router to PC
```

## What's in this repo

| File | What it is |
|---|---|
| [docs/Network-Port-Speed-Command-Reference.pdf](docs/Network-Port-Speed-Command-Reference.pdf) | Full command reference: each command with its expected output, a common error and the fix |
| [docs/Network-Port-Speed-Command-Reference.html](docs/Network-Port-Speed-Command-Reference.html) | The same guide with a copy button on every command. [Open it live](https://midians.github.io/NanoPi-R5C-FriendlyWrt-2.5GbE-Guide/docs/Network-Port-Speed-Command-Reference.html), or download it to use offline |
| [netspeed.sh](netspeed.sh) | Small live speed meter for one port. Nothing to install: `sh netspeed.sh eth1` |

FriendlyWrt also has live graphs built in: **Status > Realtime Graphs > Bandwidth**, with a tab for each port.

## Testing the WAN port with one PC

The WAN port needs a little more care than the LAN port:

- **Don't connect LAN and WAN to the same switch.** The WAN port could get an address from the router's own LAN, which could disrupt its routing. Move one cable between the ports instead.
- **You will lose access to the router** while the cable is in the WAN port, so start the test on the router beforehand and have it save its results to a file.
- **The firewall blocks incoming connections on WAN.** Run `iperf3 -s` on the PC and `iperf3 -c` on the router, adding `-R` for the other direction.

## Limits of these results

- One R5C and one FriendlyWrt version were tested. Other units, images or OpenWrt builds may behave differently.
- Each port was tested on its own. Traffic routed **through** the device from LAN to WAN at 2.5G was not tested; that needs a second 2.5G device.
- `netspeed.sh` was tested on Ubuntu and with BusyBox's shell, but not on the router itself.

## Useful links

- [NanoPi R5C wiki (FriendlyElec)](https://wiki.friendlyelec.com/wiki/index.php/NanoPi_R5C)
- [NanoPi R5C product page](https://www.friendlyelec.com/index.php?route=product/product&path=69&product_id=290)
- [How to build FriendlyWrt](https://wiki.friendlyelec.com/wiki/index.php/How_to_Build_FriendlyWrt)
- [OpenWrt forum: NanoPi R5C thread](https://forum.openwrt.org/t/nanopi-r5c-rockchip-rk3568b2-2-pcie-2-5gbps/148431)

## License

[MIT](LICENSE). You're free to use, adapt and share this, as long as you keep the license notice.

This is an independent user guide, not affiliated with FriendlyElec or OpenWrt. Use it at your own risk, and back up your router before changing any settings.
