# 02 - Android Host Preparation & System Tuning

Before installing Linux components, the Android host operating system must be sanitized, configured to prevent process sleeping, and tuned for server reliability.

---

## 1. Device Sanitization & Factory Reset
A factory reset clears old application caches, malware, background bloatware, and frees up maximum storage on the eMMC drive (typically reclaiming 18–24 GB of free space).

### Reset Steps
1. Navigate to **Settings** > **General Management** > **Reset**.
2. Select **Factory Data Reset**.
3. Confirm and let the phone reboot.

### Handling Google FRP (Factory Reset Protection)
If the device was reset without removing the previous Google account, Android triggers FRP lock:
- Ensure you have the original Google credentials or use account recovery at `accounts.google.com/signin/recovery`.
- If performing recovery via hotspot, ensure the hotspot has an active internet connection (avoiding "Internet may not be available" DNS traps).

---

## 2. Developer Options & USB Debugging
Enabling USB debugging allows laptop control via Android Debug Bridge (ADB) and screen mirroring via `scrcpy`.

1. Go to **Settings** > **About Phone** > **Software Information**.
2. Tap **Build Number** 7 times until the toast prompt confirms: *"Developer mode has been enabled"*.
3. Go back to main **Settings** > **Developer Options** (at the very bottom).
4. Toggle **USB Debugging** to **ON**.
5. Enable **Stay Awake** (Screen will never sleep while charging) — optional but useful during initial setup.

---

## 3. Disabling Battery Optimization (Critical for 24/7 Uptime)
Android's Doze mode kills background network connections and background processes after a few minutes of inactivity. To keep your server online:

1. Go to **Settings** > **Apps** > **Special Access** > **Optimize battery usage**.
2. Switch dropdown from *Apps not optimized* to **All apps**.
3. Find **Termux** and toggle it **OFF** (Do not optimize).
4. On Samsung devices, also navigate to **Device Maintenance** / **Battery**:
   - Add **Termux** to **Unmonitored Apps**.
   - Disable **Put unused apps to sleep**.

---

## 4. Hardware Management: Battery Longevity & Thermals
Running an old phone connected to a charger 24/7 requires attention to battery swelling and thermal wear:

1. **Remove Phone Cases / Covers**: Keeping the phone naked allows natural dissipation of heat from the Exynos 7870 processor.
2. **Optimal Placement**: Place the phone vertically in a stand or horizontally on a flat, well-ventilated surface (e.g., a metal or ceramic tray, away from direct sunlight).
3. **Smart Plug Automation**: If available, use a Wi-Fi smart plug with a timer (e.g., charge for 1.5 hours, off for 3 hours) to cycle the battery between 30% and 85%, preventing continuous 100% trickle-charge stress.
4. **Display Brightness**: Keep the physical screen brightness at 0% or turn off the screen once Termux wake-lock is running.

---

## 5. Laptop Remote Control via `scrcpy` (Optional Convenience)
Typing long terminal commands on a small phone virtual keyboard is tedious. `scrcpy` mirrors the phone screen and keyboard directly to your Windows/Linux laptop.

### On Windows Laptop:
```powershell
# Install scrcpy via winget or chocolatey
winget install Genymobile.scrcpy

# Connect phone via USB cable and launch:
scrcpy --stay-awake --turn-screen-off
```
- Your laptop keyboard can now type directly into Termux!
- The `--turn-screen-off` flag keeps the physical phone screen dark to save power while you work from your PC.
