# Puts an icon into a Windows program. Run it after each build, with the program closed.
# Usage: pwsh tools/set-icon.ps1 [-Exe vein.exe] [-Icon my.ico]
param(
    [string]$Exe = (Join-Path $PSScriptRoot '..\vein.exe'),
    [string]$Icon = (Join-Path $PSScriptRoot 'vein.ico')
)
$ErrorActionPreference = 'Stop'
Add-Type -TypeDefinition @'
using System; using System.ComponentModel; using System.IO; using System.Runtime.InteropServices;
public static class ExeIcon {
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    static extern IntPtr BeginUpdateResourceW(string file, bool deleteOthers);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool UpdateResourceW(IntPtr h, IntPtr type, IntPtr name, ushort lang, byte[] data, uint size);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool EndUpdateResourceW(IntPtr h, bool discard);
    public static int Set(string exe, string icon) {
        byte[] ico = File.ReadAllBytes(icon);
        if (ico.Length < 6 || BitConverter.ToUInt16(ico, 0) != 0 || BitConverter.ToUInt16(ico, 2) != 1)
            throw new InvalidDataException(icon + " is not an .ico file");
        int count = BitConverter.ToUInt16(ico, 4);
        IntPtr h = BeginUpdateResourceW(exe, false);
        if (h == IntPtr.Zero) throw new Win32Exception();
        bool ok = false;
        try {
            // The group lists the images. Each image is a resource of its own.
            byte[] group = new byte[6 + 14 * count];
            Array.Copy(ico, group, 6);
            for (int i = 0; i < count; i++) {
                int entry = 6 + 16 * i;
                byte[] image = new byte[BitConverter.ToInt32(ico, entry + 8)];
                Array.Copy(ico, BitConverter.ToInt32(ico, entry + 12), image, 0, image.Length);
                Array.Copy(ico, entry, group, 6 + 14 * i, 12);
                group[6 + 14 * i + 12] = (byte)(i + 1);
                if (!UpdateResourceW(h, (IntPtr)3, (IntPtr)(i + 1), 1033, image, (uint)image.Length)) throw new Win32Exception();
            }
            if (!UpdateResourceW(h, (IntPtr)14, (IntPtr)1, 1033, group, (uint)group.Length)) throw new Win32Exception();
            ok = true;
        } finally {
            if (!EndUpdateResourceW(h, !ok) && ok) throw new Win32Exception();
        }
        return count;
    }
}
'@
$n = [ExeIcon]::Set((Resolve-Path $Exe).Path, (Resolve-Path $Icon).Path)
"Added $n icon sizes to $Exe"
