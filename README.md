# Ts3RegistryFix

Fixes Windows registry entries and protocol associations when TeamSpeak 5 (TS5) is installed, but TeamSpeak 3 (TS3) is required.

---

## Usage

You can use this tool in one of two ways:

---

### 1. Download Executable (Recommended)

1. Go to the [Releases](https://github.com/ggsava/Ts3RegistryFix/releases) page.
2. Download the latest **`.exe`** file. This is an installer that runs the script automatically.
3. Right-click the file and choose **Run as Administrator**.

---

### 2. Run PowerShell Script Manually

If you prefer not to use the `.exe`, you can run the included PowerShell script. 

#### Steps

1. Download the powershell file (teamspeak_fix.ps1)
2. Open powershell on your windows pc
3. Execute the following command in powershell `powershell.exe -ExecutionPolicy Bypass -File "C:\path\to\Ts3RegistryFix\teamspeak_fix.ps1` - Note: replace the path with the path where you placed the file!

Your Teamspeak Registry files and associations should now be fixed!
Enjoy. 
