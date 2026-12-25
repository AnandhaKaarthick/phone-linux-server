# 09 - Troubleshooting & Field Guide (Real-World Solutions)

This document compiles the actual technical roadblocks, error messages, and verified solutions discovered while building the Phone Linux Server.

---

## 1. Network & Connection Issues

### Issue 1.1: `ssh: connect to host ... port 8022: Connection timed out`
- **Symptom**: Windows laptop cannot reach Termux SSH server.
- **Root Causes**:
  1. Phone and laptop are on different networks (e.g. laptop on home router, phone on mobile hotspot).
  2. The phone received a new IP via DHCP lease renewal.
  3. Android's battery saver suspended the Termux process.
- **Fixes**:
  - Check phone's current IP in Termux: `ip route | grep src | awk '{print $NF}'`.
  - Ensure Termux wake lock is active: `termux-wake-lock`.
  - Restart SSH daemon: `pkill sshd; sshd`.

### Issue 1.2: `Cannot open netlink socket: Permission denied`
- **Symptom**: Running `ss -tnlp` or `ip link` fails with permission errors.
- **Cause**: Android security policy restricts netlink sockets to root users.
- **Fix**: Use `netstat -tln` instead, or inspect running processes directly with `pgrep` or `ps aux`.

---

## 2. Linux Container & Package Management

### Issue 2.1: `container name 'ubuntu:24.04' is not valid`
- **Symptom**: `proot-distro login ubuntu:24.04` fails with syntax error.
- **Cause**: `proot-distro` container aliases do not use Docker-style tags (`:24.04`).
- **Fix**: Use the base distro alias registered in `proot-distro list` (e.g., `proot-distro login ubuntu` or `proot-distro login kali`).

### Issue 2.2: `tzdata` Interactive Prompt Hanging During Install
- **Symptom**: Package installation asks *"Please select the geographic area in which you live"* and hangs or ignores `Ctrl+C`.
- **Cause**: Interactive terminal prompt waiting for cursor selection.
- **Fix**: Set non-interactive Debian frontend environment variable before installing packages:
  ```bash
  DEBIAN_FRONTEND=noninteractive apt install -y <package-name>
  ```

### Issue 2.3: `error: externally-managed-environment` on `pip install`
- **Symptom**: Debian/Kali prevents global `pip install` to protect system packages.
- **Fixes**:
  - Prefer apt packages: `apt install -y python3-flask python3-flask-sqlalchemy`
  - Or use a virtual environment:
    ```bash
    python3 -m venv ~/venv
    source ~/venv/bin/activate
    pip install flask
    ```
  - Or pass the flag: `pip install <package> --break-system-packages`

### Issue 2.4: Kali GPG Keyring Missing (`NO_PUBKEY ED444FF07D8D0BF6`)
- **Symptom**: `apt update` in Kali fails with unverified signature error.
- **Fix**: Download and dearmor the official archive key into `/etc/apt/trusted.gpg.d/` using Python (see [04-kali-nethunter.md](file:///c:/Users/anandha%20kaarthick%20%20S/Documents/Phone%20to%20linux%20server/docs/04-kali-nethunter.md#3-the-critical-gpg-keyring-fix-troubleshooting-breakthrough)).

---

## 3. Web Server & Process Management

### Issue 3.1: `nginx: [emerg] bind() to 0.0.0.0:80 failed (13: Permission denied)`
- **Symptom**: Nginx refuses to start on port 80.
- **Cause**: Ports < 1024 require Linux root privileges, which the Android kernel denies to non-root apps.
- **Fix**: Change Nginx listening port in `/etc/nginx/sites-available/default` to **8080**.

### Issue 3.2: `nginx: [emerg] bind() to 0.0.0.0:8080 failed (98: Address already in use)`
- **Symptom**: Starting Nginx fails because a previous instance is still running.
- **Fix**: Kill existing instances:
  ```bash
  sudo pkill -9 nginx
  sudo nginx
  ```

### Issue 3.3: `Cannot start unit with --now when systemd is not running, ignoring` & `proot --kill-on-exit`
- **Symptom**: `systemctl start <service>` fails, and services backgrounded inside `proot-distro login ubuntu -- <cmd>` stop as soon as the command exits.
- **Cause**: Android does not use `systemd`, and `proot-distro` launches containers with `--kill-on-exit`, killing child processes once the `proot` parent exits.
- **Fix**: Run long-lived services in the foreground (`nginx -g "daemon off;"`) inside a persistent Termux `tmux` session:
  ```bash
  tmux new-session -d -s ubuntu-web "proot-distro login ubuntu --kernel 3.18.91 -- /root/bin/start-server.sh"
  ```

### Issue 3.4: `cloudflared` crashes with `futexwakeup returned -38` (`ENOSYS`) in Ubuntu PRoot
- **Symptom**: Newer Go binaries inside `proot-distro` crash on older Android 3.18 kernels because `proot-distro` spoofs a `6.x` kernel string, causing Go to call `futex_time64`.
- **Fix**: Pass `--kernel 3.18.91` to `proot-distro login ubuntu` and use `cloudflared` `2026.7.3` (`cloudflared-linux-arm`).

### Issue 3.4: `ps: Unable to get system boot time`
- **Symptom**: Running `ps` in PRoot outputs a warning.
- **Cause**: Access to `/proc/uptime` or `/proc/stat` is masked by Android SELinux.
- **Fix**: Benign warning — ignore. Process IDs and statuses in `ps` output are still accurate.

---

## 4. Remote Tunneling & Access

### Issue 4.1: `ngrok tcp 8022: You must add a credit or debit card before you can use TCP endpoints`
- **Symptom**: Ngrok denies TCP forwarding for SSH without billing details.
- **Fix**: Use **Cloudflare Quick Tunnels** or **Tailscale** for SSH access — neither requires a payment card or billing information.

### Issue 4.2: `bore local 8022: Bad system call`
- **Symptom**: The `bore` binary terminates immediately with `Bad system call`.
- **Cause**: Binary was compiled with musl libc targeting an incompatible ARM system call ABI on Android's bionic kernel.
- **Fix**: Use Cloudflare quick tunnels (`cloudflared`) or standard SSH reverse tunnels (`ssh -R ... a.pinggy.io`).

### Issue 4.3: Windows PowerShell SSH Config Path Issues
- **Symptom**: `'C:\Users\anandha' is not recognized as an internal or external command`.
- **Cause**: Unquoted Windows paths containing spaces.
- **Fix**: Always quote paths in PowerShell:
  ```powershell
  notepad "$HOME\.ssh\config"
  ```

---

## 5. Mobile App Development

### Issue 5.1: `WARNING: The legacy expo-cli does not support Node +17`
- **Symptom**: Installing old global `npm install -g expo-cli` fails on modern Node.js versions.
- **Fix**: Use local NPX execution:
  ```bash
  npx create-expo-app MyProject
  cd MyProject
  npx expo start
  ```
