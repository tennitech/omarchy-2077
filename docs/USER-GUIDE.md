# Omarchy 2077 hardware test

Test on stock Omarchy 4.6.0 first. The 2019 16-inch Intel MacBook Pro is model `MacBookPro16,1` or `MacBookPro16,4` and uses the x86 installer. Check **System Information → Hardware → Model Identifier** in macOS and record the identifier for the test. [Apple’s model list](https://support.apple.com/en-us/108052) · [Omarchy 4.6.0 downloads and checksums](https://omarchy.org/news/2026/12/omarchy-4-6/)

## Prepare the MacBook

1. Back up macOS and verify you can read the backup. The official Intel Mac installation wipes the selected drive and replaces macOS on that drive. If you need to keep the current macOS installation, stop before confirming a disk install. [Omarchy Intel Mac support](https://omarchy.org/manual/mac-support/#intel-macs)
2. Have the charger, a wired USB keyboard and mouse, and a USB-C Ethernet adapter or USB tethering available. Save the Broadcom firmware from macOS to separate media before wiping. Omarchy installs the firmware fetcher, which needs a macOS volume or a copy of the Apple firmware to supply the files. [Omarchy 4.6.0 T2 setup source](https://github.com/omacom/omarchy/blob/v4.6.0/install/hardware/apple/fix-t2.sh) · [t2linux firmware guide](https://wiki.t2linux.org/guides/wifi-bluetooth/)
3. Download the **Omarchy 4.6.0 x86 ISO**, compare its SHA-256 with the official release post, and write it to a USB stick with the tool in Omarchy’s install guide. On macOS, use `shasum -a 256` followed by the downloaded ISO path. [Release checksums](https://omarchy.org/news/2026/12/omarchy-4-6/) · [Writing the installer](https://omarchy.org/manual/getting-started/)
4. Boot macOS Recovery with **Command-R**. In **Utilities → Startup Security Utility**, select **No Security** and **Allow booting from external or removable media**. Restart while holding **Option**, then select **EFI Boot** for the installer USB. [Apple Startup Security Utility](https://support.apple.com/en-us/102522) · [Omarchy Intel boot steps](https://omarchy.org/manual/mac-support/#installing-on-an-intel-mac)
5. If the installer welcome screen offers a live desktop, use it to check basic display and input before installing. Then follow the official Intel install steps when ready to erase the chosen disk. Verify the disk by its model and capacity before confirming. [Omarchy installer manual](https://omarchy.org/manual/getting-started/)

## Check the stock installation

Log into stock Omarchy, then record these from a terminal.

```bash
cat /sys/class/dmi/id/product_name
omarchy version
uname -r
pacman -Q linux-t2 apple-t2-audio-config apple-bcm-firmware-fetcher t2fanrd
systemctl is-active t2fanrd
hyprctl monitors
```

Check the built-in keyboard at disk unlock, trackpad, Touch Bar, Wi-Fi and Bluetooth, brightness, low-volume audio, external display, and suspend and resume while plugged in. Check the internal screen at the scale you plan to use. The `MacBookPro16,1` has an upstream fix for a display hang shortly after login. Record any stock failures before installing the mod so you can repeat the same checks afterward. [Omarchy GPU boot fix](https://github.com/omacom/omarchy/blob/v4.6.0/install/hardware/apple/fix-mbp16-1-gpu-order.sh) · [t2linux hardware status](https://wiki.t2linux.org/state/)

### Restore Wi-Fi after a full-disk install

If stock Omarchy shows no Wi-Fi device, run `sudo journalctl -k -b --grep=brcmfmac --no-pager -n 20`. An error loading `brcmfmac4364b3-pcie.bin` with error `-2` points to missing Broadcom firmware.

Use the firmware copy you saved from macOS, if available. Otherwise, connect the MacBook to Ethernet and follow Method 5 in the t2linux guide. Run the firmware script from the Omarchy terminal and choose the option to download an Apple recovery image, then choose Sonoma. [t2linux firmware guide](https://wiki.t2linux.org/guides/wifi-bluetooth/#on-linux)

If the script stops at `losetup` with `Permission denied` after verifying the download, update its loop-device lookup. If you saved the script as `~/t2-firmware.sh`, run each of these commands separately. This retry downloads the recovery image again.

```bash
sed -e 's/$(losetup -f /$(sudo losetup -f /' -e 's|sudo losetup -P "${loopdev}"|sudo losetup -P "/dev/${loopdev}"|' ~/t2-firmware.sh > ~/t2-firmware-fixed.sh
bash ~/t2-firmware-fixed.sh
```

After installing the firmware, run `nmcli device wifi list --rescan yes` and join your network. Unplug Ethernet and open a website to verify the Wi-Fi connection. If the Wi-Fi device still does not appear, reboot and check again.

## Install and test the mod

Clone the repository from the stock Omarchy desktop using the command in the [README](../README.md#install-omarchy-2077). For a pull request test, check out that pull request’s branch first. Run these commands from the checkout as your regular user and review the installer summary before confirming.

```bash
git rev-parse --short HEAD
./install.sh
./bin/omarchy-2077 doctor
```

| Check | What to try |
|---|---|
| Bar and menus | Change workspaces, use the trackpad to click and scroll, open the menu with Super+Space, and use the dock and launcher. |
| Settings and media | Open the hub from the bar. Adjust volume and brightness, verify the OSD and try the Network and Display tabs. |
| Notifications | Run `notify-send -a "Omarchy 2077 test" "Checking the notification popup"`. Check for a toast, then dismiss it or let it expire and look for the entry in the journal. Run the same command in a fullscreen terminal and check that it goes straight to the journal. |
| Login and session | Lock and unlock, open the power menu with Super+Esc and dismiss it with Esc, then reboot and check the post-login title. |
| Update and rollback | After the first pass works, run `omarchy update` from the desktop, reboot if requested and run `./bin/omarchy-2077 doctor` again. Exercise safe mode and uninstall, then compare the desktop with your stock baseline. |

Record the mod commit, Omarchy and kernel versions, display scale, and pass or fail for each row. Capture a screenshot of any failure that is safe to share.

## Recover the desktop

From the checkout, use safe mode to bring back the stock bar and menu while keeping the theme.

```bash
./bin/omarchy-2077 safe on
```

Use `./bin/omarchy-2077 safe off` to re-enable the mod. To remove it and restore your previous desktop settings, run this from the checkout.

```bash
./uninstall.sh
```

If you need to reinstall macOS, use Apple Internet Recovery and the backup you made before installing Omarchy. [Apple macOS Recovery guide](https://support.apple.com/en-us/guide/mac-help/mchl338cf9a8/mac)
