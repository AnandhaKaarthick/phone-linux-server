# 03 - Termux Base Environment & SSH Server

Termux is an Android terminal emulator and Linux environment app that works directly without requiring root privileges.

---

## 1. Installation Source: F-Droid (Not Google Play)
> [!IMPORTANT]
> **DO NOT** install Termux from the Google Play Store. The Play Store version is deprecated due to Google Play SDK restrictions and no longer receives package updates, causing `apt` / `pkg` to fail.

Download the official build from F-Droid:
- **Termux APK**: [https://f-droid.org/packages/com.termux/](https://f-droid.org/packages/com.termux/)
- **Termux:Boot APK**: [https://f-droid.org/packages/com.termux.boot/](https://f-droid.org/packages/com.termux.boot/)
- **Termux:API APK**: [https://f-droid.org/packages/com.termux.api/](https://f-droid.org/packages/com.termux.api/)

Ensure all three apps are installed from the same signing source (F-Droid).

---

## 2. Storage Permissions & File System Layout
Upon first opening Termux, run:
```bash
termux-setup-storage
```
Tap **Allow** when the Android permission dialogue appears. This creates a symlink directory at `~/storage/`:
- `~/storage/shared`: Access to internal storage (`/sdcard` - Downloads, Documents, DCIM).
- `~/storage/downloads`: Shortcut to Android Download folder.

> [!WARNING]
> Do **NOT** delete or modify `Android/data` inside `~/storage/shared/` as it stores application states and system data for your installed Android apps.

Termux's own root file system is isolated in:
```bash
echo $PREFIX
# Output: /data/data/com.termux/files/usr
```

---

## 3. CPU Wake Lock
By default, when the phone display turns off, the Linux kernel puts the CPU into low-power sleep, causing network dropouts.

Acquire a CPU wake lock:
```bash
termux-wake-lock
```
A persistent notification *"Termux (wake lock held)"* will appear in your Android notification drawer, keeping background processes alive.

---

## 4. Package Initialization & Essential Utilities
Update repositories and install base tools:
```bash
pkg update && pkg upgrade -y
pkg install -y openssh termux-api net-tools curl wget git proot-distro nano jq msmtp
```

---

## 5. Setting Up the OpenSSH Server
Termux uses port **8022** (ports below 1024 require Linux root privileges).

### Step 1: Set Password
Set a password for your Termux user:
```bash
passwd
```
Enter your password twice.

### Step 2: Start OpenSSH Daemon
```bash
sshd
```

### Step 3: Find Your Phone's Local IP
```bash
# Method 1: ip route
ip route | grep src | awk '{print $NF}'

# Method 2: ifconfig
ifconfig wlan0 | grep 'inet '

# Method 3: Termux API
termux-wifi-connectioninfo
```
Your IP will typically look like `192.168.1.xxx` (home Wi-Fi) or `10.x.x.x` (mobile hotspot).

---

## 6. Testing Connection from Your PC
On your Windows laptop PowerShell or Command Prompt:
```powershell
# Syntax: ssh <termux_username>@<phone_ip> -p 8022
ssh u0_a176@192.168.1.150 -p 8022
```
Enter the password you created. You now have a full remote terminal into your phone server!
