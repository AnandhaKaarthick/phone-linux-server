# 05 - SSH Configuration & SFTP File Management

Having smooth remote terminal access and drag-and-drop file transfers is essential when running a headless phone server.

---

## 1. Windows SSH Client Setup (`~/.ssh/config`)
Instead of typing `ssh u0_a176@192.168.1.150 -p 8022` every time, configure an SSH shortcut on your laptop.

### On Your Laptop (Windows PowerShell)
1. Open PowerShell and verify or create the `.ssh` directory:
   ```powershell
   if (!(Test-Path "$HOME\.ssh")) { New-Item -ItemType Directory -Path "$HOME\.ssh" }
   ```
2. Create or edit `$HOME\.ssh\config`:
   ```powershell
   notepad "$HOME\.ssh\config"
   ```
3. Add your server profile:
   ```ssh
   Host myphone
       HostName 192.168.1.150          # Replace with current phone IP
       User u0_a176                   # Your Termux username (`whoami`)
       Port 8022                      # Termux SSH port
       ServerAliveInterval 30
       ServerAliveCountMax 3
   ```
4. Now, connect with a single command from anywhere in PowerShell:
   ```powershell
   ssh myphone
   ```

---

## 2. Passwordless SSH Key Authentication (Recommended)
Key-based login eliminates typing passwords and secures your server against brute-force attacks:

1. **Generate Key on Laptop**:
   ```powershell
   ssh-keygen -t ed25519 -C "laptop-to-phone-server"
   ```
   (Press Enter to accept default location `~/.ssh/id_ed25519` and set an optional passphrase).

2. **Copy Public Key to Phone**:
   In PowerShell:
   ```powershell
   type "$HOME\.ssh\id_ed25519.pub" | ssh myphone "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
   ```
3. **Verify**:
   Now, typing `ssh myphone` logs in instantly without requesting your Termux password!

---

## 3. Visual File Management with WinSCP
To view, edit, and upload code files using a visual drag-and-drop explorer:

1. Download and install **WinSCP** on Windows: [https://winscp.net/](https://winscp.net/)
2. Open WinSCP and click **New Site**:
   - **File Protocol**: `SFTP`
   - **Host name**: Phone IP address (e.g., `192.168.1.150`)
   - **Port number**: `8022`
   - **User name**: `u0_a176`
   - **Password**: Your Termux password (or load your private key under *Advanced* > *SSH* > *Authentication*)
3. Click **Save** (e.g., as "J7 Prime Server") and click **Login**.

You can now browse the phone storage, navigate to `/data/data/com.termux/files/home`, and drag and drop web projects directly!

---

## 4. Command-Line File Transfers (SCP)
To transfer files directly from terminal:

```powershell
# Copy a project folder from laptop to phone:
scp -P 8022 -r .\my-project myphone:~/projects/

# Download database from phone to laptop:
scp -P 8022 myphone:~/projects/name-collector/names.db .\backup_names.db
```
