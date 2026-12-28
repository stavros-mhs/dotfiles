# Checklist

The Windows settings I changed by hand, in the order I'd do them on a new PC. Commands marked **(admin)** go in an admin PowerShell; the others in a normal one.

## Before installing (before running `install.ps1`)
- [ ] **Local account:** Settings → Accounts → Your info → **Sign in with a local account instead**. Give it a password.
- [ ] **Device encryption:** if you don't want it, go to Settings → Privacy & security → Device encryption → **Off**, and wait until it finishes decrypting. Then stop Windows from turning it back on **(admin)**:
  ```
  reg add HKLM\SYSTEM\CurrentControlSet\Control\BitLocker /v PreventDeviceEncryption /t REG_DWORD /d 1 /f
  ```

## Remove apps
Go to Settings → Apps → Installed apps and uninstall the ones you don't use. On my laptop that was:
- WhatsApp, Microsoft 365 (Office), OneNote, Outlook (new), Microsoft 365 Copilot (the Office hub);
- Edge, Copilot, OneDrive;
- Xbox and the other gaming apps, Phone Link, Whiteboard, Get Help;
- Image Generation Extension (about 7 GB), Microsoft Defender (the subscription app, not the antivirus);
- speech packs for languages you don't use.

## Privacy
- [ ] Settings → Privacy & security → **General**: turn everything off.
- [ ] Settings → Privacy & security → **Diagnostics & feedback**: turn off optional diagnostic data, improve inking & typing, and tailored experiences. Set feedback frequency to **Never**.
- [ ] Settings → Privacy & security → **Activity history**, **Speech**, and **Inking & typing personalization**: off.
- [ ] Settings → Privacy & security → **Search permissions**: turn off cloud content search (both accounts) and search history.
- [ ] **Recall** (Copilot+ PCs): Settings → Privacy & security → Recall & snapshots → **off**.
- [ ] **Start search stays local (no Bing):**
  ```
  reg add HKCU\Software\Policies\Microsoft\Windows\Explorer /v DisableSearchBoxSuggestions /t REG_DWORD /d 1 /f; reg add HKCU\Software\Microsoft\Windows\CurrentVersion\Search /v BingSearchEnabled /t REG_DWORD /d 0 /f
  ```
- [ ] **Telemetry service off (admin):**
  ```
  sc.exe config DiagTrack start= disabled; sc.exe stop DiagTrack
  ```
- [ ] **Tool opt-outs** (Claude Code; Brave's usage pings and Web Discovery, which **need admin**):
  ```
  setx DISABLE_TELEMETRY 1; setx DISABLE_ERROR_REPORTING 1; setx CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY 1
  ```
  ```
  $b = 'HKLM:\SOFTWARE\Policies\BraveSoftware\Brave'; New-Item $b -Force | Out-Null
  'BraveP3AEnabled','BraveStatsPingEnabled','BraveWebDiscoveryEnabled' | % { Set-ItemProperty $b $_ 0 -Type DWord }
  ```

## Defender
- [ ] Windows Security → Virus & threat protection → Manage settings:
  - **Cloud-delivered protection** and **Automatic sample submission**: off.
  - **Real-time protection** and **Tamper Protection**: leave them on.
- [ ] Windows Security → App & browser control → **Smart App Control**: off. Kanata is blocked while it's on. On many Windows versions it only comes back with a reset of Windows.

## Notifications and power
- [ ] Settings → System → **Notifications**: turn off banners and sounds for each app, or turn notifications off entirely. Apps that notify for the first time later add themselves to the list, so check it again now and then.
- [ ] Settings → System → Power & battery → **Energy saver**: on automatically at **25%**.
- [ ] **Surface:** in the Surface app → Battery, turn on the **80%** charge limit.
- [ ] **Surface app in the background:** Settings → Apps → Installed apps → Surface → Advanced options → Background apps permissions: **Never**.

## Look
- [ ] **Font:** right-click `windows\fonts\NotoSansMono[wdth,wght].ttf` → **Install**. Terminal, Git Bash and Zebar use it.
- [ ] Settings → Personalization → **Colors**:
  - mode **Dark**;
  - accent **Manual**, custom color `#ec8b49`;
  - show the accent on Start and taskbar, and on title bars and window borders;
  - **Transparency effects** on.
- [ ] Settings → Accessibility → Visual effects:
  - **Animation effects**: off;
  - **Always show scrollbars**: off.
- [ ] **More animations off:** press Win+R, type `SystemPropertiesPerformance`, pick **Adjust for best performance**, then tick back **Smooth edges of screen fonts** and **Show thumbnails instead of icons**.
- [ ] **Thinner scrollbars,** after which you sign out and back in:
  ```
  reg add "HKCU\Control Panel\Desktop\WindowMetrics" /v ScrollWidth /t REG_SZ /d -150 /f; reg add "HKCU\Control Panel\Desktop\WindowMetrics" /v ScrollHeight /t REG_SZ /d -150 /f
  ```
- [ ] **Wallpaper and lock screen:** Settings → Personalization → Background, and then Lock screen → **Picture**. Both point to `walls\snowy-mountains-at-night.jpg` from the `main` branch.
- [ ] **Taskbar:** Settings → Personalization → Taskbar → Taskbar behaviors → **Automatically hide the taskbar**. Zebar replaces it.

## Keyboard
- [ ] **Caps Lock works as Print Screen,** for Lightshot. **(admin)**, then restart:
  ```
  reg add "HKLM\SYSTEM\CurrentControlSet\Control\Keyboard Layout" /v "Scancode Map" /t REG_BINARY /d 00000000000000000200000037E03A0000000000 /f
  ```
  Then Settings → Accessibility → Keyboard → **Use the Print screen key to open screen capture**: off, so Lightshot gets the key.
- [ ] **Colemak at sign-in and in Start** (only if you installed kanata; see [windows/kanata/README.md](windows/kanata/README.md)):
  ```
  $cmd = '"C:\Windows\System32\conhost.exe" --headless powershell.exe -NoProfile -ExecutionPolicy Bypass -File "' + "$env:APPDATA\kanata\colemak-on.ps1" + '"'
  Set-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Run Colemak ($cmd + ' -SignIn')
  $s = (New-Object -ComObject WScript.Shell).CreateShortcut("$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Colemak on.lnk")
  $s.TargetPath = 'C:\Windows\System32\conhost.exe'; $s.Arguments = $cmd.Substring($cmd.IndexOf(' ') + 1); $s.Save()
  ```

## Sign-in apps
- [ ] **GlazeWM at sign-in**; it starts Zebar itself:
  ```
  Set-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Run GlazeWM "$env:ProgramFiles\glzr.io\GlazeWM\glazewm.exe"
  ```
- [ ] Settings → Apps → **Startup**: turn off everything else you don't need at sign-in.

## Brave
- [ ] **No password or form saving** (KeePassXC does that) **(admin)**:
  ```
  $b = 'HKLM:\SOFTWARE\Policies\BraveSoftware\Brave'; New-Item $b -Force | Out-Null
  'PasswordManagerEnabled','AutofillAddressEnabled','AutofillCreditCardEnabled','BraveAIChatEnabled' | % { Set-ItemProperty $b $_ 0 -Type DWord }
  ```
  Then open `brave://policy` → **Reload policies**.
- [ ] `brave://flags` → search **scrollbar** → set **Overlay Scrollbars** to **Enabled** → relaunch.
- [ ] `brave://settings/content/notifications` → **Don't allow sites to send notifications**.
- [ ] **Your Google account** → Password Manager → Settings: turn off offers to save passwords.

## Lightshot
- [ ] Check that its hotkey is **Print Screen**, which is the default.
- [ ] **Block it from the internet** (it only copies screenshots, never uploads) **(admin)**:
  ```
  Get-ChildItem "${env:ProgramFiles(x86)}\Skillbrains\lightshot" -Recurse -Filter *.exe | % { New-NetFirewallRule -DisplayName "Lightshot block $($_.Name)" -Group 'Lightshot block' -Direction Outbound -Program $_.FullName -Action Block }
  ```
  A Lightshot update installs into a new folder, so run this again after one.

## Other apps
- [ ] **File Pilot:** enter your licence. GlazeWM's config makes Win+E open it.
- [ ] **Herdr:** not in winget; install it with the standalone installer from its website. Its config is already in place.
- [ ] **Claude Code:** run `claude` once and sign in.

## Git and GitHub
- [ ] **Name and email:** in GitHub, go to Settings → Emails → **Keep my email addresses private**, and copy the `…@users.noreply.github.com` address. Then:
  ```
  git config --global user.name "your name"
  git config --global user.email "<the noreply address>"
  ```
- [ ] **SSH key:** follow GitHub's guide [Generating a new SSH key](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent) in Git Bash.
  - In Git Bash, `C:\Users\<you>` is written `~`.
  - Skip the guide's ssh-agent part: `.bashrc` already starts the agent and asks for the passphrase once per sign-in.
- [ ] Add the **public** key (`clip < ~/.ssh/id_ed25519.pub`) under GitHub → Settings → SSH and GPG keys. Then test it with `ssh -T git@github.com`.

## Finally
- [ ] **Restart.**

